from graph.graph import GraphState, MAX_TOOL_CALLS
from langgraph.graph import END
from langchain_core.messages import AIMessage,HumanMessage,SystemMessage
from langgraph.types import Command,interrupt
from server import llm
from tools.product_tools import product_tools
from schema.schema import TextResponse,IntentResult
from utils.logtime.log_time import log_time
from utils.extract.extract_sku import _product_extract_sku
from schema.schema import  IntentResult
from server import llm
from nodes.intent_node import INTENT_SYSTEM
from route_map import route_map
intent_llm = llm.with_structured_output(IntentResult)



MAX_TOOL_CALLS = 3

PRODUCT_SYSTEM = """
Bạn là trợ lý bán hàng nhiệt tình.
PHẢI gọi tool query_products hoặc product_suggestion để lấy dữ liệu thực tế.
KHÔNG tự bịa sản phẩm.
"""

PRODUCT_DETAIL_SYSTEM = """
Bạn là trợ lý bán hàng.
PHẢI gọi tool get_product_by_sku với mã SKU từ câu hỏi.
KHÔNG tự bịa thông tin sản phẩm.
"""

#  Node 1a: Tìm danh sách sản phẩm 
@log_time("product_node")
def product_node(state: GraphState) -> Command:
    llm_with_tools = llm.bind_tools(product_tools)
    user_text = state['messages'][-1].content
    tool_call_count = state.get('tool_call_count', 0)

    if tool_call_count >= MAX_TOOL_CALLS:
        response = TextResponse(
            type="unknown",
            message="Xin lỗi, mình không tìm được sản phẩm phù hợp lúc này."
        )
        return Command(goto=END, update={
            "messages": [AIMessage(content=response.model_dump_json())],
            "tool_call_count": 0
        })

    ai_message = llm_with_tools.invoke([
        SystemMessage(content=PRODUCT_SYSTEM),
        HumanMessage(content=user_text)
    ])

    # Check nếu LLM gọi tool
    if ai_message.tool_calls:
        return Command(goto="product_tool_node", update={"messages": [ai_message]})
    else:
        # LLM không gọi tool → return response luôn
        return Command(goto=END, update={"messages": [ai_message], "tool_call_count": 0})


#  Node 1b: Tra cứu theo SKU
@log_time("product_detail_node")
def product_detail_node(state: GraphState) -> Command:
    llm_with_tools = llm.bind_tools(product_tools)
    user_text = state['messages'][-1].content
    tool_call_count = state.get('tool_call_count', 0)

    if tool_call_count >= MAX_TOOL_CALLS:
        response = TextResponse(
            type="unknown",
            message="Xin lỗi, mình không tìm được sản phẩm phù hợp lúc này."
        )
        return Command(goto=END, update={
            "messages": [AIMessage(content=response.model_dump_json())],
            "tool_call_count": 0
        })

    # Extract SKU từ câu tự nhiên → chuẩn hóa câu hỏi trước khi gửi LLM
    sku = _product_extract_sku(user_text)
    print(f"--- [product_detail_node] extracted sku='{sku}' ---")

    query_text = f"Cho tôi xem thông tin sản phẩm có mã {sku}" if sku else user_text

    ai_message = llm_with_tools.invoke([
        SystemMessage(content=PRODUCT_DETAIL_SYSTEM),
        HumanMessage(content=query_text)
    ])

    # Check nếu LLM gọi tool
    if ai_message.tool_calls:
        return Command(goto="product_tool_node", update={"messages": [ai_message]})
    else:
        # LLM không gọi tool → return response luôn
        return Command(goto=END, update={"messages": [ai_message], "tool_call_count": 0})


#  Node 1c: Thiếu SKU → interrupt chờ user nhập 
def product_missing_sku_node(state: GraphState) -> Command:
    ask_response = TextResponse(
        type="product_detail_missing_field",
        message="Bạn ơi, cho mình biết mã sản phẩm (SKU) được không ạ? "
                "Mã thường có dạng PRODUCTSKU + số, ví dụ PRODUCTSKU18."
    )

    # Graph dừng tại đây, lưu state vào SQLite, chờ user nhập
    user_input = interrupt(ask_response.model_dump_json())

    # Resume: kiểm tra user bổ sung SKU hay hỏi chủ đề mới
    sku = _product_extract_sku(user_input)

    if sku:
        # Có SKU → đi thẳng product_detail_node
        return Command(goto="product_detail_node", update={
            "messages": [HumanMessage(content=f"Cho tôi xem sản phẩm có mã {sku}")],
            "intent": "product_detail",
            "tool_call_count": 0,
        })

    # Không có SKU → classify lại intent
    new_intent: IntentResult = intent_llm.invoke([
        SystemMessage(content=INTENT_SYSTEM),
        HumanMessage(content=user_input)
    ])
    print(f"--- [missing_sku_node] re-classify  {new_intent.intent} ---")

    if new_intent.intent == "product_detail_missing_field":
        # Vẫn thiếu SKU → hỏi lại lần 2
        ask_again = TextResponse(
            type="product_detail_missing_field",
            message="Mình chưa tìm được mã sản phẩm. "
                    "Bạn có thể cho mình mã SKU không ạ? Ví dụ: PRODUCTSKU18"
        )
        user_input2 = interrupt(ask_again.model_dump_json())
        sku2 = _product_extract_sku(user_input2) or user_input2.strip()
        return Command(goto="product_detail_node", update={
            "messages": [HumanMessage(content=f"Cho tôi xem sản phẩm có mã {sku2}")],
            "intent": "product_detail",
            "tool_call_count": 0,
        })

    # Chủ đề mới → route theo intent mới

    goto = route_map.get(new_intent.intent, "unknown_node")
    return Command(goto=goto, update={
        "messages": [HumanMessage(content=user_input)],
        "intent": new_intent.intent,
        "tool_call_count": 0,
    })