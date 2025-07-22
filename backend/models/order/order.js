import mongoose from "mongoose";
const orderSchema = mongoose.Schema({
    orderCode: {
        type: String,
        required: true,
        unique: true
    },
    userId : {
        type: mongoose.Types.ObjectId,
        ref: "User",
        required: true,
    },
    shippingMethodId : {
        type: mongoose.Types.ObjectId,
        ref: "ShippingMethod",
        required: true
    },
    items: [
        {
            productId : {
                type: mongoose.Types.ObjectId,
                required: true,
                ref: "Product"
            },
            quantity : {
                type: Number,
                required: true
            },
            price: {
                type: Number,
                required: true
            },
            isReview: {
                type: Boolean,
                default: false
            }
        }
    ],
    transactionId: {
        type: mongoose.Types.ObjectId,
        ref: "TransactionWallet",
        required : true
    },
    beforePrice: {
        type: Number,
        required: true
    },
    discount : {
        type: Number,

    },

    totalAmount:{
        type:Number,
        required: true
    },
    status: {
        type: String,
        enum: ['pending',"confirmed",'shipping','delivered','cancelled'],
        required :true
    },
},{
    timestamps:true
})

const Order = mongoose.model('Order',orderSchema)

export default Order;