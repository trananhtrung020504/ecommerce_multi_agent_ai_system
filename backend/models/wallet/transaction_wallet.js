import mongoose from 'mongoose'

const transactionWalletSchema = mongoose.Schema({
    userId : {
        type : mongoose.Types.ObjectId,
        ref: "User",
        required: true
    },
    walletId : {
        type: mongoose.Types.ObjectId,
        ref : "Wallet",
        required: true,
    },
    type : {
        type: String,
        uppercase:true,
        trim:true,
        required:true,
        enum:["DEPOSIT",'SPEND','REFUND']
    },
    status: {
        type:String,
        enum:['pending','paid','failed'],
        default: 'pending'
    },
    paymentMethod: {
        type: String,
        enum:['VNPAY','ZALOPAY','XU'],
        required: true
    },

    transactionCode : {
        type: String,
        required: true,
        unique: true
    },


    transactionNo : {
        type: String,
    },

    amount: {
        type: Number,
        required: true
    },

    paidAt : Date,


    balanceAfter: {
        type: Number,
    },
    orderUrl: {
        type: String,
    },
    zpTransToken: {
        type: String,
    },
    chatRoomId: {
        type: mongoose.Types.ObjectId,
        ref: 'ChatbotRoom'
    }
},{
    timestamps: true
})

const TransactionWallet = mongoose.model('TransactionWallet',transactionWalletSchema)

export default TransactionWallet