import mongoose from "mongoose";

const walletSchema = mongoose.Schema({
    userId : {
        type: mongoose.Types.ObjectId,
        ref:"User",
        required:true,
        unique: true
    },
    balanceAfter: {
        type:Number,
        default:0
    },
    isActive: {
        type:Boolean,
        default: true
    }
})

const Wallet = mongoose.model('Wallet',walletSchema)

export default Wallet;