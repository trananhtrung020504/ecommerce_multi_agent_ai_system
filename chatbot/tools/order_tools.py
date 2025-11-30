from langchain_core.tools import tool
from utils.format.format_doc import format_mongo_doc
from langgraph.prebuilt import ToolNode
from langchain_core.runnables import RunnableConfig
from bson import ObjectId
from pipeline.order import pipeline_order_detail
@tool()
async def getOrderDetailByOrderCode(order_code: str, config: RunnableConfig) -> dict:
    """
    Sử dụng công cụ này để lấy thông tin chi tiết đơn hàng theo mã đơn hàng. Khi người dùng hỏi về tình trạng đơn hàng, hoặc muốn biết chi tiết đơn hàng.:

    Args:
        order_code: mã đơn hàng (vd: ORDERSKU01, ORDERSKU02)
    """
    from server import db

    # Lấy userId từ config để lọc đơn hàng của user đó
    user_id = config["configurable"].get("userId","")

    # Hiện tại thiếu catch lỗi khi user_id none
    if not user_id:
        print("getOrderDetailByOrderCode tool error: userId is missing in config")
        return {
            "order_detail": None
        }


    # Đã viết trong folder pipeline/order.py, để tách biệt phần logic truy vấn dữ liệu ra khỏi phần định nghĩa tool, giúp code rõ ràng hơn, dễ bảo trì và tái sử dụng hơn
    pipeline = pipeline_order_detail(order_code, user_id)
    order_detail_list = await db['orders'].aggregate(pipeline=pipeline).to_list(length=1)
    # print(f"getOrderDetailByOrderCode tool called with order_code: {order_code}, user_id: {user_id}, order_detail: {order_detail_list}")
    order_detail = order_detail_list[0] if order_detail_list else None

    format_order_detail = format_mongo_doc(order_detail) if order_detail else None

    return {
        "order_detail": format_order_detail
    }


order_tools = [getOrderDetailByOrderCode]
order_tools_act = ToolNode(order_tools)


