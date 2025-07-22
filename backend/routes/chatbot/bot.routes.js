import express from 'express'
import { getMessageConversation } from '../../controllers/BOT/GET/chatbot.get.js';


const router = express.Router()

router.get('/get-history', getMessageConversation)



export default router;