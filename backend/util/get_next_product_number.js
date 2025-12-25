import ProductCounter from "../models/product/product_counter.js"

export const getNextProductNumber = async () => {
    const counter = await ProductCounter.findOneAndUpdate(
        {
            _id: "product"
        },
        {
            $inc: {
                "seq": 1
            }
        },
        {
            new: true,
            upsert: true
        }
    )

    return counter.seq
}