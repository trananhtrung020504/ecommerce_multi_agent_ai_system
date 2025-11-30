from bson.objectid import ObjectId
import datetime


def format_mongo_doc(doc):
    if doc is None:
        return None
    if isinstance(doc, list):
        return [format_mongo_doc(item) for item in doc]
    if isinstance(doc, dict):
        new_doc = {}
        for key, value in doc.items():
            if isinstance(value, ObjectId):
                new_doc[key] = str(value)
            elif isinstance(value, datetime.datetime):
                new_doc[key] = value.isoformat()
            elif isinstance(value, (dict, list)):
                new_doc[key] = format_mongo_doc(value)
            else:
                new_doc[key] = value
        return new_doc
    if isinstance(doc, ObjectId):
        return str(doc)
    return doc


def format_product_item(raw: dict) -> dict:
    """Chuyển raw mongo doc thành ProductItem-friendly dict."""
    formatted = format_mongo_doc(raw)

    # Lấy ảnh đầu tiên trong media
    media = formatted.get("media", [])
    thumbnail = media[0] if media else None

    # Lấy dòng đầu tiên trong description
    description = formatted.get("description", [])
    if isinstance(description, list):
        description_short = description[0] if description else None
    else:
        description_short = str(description)[:200] if description else None

    return {
        "_id": formatted.get("_id", ""),
        "productCode": formatted.get("productCode", ""),
        "name": formatted.get("name", ""),
        "price": formatted.get("price", 0),
        "slug": formatted.get("slug", ""),
        "size": formatted.get("size"),
        "gender": formatted.get("gender"),
        "stock": formatted.get("stock", 0),
        "averageScore": formatted.get("averageScore", 0),
        "numberOfReviews": str(formatted.get("numberOfReviews", "0")),
        "isHot": formatted.get("isHot", False),
        "thumbnail": thumbnail,
        "description_short": description_short,
    }