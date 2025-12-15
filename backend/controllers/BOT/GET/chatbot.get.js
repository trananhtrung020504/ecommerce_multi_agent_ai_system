import chatbotRoomModel from "../../../models/chabot_room/chatbot_room.js"
import messageChatbotRoomModel from "../../../models/chabot_room/message_room.js"

export const getMessageConversation = async (req,res) => {
    const userId = req.userId
    console.log('Get UserID: ',userId);
    const conversation = await chatbotRoomModel.findOneAndUpdate({
        userId
    },{
        $setOnInsert: {
            userId: userId
        }
    },{
        new: true,
        upsert:true,
        setDefaultsOnInsert: true
    })


    const messages = await messageChatbotRoomModel.find({
        userId,
        roomId: conversation._id
    }).sort({ createdAt: 1 })

    return res.status(200).json({messages,threadId: conversation._id})  
}