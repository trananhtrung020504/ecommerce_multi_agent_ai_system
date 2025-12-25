import Product from "../models/product/product.js"


export const bai1 = async (req,res) => {
    const productsByCondition = await Product.aggregate([
        {
            $match: {
                gender:'female',
                isHot: false
            }
        },
        {
            $sort: {
                price: -1
            }
        },
        {
            $project : {
                name: 1,
                price:1,
                _id: 0
            }
        }
    ])

    return res.send(productsByCondition)
}


export const bai2 = async (req,res) => {
    const productsByCondition = await Product.aggregate(
        [
            {
                $group:{
                    _id: "$gender",
                    totalProducts: {$sum : 1},
                    averagePrice: {$avg: "$price"}
                }
            },
        ]
    )

    return res.send(productsByCondition)
}






export const bai3 = async (req,res) => {
    const productsByCondition = await Product.aggregate(
        [
            {
                $project: {
                    name:1,
                    price:1,
                    stock:1,
                    totalStock : {$multiply: ["$price","$stock"]},

                    firstMedia: {
                        $ifNull : [
                            {
                                $arrayElemAt:["$media",7]
                            },
                            null
                        ]
                    }
                }
            },
            {
                $match : {
                    totalStock : {$gt: 200000}
                }
            }
        ]
    )

    return res.send(productsByCondition)
}