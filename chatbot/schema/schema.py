from pydantic import BaseModel, Field
from typing import Literal, Union, List, Optional

# reasoning: str = Field(description="Giải thích ngắn")
# xong nên không cần nữa, thêm vào chỉ tốn thêm token output mặc dù hiện tại 7 lượt request chỉ tốn 16 đồng haha


class ProductSKUExtractResult(BaseModel):
    sku: Optional[str] = Field(
        description="Mã SKU dạng PRODUCTSKU + số, ví dụ PRODUCTSKU15. None nếu không tìm thấy."
    )

class OrderSKUExtractResult(BaseModel):
    sku: Optional[str] = Field("Mã SKU đơn hàng có dạng ORDERSKU + số , vd: ORDERSKU15. None nếu không tìm thấy")

# ── Intent classifier schema ──────────────────────────────────────────────────
# reasoning: str = Field(description="Giải thích ngắn tại sao classify như vậy")
# Giống như giải thích ở trên của SKU thì hiện tại cũng ko cần trường này trong IntentResult

# Khi call lên llm thì nó sẽ ưu tiên đọc system prompt, sau đó nó sẽ xem structure xem có những field nào cần điền
# sau khi xác nhận những field cần điền thì nó sẽ bắt đầu đọc description để điền các field đó
class IntentResult(BaseModel):
    intent: Literal[
        "products",
        "product_detail",
        "product_detail_missing_field",
        "app_question",
        "unknown",
        "order_detail",
        "order_detail_missing_field",
        "deposit"
    ] = Field(description="Loại intent của câu hỏi")


# ── Product response schemas ──────────────────────────────────────────────────
class MediaItem(BaseModel):
    publicId: str
    source: str
    type: str


class ProductItem(BaseModel):
    id: str = Field(alias="_id")
    productCode: str
    name: str
    price: float
    slug: str
    size: Optional[str] = None
    gender: Optional[str] = None
    stock: int
    averageScore: float
    numberOfReviews: str
    isHot: bool
    thumbnail: Optional[MediaItem] = None   
    description_short: Optional[str] = None  # lấy dòng đầu tiên trong description

    class Config:
        populate_by_name = True





# ── API response schemas — Flutter sẽ parse theo type ────────────────────────
class ProductListResponse(BaseModel):
    type: Literal["products", "product_detail", "products_query", "products_suggestion"]
    message: str           # câu giới thiệu ngắn của AI
    products: List[ProductItem]


class TextResponse(BaseModel):
    type: Literal[
        "product_detail_missing_field",
        "app_question",
        "unknown",
        "error"
    ]
    message: str