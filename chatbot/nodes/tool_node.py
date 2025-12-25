from utils.logtime.log_time import log_time
from graph.graph import GraphState
from langgraph.types import Command
from tools.product_tools import product_tool_act
from tools.order_tools import order_tools_act
import json
from langchain_core.messages import AIMessage
from langchain_core.runnables import RunnableConfig
from schema.schema import ProductListResponse,ProductItem,TextResponse
from langgraph.graph import END

#  Node 2: Tool execution
@log_time("product_tool_node")
async def product_tool_node(state: GraphState) -> Command:
    last_message = state['messages'][-1]
    tool_input = {"messages": [last_message]}
    result = await product_tool_act.ainvoke(tool_input)
    intent = state.get('intent', 'products')
    tool_call_count = state.get('tool_call_count', 0) + 1
    print(f" product_tool_node result: {result}, intent: {intent}, tool_call_count: {tool_call_count}")
    tool_data = result.get("messages", [])
    if tool_data:
        try:
            # ToolNode tự động serialize dict → JSON string vào ToolMessage.content
            tool_content = json.loads(tool_data[-1].content)

            # Dọn messages: bỏ AIMessage có tool_calls và ToolMessage
            # Tránh lỗi OpenAI 400 khi gửi history lên (tool_calls phải có ToolMessage đi kèm)
            clean = [m for m in state['messages']
                     if not (isinstance(m, AIMessage) and m.tool_calls)
                     and m.__class__.__name__ != "ToolMessage"]

            if "products_query" in tool_content:
                products = tool_content["products_query"]
                final_response = ProductListResponse(
                    type="products_query",
                    message=f"Tìm thấy {len(products)} sản phẩm cho bạn!. Hiện đây là những sản phẩm bán chạy và hot nhất trong tuần này!" if products else "Xin lỗi, chúng tôi không tìm thấy sản phẩm nào phù hợp với yêu cầu của bạn.",
                    products=[ProductItem(**p) for p in products]
                )
                return Command(goto=END, update={
                    "messages": clean + [AIMessage(content=final_response.model_dump_json())],
                    "tool_call_count": 0
                })

            elif "products_suggestion" in tool_content:
                products = tool_content["products_suggestion"]
                final_response = ProductListResponse(
                    type="products_suggestion",
                    message=f"Mình xin gợi ý một số sản phẩm cho bạn nhé!",
                    products=[ProductItem(**p) for p in products]
                )
                return Command(goto=END, update={
                    "messages": clean + [AIMessage(content=final_response.model_dump_json())],
                    "tool_call_count": 0
                })

            elif "product_detail" in tool_content:
                product = tool_content["product_detail"]
                # Tạo response với structure: {type, product_detail, message}
                final_response_dict = {
                    "type": "product_detail",
                    "product_detail": product,
                    "message": "Đây là thông tin sản phẩm bạn cần!"
                }
                return Command(goto=END, update={
                    "messages": clean + [AIMessage(content=json.dumps(final_response_dict))],
                    "tool_call_count": 0
                })

            elif "error" in tool_content:
                response = TextResponse(type="unknown", message=tool_content["error"])
                return Command(goto=END, update={
                    "messages": clean + [AIMessage(content=response.model_dump_json())],
                    "tool_call_count": 0
                })

        except (json.JSONDecodeError, Exception) as e:
            print(f"product_tool_node parse error: {e}")

    # Fallback: parse thất bại → quay lại node gốc thử lại
    back_map = {
        "products":       "product_node",
        "product_detail": "product_detail_node",
    }
    goto = back_map.get(intent, "product_node")
    # **result Tương đương "messages": [ToolMessage]
    return Command(goto=goto, update={**result , "tool_call_count": tool_call_count})


# 1 Lưu ý trong quá trình học, chỉ reset state về trạng thái ban đầu khi xác định đích đến cuối cùng của nó là END, hoặc khi thất
# bại hoàn toàn 
async def order_tool_node(state: GraphState, config: RunnableConfig) -> Command:
    tool_call_count = state.get("tool_call_count",0) + 1
    clean = [m for m in state["messages"] if not (isinstance(m,AIMessage) and m.tool_calls) and m.__class__.__name__ != "ToolMessage"]

    # 1 Lỗi đã gặp ở phần này đó là gán 1 config mới hoàn toàn vào node order_tool_node, dẫn đến việc mất thread_id đã được gán ở server khi khởi tạo config ban đầu, nên khi gọi order_tools_act.ainvoke sẽ bị lỗi do thiếu thread_id
    # vd {"configurable":{"userId":state.get("userId","")}}  => config mới hoàn toàn, không có thread_id
    # Sau đó khi gọi ToolNode thực thi thì truyền config này vào dẫn đến lỗi do thiếu thread_id dẫn đến không biết State đó có những thông tin gì, nên không thể thực thi tool được

    # Merge userId vào config mà vẫn giữ thread_id
    if "configurable" not in config:
        # Mặc dù ở server đã khởi tạo config["configurable"], nhưng để đảm bảo không lỗi nếu có trường hợp nào đó config chưa có configurable, ta vẫn check và khởi tạo ở đây
        config["configurable"] = {}

    # Nếu configurable đã có, do phía server đã khởi tạo sẵn khi gán thread_id , nên giờ chỉ cần merge thêm userId vào là được
    # Và order_tools sẽ lấy userId này để lọc đơn hàng của user đó, tránh trả về đơn hàng của user khác
    config["configurable"]["userId"] = state.get("userId","")

    # print(f"order_tool_node config: {config}, state: {state}")
    last_message = state['messages'][-1]
    tool_input = {"messages": [last_message]}
    result = await order_tools_act.ainvoke(tool_input, config)


    messages = result.get('messages',[])
    intent = result.get("intent","order_detail")
    print(f"order_tool_node result: {result}, intent: {intent}, tool_call_count: {tool_call_count} , messages: {messages}")

    if messages:
        try:
            tool_message_content = json.loads(messages[-1].content)
            if "order_detail" in tool_message_content:
                order_detail = tool_message_content['order_detail']
                response_type = {
                    "type": "order_detail",
                    "message":  f"Tôi đã tìm thấy thông tin đơn hàng mà bạn yêu cầu. Đây là thông tin chi tiết đơn hàng của bạn!" if order_detail else "Xin lỗi, mình không tìm thấy đơn hàng nào phù hợp với yêu cầu của bạn.",
                    "order_detail": order_detail
                }
                return Command(goto=END,update={
                    "messages": clean + [AIMessage(content = json.dumps(response_type))],
                    "tool_call_count": 0,
                })

        except (json.JSONDecodeError, Exception) as e:
            print(f"order_tool_node parse error: {e}")



    final_msg = AIMessage(content=json.dumps({
        "type": "unknown",
        "message": "Xin lỗi, mình không tìm được thông tin đơn hàng phù hợp lúc này, bạn có thể thử lại với mã đơn hàng khác hoặc kiểm tra lại mã đơn hàng của mình nhé!. Mình cám ơn ạ!"
    }))

    return Command(goto=END, update={
        "messages": clean + [final_msg], # Tương đương "messages": [ToolMessage]
        "tool_call_count": 0 
    })