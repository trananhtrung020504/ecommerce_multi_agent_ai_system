import OrderCounter from "../models/order/order_counter.js"

export const getNextOrderNumber = async () => {
    const counter = await OrderCounter.findOneAndUpdate({
        _id: "Order"
    },{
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