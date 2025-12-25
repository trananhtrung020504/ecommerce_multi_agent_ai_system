import logging
from utils.logtime.log_time import log_time
from graph.graph import GraphState
from langgraph.types import Command
from schema.schema import IntentResult
from langchain_core.messages import HumanMessage, SystemMessage
from server import llm
from route_map import route_map
logger = logging.getLogger(__name__)

intent_llm = llm.with_structured_output(IntentResult)


INTENT_SYSTEM = """
Bạn là Intent Classifier.
Phân tích câu hỏi và trả về intent

Các intent hợp lệ:
1. products: người dùng hỏi cửa hàng có sản phẩm gì  hoặc hỏi về sản phẩm có kèm theo giá tiền (vd: "Có sản phẩm nào giá 250000đ không?") hoặc khi cần gợi ý sản phẩm từ cửa hàng 
2. product_detail: Người dùng hỏi về sản phẩm và ĐÃ CUNG CẤP mã định danh (Có sản phẩm nào mã PRODUCTSKU18 không? "Cho mình xem sản phẩm mã số 18" )
   Mã này có thể là:
   - Dạng chuẩn: PRODUCTSKU18
   - Dạng nói tắt: "mã 25", "mã số 18", "cái số 25", "ma 25" (chỉ cần có chữ 'mã' + 'số')
3. product_detail_missing_field: Người dùng hỏi về sản phẩm (Giá,màu,size) nhưng tuyệt đối KHÔNG có bất kì mã số hay định danh đi kèm
   Ví dụ: "Cái áo này giá sao", "Cho xem ảnh thật"
4. app_question: hỏi về cửa hàng/hệ thống
5. unknown: không liên quans
6. order_detail: Người dùng hỏi về đơn hàng và đã cung cấp mã định danh đơn hàng (vd: "Tôi muốn xem thông tin đơn hàng ORDERSKU01", ),
7. order_detail_missing_field: Người dùng hỏi về đơn hàng nhưng tuyệt đối KHÔNG có bất kì mã số hay định danh đi kèm (vd: "Đơn hàng của tôi sao rồi?", "Khi nào thì giao hàng?")
8. deposit: Người dùng muốn nạp tiền vào ví (vd: "Tôi muốn nạp tiền 20000", "Nạp cho tôi 50k", "nạp ví 100000", "nạp 10 nghìn", "nạp 1 trăm nghìn", "nạp 50")

Quy ước hiểu số tiền tiếng Việt cho intent deposit:
- "50" trong ngữ cảnh nạp tiền mặc định hiểu là 50k = 50000
- "10 nghìn" / "10 ngàn" = 10000
- "1 trăm nghìn" = 100000
- "50k" = 50000
- "2 triệu" = 2000000
- Các dạng "20.000" hoặc "20,000" hoặc "20000" đều hiểu là 20000
"""

# Node 0: Intent router -> Nhiệm vụ điều hướng tới node tương ứng thôi, tối ưu token hết mức có thể
# LLM sẽ phân loại intent sau đó điều hướng tới node, node sẽ thực hiện logic thủ công trước, khi logic ko xử lí được thì mới call llm
@log_time("intent_router")
def intent_router_node(state: GraphState) -> Command:
    """Route user query to appropriate node based on intent classification."""
    try:
        user_text = state['messages'][-1].content

        result: IntentResult = intent_llm.invoke([
            SystemMessage(content=INTENT_SYSTEM),
            HumanMessage(content=user_text)
        ])

        logger.info(f"[Intent Classification] Intent: {result.intent}")

        goto = route_map.get(result.intent, "unknown_node")

        return Command(goto=goto, update={
            "intent": result.intent,
            "tool_call_count": 0,
        })
    except Exception as e:
        logger.error(f"[Intent Classification] Error: {e}")
        raise
