import mongoose from "mongoose";

const shippingMethodSchema = mongoose.Schema({
    title:{
        type: String,
        required: true
    },
    subTitle: {
        type: String,
        required: true
    },
    slug: {
        type: String,
        required: true
    },
    price : {
        type: Number,
        required: true,
    },
    isActive: {
        type: Boolean,
        default: true
    }
},{
    timestamps: true
})







const ShippingMethod = mongoose.model('ShippingMethod',shippingMethodSchema)

export default ShippingMethod