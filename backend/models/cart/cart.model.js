import mongoose from "mongoose";

const cartSchema = mongoose.Schema({
    userId: {
        type: mongoose.Types.ObjectId,
        ref: "User",
        required: true,
        index: true
    },
    products : [
        {
            productId : {
                type: mongoose.Types.ObjectId,
                required: true,
                ref: "Product",
            },
            quantity: {
                type: Number,
                default: 1
            }
        }
    ],

    totalProducts: {
        type: Number,
        default: 0
    }
},{
    timestamps: true
})

const Cart = mongoose.model('Cart',cartSchema)

export default Cart;