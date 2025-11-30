from langchain_core.messages import AIMessage,HumanMessage,SystemMessage
from schema.schema import ProductSKUExtractResult, OrderSKUExtractResult
from server import llm

# Có thể tái sử dụng hàm này bằng cách thêm tham số code, nhưng mà mình muốn viết riêng 1 hàm tương tự để luyện code
#  extract SKU từ câu tự nhiên
def _product_extract_sku(user_input: str) -> str | None:
    """
    Extract mã SKU từ input tự nhiên của user.
    "PRODUCTSKU15"        → "PRODUCTSKU15"
    "mã 15"               → "PRODUCTSKU15"
    "hình như mã là 15"   → "PRODUCTSKU15"
    "PRODUCTsku15"        → "PRODUCTSKU15"
    "abc xyz"             → None
    """
    import re

    # Bước 1: Regex tìm PRODUCTSKU + số (hoa thường lẫn lộn)
    # \s*(\d+) lấy số và xoá khoảng trắng trước số nếu có
    match = re.search(r'PRODUCTSKU\s*(\d+)', user_input.upper())
    if match:
        return f"PRODUCTSKU{match.group(1)}"

    # Bước 2: Lấy số độc lập, không có chữ tồn tại trong số (SKU123 -> Không lấy , 123 -> lấy)
    number_match = re.search(r'\b(\d+)\b', user_input)
    if number_match:
        return f"PRODUCTSKU{number_match.group(1)}"

    # Bước 3: LLM fallback cho câu phức tạp
    extract_llm = llm.with_structured_output(ProductSKUExtractResult)

    result = extract_llm.invoke([
        SystemMessage(content="""
        Extract mã SKU sản phẩm từ câu của user.
        Mã SKU LUÔN có dạng PRODUCTSKU + số (vd: PRODUCTSKU15, PRODUCTSKU18).
        Quy tắc:
        - "productsku15", "PRODUCTsku15", "PRODUCTSKU 15" → PRODUCTSKU15
        - "mã 15", "số 18", "cái mã 15 đó" → PRODUCTSKU15, PRODUCTSKU18
        - Không tìm thấy số nào → sku = null
        """),
        HumanMessage(content=user_input)
    ])
    return result.sku



def order_extract_sku(user_input: str) -> str | None:
    import re
    match = re.search(r"ORDERSKU\s*(\d+)",user_input.upper())
    if match:
        return f"ORDERSKU{number_match.group(1)}"
    number_match = re.search(r"\b(\d+)\b",user_input)
    if number_match:
        return f"ORDERSKU{number_match.group(1)}"


    extract_llm = llm.with_structured_output(OrderSKUExtractResult)
    SystemPrompt = """
    Extract mã SKU từ đơn hàng của user.
    Mã SKU LUÔN có dạng ORDERSKU + số (vd: ORDERSKU15, ORDERSKU18)
    Quy tắc:
    - "orderSku15" , "oderSKU15", "skuorder15" , "SkuOrder15" -> ORDERSKU15
    - "mã 18" , "đơn hàng mã 18" , "đó mã 15" , "số 18" -> ORDERSKU18, ORDERSKU15
    - Không tìm thấy số nào -> sku = null
    """

    result = extract_llm.invoke([
        SystemMessage(content=SystemPrompt),
        HumanMessage(content=user_input)
    ])

    result.sku

