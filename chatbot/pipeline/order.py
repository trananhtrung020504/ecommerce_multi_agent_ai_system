from bson import ObjectId


def pipeline_order_detail(order_code: str, user_id: str) -> list:
    pipeline = [
        {
            "$match":
                {
                    "orderCode": order_code, "userId": ObjectId(user_id)
                }
        },

        # Dựa vào productId trong items
        # Lấy thông tin chi tiết của sản phẩm đó 
        # gán toàn bộ đó vào product_docs
        {
            "$lookup": 
            {
                "from": "products",
                "localField": "items.productId",
                "foreignField": "_id",
                "as": "product_docs"
            }
         },
        {
            "$project": {
                "orderCode": 1,
                "totalAmount": 1,
                "status": 1,
                "items": {
                    "$map":{ # Lặp qua từng phần tử của mảng và transforms nó thành 1 dạng mới
                        "input": "$items", # mảng cần lặp (bắt buộc)
                        "as": "item", # tên biến đại diện khi lặp
                        "in":{ # logic để tạo ra 1 transform mới

                            # $: dùng để truy cập biến hiện tại
                            # $$: dùng để truy cập biến mà mình đặt trong phần "as"
                            "quantity": "$$item.quantity", 
                            "price": "$$item.price",
                            "isReview":"$$item.isReview",
                            "_id":"$$item._id",
                            "product":{ # Tạo một field mới product
                                "$arrayElemAt":[ # filter luôn trả về mảng, vậy nên dùng $arrayElemAt để lấy phần tử đầu tiên của mảng đó, vì mình chỉ mong muốn có 1 product_doc nào đó có _id trùng với productId của item thôi
                                    {
                                        "$filter":{ # Lặp qua toàn bộ product_docs,
                                            "input":"$product_docs",
                                            "as": "p",# mỗi phần tử gọi là p
                                            "cond":{"$eq":["$$p._id","$$item.productId"]} # Giữ lại product_doc nào có _id trùng với id item
                                        }
                                    },
                                    0
                                ]
                            }
                        }
                    }
                }

            }
        }
    ]
    return pipeline


