import logging
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.types import Command, interrupt
from langchain_core.messages import SystemMessage, HumanMessage, AIMessage
from server import llm
from schema.schema import TextResponse

logger = logging.getLogger(__name__)


text_response_llm = llm.with_structured_output(TextResponse)

MAX_TOOL_CALLS = 3


class GraphState(MessagesState):
    userId: str
    authToken: str
    intent: str
    tool_call_count: int

from nodes.tool_node import product_tool_node, order_tool_node
from nodes.intent_node import intent_router_node
from nodes.product_node import product_node,product_detail_node,product_missing_sku_node
from nodes.order_node import order_detail_node,order_missing_sku_node
from nodes.deposit_node import deposit_node
APP_QUESTION_SYSTEM = """
Bạn là trợ lý hỗ trợ khách hàng. Trả lời câu hỏi về cửa hàng/hệ thống.
Thông tin cửa hàng: [điền thông tin cửa hàng ở đây]
type luôn là app_question.
"""

UNKNOWN_SYSTEM = """
Bạn là trợ lý bán hàng. Câu hỏi không liên quan đến cửa hàng.
Lịch sự từ chối và gợi ý khách hỏi về sản phẩm.
type luôn là unknown.
"""

# ── Node 1d: Câu hỏi về app ───────────────────────────────────────────────────
def app_question_node(state: GraphState) -> Command:
    """Handle app-related questions."""
    try:
        user_text = state['messages'][-1].content
        structured = text_response_llm.invoke([
            SystemMessage(content=APP_QUESTION_SYSTEM),
            HumanMessage(content=user_text)
        ])
        logger.info(f"[App Question] Processed: {user_text[:50]}...")
        return Command(goto=END, update={
            "messages": [AIMessage(content=structured.model_dump_json())]
        })
    except Exception as e:
        logger.error(f"[App Question] Error: {e}")
        raise


# ── Node 1e: Ngoài phạm vi ────────────────────────────────────────────────────
def unknown_node(state: GraphState) -> Command:
    """Handle out-of-scope questions."""
    try:
        user_text = state['messages'][-1].content
        structured = text_response_llm.invoke([
            SystemMessage(content=UNKNOWN_SYSTEM),
            HumanMessage(content=user_text)
        ])
        logger.info(f"[Unknown] Out-of-scope question: {user_text[:50]}...")
        return Command(goto=END, update={
            "messages": [AIMessage(content=structured.model_dump_json())]
        })
    except Exception as e:
        logger.error(f"[Unknown] Error: {e}")
        raise

# ── Build Graph ───────────────────────────────────────────────────────────────
graph = StateGraph(GraphState)

graph.add_node('intent_node',         intent_router_node)
graph.add_node('product_node',        product_node)
graph.add_node('product_detail_node', product_detail_node)
graph.add_node('product_missing_sku_node', product_missing_sku_node)
graph.add_node('app_question_node',   app_question_node)
graph.add_node('unknown_node',        unknown_node)
graph.add_node('order_detail_node',  order_detail_node)
graph.add_node('deposit_node', deposit_node)
graph.add_node('product_tool_node',   product_tool_node)
graph.add_node("order_tool_node", order_tool_node)
graph.add_node("order_missing_sku_node", order_missing_sku_node)
graph.add_edge(START, 'intent_node')