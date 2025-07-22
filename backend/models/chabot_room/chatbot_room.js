import mongoose from "mongoose";




const chatbotRoomSchema = new mongoose.Schema(
    {
        userId: { type: mongoose.Types.ObjectId, required: true ,  unique: true},
        title: { type: String, default: "Hội thoại mới" },
        isActive: { type: Boolean, default: true },
        messages: [
            {

                content: { type: mongoose.Schema.Types.Mixed, required: true },
                isBot: { type: Boolean, required: true },
                type: { type: String, required: true },
                interrupted: { type: Boolean, default: false },
                timeSent: { type: Date, required: true }
            }
        ]

    },{
        timestamps: true
    }
)

const chatbotRoomModel = mongoose.model('ChatbotRoom', chatbotRoomSchema)

export default chatbotRoomModel