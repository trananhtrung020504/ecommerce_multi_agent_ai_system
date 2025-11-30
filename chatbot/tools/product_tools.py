from typing import Optional
from langchain_core.tools import tool
from utils.format.format_doc import format_product_item
from langgraph.prebuilt import ToolNode



@tool()
async def query_products(
    keyword: Optional[str] = None,
    max_price: Optional[float] = None,
    min_price: Optional[float] = None,
    price: Optional[int] = None,  # e.g. "100-500"
    limit: int = 5
) -> dict:
    """
    Tìm sản phẩm theo từ khoá và khoảng giá.
    - keyword: tên sản phẩm (vd: 'áo', 'bàn phím')
    - max_price: giá tối đa
    - min_price: giá tối thiểu
    - limit: số lượng kết quả
    - price: Tìm chính xác sản phẩm có giá (vd: Có sản phẩm nào giá 250000đ không? → price="250000")
    - Nếu price có giá trị, sẽ tìm sản phẩm có giá đúng bằng price, bỏ qua max_price và min_price và ngược lại 
    """
    from server import db

    print(f" Querying products with keyword='{keyword}', price={price}, max_price={max_price}, min_price={min_price}, limit={limit}")

    query = {}
    if keyword:
        query['name'] = {"$regex": keyword, "$options": "i"}
    if price:
        query['price'] = price
    if max_price is not None or min_price is not None:
        query['price'] = {}
        if max_price is not None:
            query['price']['$lte'] = max_price
        if min_price is not None:
            query['price']['$gte'] = min_price

    products = await db['products'].find(query).to_list(length=limit)
    return {"products_query": [format_product_item(p) for p in products]}


@tool()
async def get_product_by_sku(sku: str) -> dict:
    """
    Lấy thông tin chi tiết sản phẩm theo mã SKU.
    - sku: mã sản phẩm, ví dụ 'PRODUCTSKU18'
    """
    from server import db

    product = await db['products'].find_one({"productCode": sku})

    if not product:
        return {"error": f"Không tìm thấy sản phẩm với mã {sku}"}

    return {"product_detail": format_product_item(product)}

# Sử dụng công cụ này khi người dùng cần biết ứng dụng có những sản phẩm nào
@tool()
async def product_suggestion(limit: int = 1) -> dict:
    """
    Gợi ý sản pẩm cho người dùng
    - limit: số lượng kết quả
    """
    from server import db

    products = await db['products'].find().to_list(length=limit)
    return {"products_suggestion": [format_product_item(p) for p in products]}


product_tools = [query_products, get_product_by_sku, product_suggestion]
product_tool_act = ToolNode(product_tools)