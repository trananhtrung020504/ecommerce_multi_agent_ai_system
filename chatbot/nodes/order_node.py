from server import llm
from graph.graph import GraphState
from tools.order_tools import order_tools
from langchain_core.messages import AIMessage,HumanMessage,SystemMessage
from langgraph.types import Command,interrupt
from langgraph.graph import END
from schema.schema import TextResponse,IntentResult
from nodes.intent_node import INTENT_SYSTEM
from utils.logtime.log_time import log_time
from utils.extract.extract_sku import order_extract_sku
import json
from route_map import route_map


ORDER_DETAIL_SYSTEM = """
Bạn là trợ lý chăm sóc khách hàng.
Khi khách hỏi về tình trạng đơn hàng hoặc chi tiết đơn hàng, hãy gọi tool getOrderDetailByOrderCode với mã đơn hàng được cung cấp trong câu hỏi.
KHÔNG tự bịa thông tin đơn hàng.
Mã đơn hàng có thể ở dạng:
- Dạng chuẩn: ORDERSKU01, ORDERSKU02
- Dạng nói tắt: "mã đơn 01", "mã số 02", "cái số 01", "ma don 01" (chỉ cần có chữ 'mã' + 'số')
"""

@log_time("order_detail_node")
async def order_detail_node(state: GraphState) -> dict:
    order_expert = llm.bind_tools(order_tools)

    # Human messages hoặc ToolMessage
    human_message = state['messages'][-1].content

    tool_call_count = state.get('tool_call_count',0)

    if tool_call_count >= 3:
        response = TextResponse(
            type="unknown",
            message="Xin lỗi, mình không tìm được thông tin đơn hàng phù hợp lúc này."
        )

        return Command(goto=END,update={
            "messages": [AIMessage(content=response.model_dump_json())],
            "tool_call_count": 0
        })

    sku = order_extract_sku(human_message)

    query_text = f"Cho tôi xem thông tin đơn hàng có mã {sku}" if sku else human_message

    ai_message = order_expert.invoke([
        SystemMessage(content=ORDER_DETAIL_SYSTEM),
        HumanMessage(content=query_text)
    ])

    if ai_message.tool_calls:
        return Command(goto="order_tool_node", update={
            "messages": [ai_message],

        })
    else:
        return Command(goto=END, update={"messages":[ai_message],"tool_call_count":0})



async def order_missing_sku_node(state: GraphState) -> Command:
    ask_response = {
        "type": "order_detail_missing_field",
        "message": "Xin lỗi, bạn vui lòng cung cấp mã đơn hàng để mình có thể giúp bạn kiểm tra thông tin nhé!, Mã đơn hàng có thể ở dạng: Dạng chuẩn: ORDERSKU01, ORDERSKU02 hoặc Dạng nói tắt: 'mã đơn 01', 'mã số 02', 'cái số 01', 'ma don 01' (chỉ cần có chữ 'mã' + 'số')"

    }

    user_input = interrupt(json.dumps(ask_response))

    # Câu trả lời bổ sung của người dùng có mã sku hay không
    sku = order_extract_sku(user_input)

    if sku:
        return Command(goto="order_detail_node", update={"messages":[HumanMessage(content=user_input)]})


    intent_llm = llm.with_structured_output(IntentResult)
    new_intent: IntentResult = intent_llm.invoke([
        SystemMessage(content=INTENT_SYSTEM),
        HumanMessage(content=user_input)
    ])


    if new_intent.intent == "order_detail":
        return Command(goto="order_detail_node",update={"messages":[HumanMessage(content=user_input)], "intent":"order_detail","tool_call_count": 0})
    elif new_intent.intent == "order_detail_missing_field":
        again_response = {
            "type": "order_detail_missing_field",
            "message": "Mình vẫn chưa thấy mã đơn hàng trong câu trả lời của bạn, bạn vui lòng kiểm tra lại và cung cấp mã đơn hàng cho mình nhé! Mã đơn hàng có thể ở dạng: Dạng chuẩn: ORDERSKU01, ORDERSKU02 hoặc Dạng nói tắt: 'mã đơn 01', 'mã số 02', 'cái số 01', 'ma don 01' (chỉ cần có chữ 'mã' + 'số')"
        }

        user_input2 = interrupt(json.dumps(again_response))

        sku2 = order_extract_sku(user_input2) or user_input2.strip()

        return Command(goto="order_detail_node",update={"messages":[HumanMessage(content=f"Cho tôi xem thông tin đơn hàng có mã {sku2}")], "intent":"order_detail","tool_call_count": 0})

    # Nếu vẫn không có mã đơn hàng, hoặc người dùng hỏi chủ đề khác → route theo intent mới
    goto = route_map.get(new_intent.intent,"unknown_node")

    return Command(goto=goto,update={
        "messages": [HumanMessage(content=user_input)],
        "intent": new_intent.intent,
        "tool_call_count": 0
    })