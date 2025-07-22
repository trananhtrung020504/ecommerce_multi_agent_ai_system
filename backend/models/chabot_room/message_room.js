import mongoose from "mongoose";


const messageChatbotRoomSchema = new mongoose.Schema(
    {
        userId: { type: mongoose.Types.ObjectId, required: true, ref: "User"},
        roomId: { type: mongoose.Types.ObjectId, required: true, ref: "ChatbotRoom"},
        message: { type: String, required: true },
        content: { type: mongoose.Schema.Types.Mixed, required: true },
        isBot: { type: Boolean, required: true },
        type: { type: String, required: true },
        interrupted: { type: Boolean, default: false },
    },{
        timestamps: true
    }
)


const messageChatbotRoomModel = mongoose.model('MessageChatbotRoom', messageChatbotRoomSchema)

export default messageChatbotRoomModel