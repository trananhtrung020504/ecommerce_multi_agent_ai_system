import mongoose from "mongoose";

const qrSchema = mongoose.Schema({
    token : {
        type:String,
        unique:true,
        required: true
    },
    userId:{
        type: mongoose.Types.ObjectId,
        ref: "User",
        required: true
    },
    type: {
        type: String,
        enum : ['verification','payment'],
        required :true
    },
    used: {
        type: Boolean,
        default: false
    },
    expiredAt:{
        type: Date,
    },

    revoke:{
        type: Boolean,
        default: false
    },
    image:{
        url: String,
        publicId:String
    }

},{
    timestamps: true
})

const QR_CODE = mongoose.model('QRCODE',qrSchema)

export default QR_CODE