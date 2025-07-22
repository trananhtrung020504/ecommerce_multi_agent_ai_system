import mongoose from "mongoose";

const voucherSchema = mongoose.Schema({
    discountPercent: {
        type: Number,
        required: true
    },
    voucherCode : {
        type: String,
        required: true,
        uppercase:true
    },
    isActive : {
        type :Boolean,
        default : true
    },
    name : {
        type: String,
        required: true
    },
    slug : {
        type: String,
        required: true,
        unique: true
    },
    quantity : {
        type: Number,
        required :true
    },
    startDate : {
        type: Date,
        default: () => new Date()
    },
    expiresAt : {
        type : Date,
        required : true
    }
},{
    timestamps:true
})

const Voucher = mongoose.model('Voucher',voucherSchema)

export default Voucher