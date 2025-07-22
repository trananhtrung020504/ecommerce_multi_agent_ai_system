import mongoose from "mongoose";

const orderCounterSchema = mongoose.Schema({
    _id: {
        type: String,
        default: "Order"
    },
    seq: {
        type: Number
    }
},{
    timestamps: true
})

const OrderCounter = mongoose.model("OrderCounter",orderCounterSchema)

export default OrderCounter