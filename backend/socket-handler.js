  import { Server } from 'socket.io';
  import jwt from 'jsonwebtoken';
  import axios from 'axios';
  import { ENV_VAR } from './config/env_var/ENV_VAR.js';
import chatbotRoomModel from './models/chabot_room/chatbot_room.js';
import messageChatbotRoomModel from './models/chabot_room/message_room.js';

  const JWT_SECRET = ENV_VAR.JWT_SECRET;
  const PYTHON_BACKEND_URL = 'http://localhost:8000';

  function resolveBotContent(answerType, answer) {
    if (answerType === 'products_query' || answerType === 'products_suggestion') {
      return answer['products'] || [];
    }

    if (answerType === 'product_detail') {
      return answer['product_detail'] || {};
    }

    if (answerType === 'order_detail') {
      return answer['order_detail'] || {};
    }

    if (answerType === 'deposit_qr') {
      return answer['payment'] || {};
    }

    return answer['message'] || '';
  }


  const userSocketMap = new Map();

  function normalizeUserId(userId) {
    return String(userId || '');
  }

  export function getSocketByUserId(userId) {
    return userSocketMap.get(normalizeUserId(userId)) || null;
  }

  export function emitToUser(io, userId, eventName, data) {
    const normalizedUserId = normalizeUserId(userId);

    io.to(`user:${normalizedUserId}`).emit(eventName, data);
    return true;
  }

  export function getConnectedUsers() {
    return Array.from(userSocketMap.keys());
  }

  export function getUserConnectionCount(userId) {
    const socketId = userSocketMap.get(userId);
    return socketId ? 1 : 0;
  }

  export function initializeSocket(httpServer) {
    const io = new Server(httpServer, {
      cors: {
        origin: ['http://localhost:3000', 'http://localhost:3001', 'http://10.0.2.2:8000'],
        methods: ['GET', 'POST'],
        credentials: true
      }
    });

    io.on('connection', (socket) => {
      console.log(`[Socket] New connection: ${socket.id}`);

      try {

        const token = socket.handshake.auth.token;
        if (!token) {
          console.log(`[Socket] ${socket.id} - No token provided`);
          socket.disconnect();
          return;
        }


        let decoded;
        try {
          decoded = jwt.verify(token, JWT_SECRET);
        } catch (error) {
          console.error(` [Socket] ${socket.id} - JWT VERIFY FAILED:`, error.message);
          console.error(`   JWT_SECRET from env: ${JWT_SECRET?.substring(0, 20)}...`);
          console.error(`   Token: ${token?.substring(0, 50)}...`);
          socket.emit('error', { message: `Invalid token: ${error.message}` });
          socket.disconnect();
          return;
        }

        const userId = normalizeUserId(decoded.id);
        console.log(` [Socket] User ${userId} authenticated - Socket: ${socket.id}`);


        socket.join(`user:${userId}`);
        console.log(` [Socket] User ${userId} joined room: user:${userId}`);

        socket.userId = userId;
        socket.token = token;

        userSocketMap.set(userId, socket.id);
        console.log(` [UserMap] Added user ${userId} -> socket ${socket.id}`);

        socket.on('chat:send', async (data) => {
          try {
            const { question, threadId } = data;
            console.log(` [Chat] User ${userId} sent: "${question}"`);

            const room = await chatbotRoomModel.findOneAndUpdate({userId},{$setOnInsert:{userId,title : question.split(' ').slice(0, 10).join(' ')}},{new: true, upsert:true, setDefaultsOnInsert: true})



            const userMessage = await messageChatbotRoomModel.create({
              userId,
              roomId: room._id,
              isBot : false,
              type: 'user_question',
              message: question,
              content : '',
              interrupted: false
            })


            io.to(`user:${userId}`).emit('chat:user-chat-success', {
              data: userMessage
            })

            const response = await axios.post(
              `${PYTHON_BACKEND_URL}/chat`,
              {
                question,
                thread_id: room._id.toString(),
                user_id: userId
              },
              {
                headers: {
                  Authorization: `Bearer ${socket.token}`
                }
              }
            );


            const resData = response['data'];
            console.log('Response: python: ',resData );


            const answer = resData['answer']
            const answerType = resData['answer']['type']
            let botMessage;
            if(answerType == 'error'){

               botMessage = new messageChatbotRoomModel({
              userId,
              roomId : room._id,
              message: answer['message'] || '',
              content: '',
              isBot: true,
              type: 'error',
              interrupted: resData['debug']['is_interrupted'],
            })
              io.to(`user:${userId}`).emit('ai:response', {
                data: botMessage
              });
              return
            }

              botMessage = await messageChatbotRoomModel.create({
                userId,
                roomId : room._id,
                message: answer['message'] || '',
                content: resolveBotContent(answerType, answer),
                isBot: true,
                type: answerType,
                interrupted: resData['debug']['is_interrupted'],
              })


              io.to(`user:${userId}`).emit('ai:response', {
                data: botMessage
            });



            console.log(` [Chat] Python response for user ${userId}`);



          } catch (error) {
            console.error(` [Chat Error] User ${userId}:`, error.message);
            if (error.response?.data) {
              console.error(`   Python response: ${JSON.stringify(error.response.data)}`);
            }

            io.to(`user:${userId}`).emit('chat:error', {
              success: false,
              message: error.response?.data?.message || error.message || 'Chat processing failed'
            });
          }
        });

        socket.on('chat:history', async (data) => {
          try {
            const { limit = 50 } = data;
            console.log(` [History] User ${userId} requesting history`);

            const response = await axios.get(
              `${PYTHON_BACKEND_URL}/chat/history/${userId}?limit=${limit}`
            );

            io.to(`user:${userId}`).emit('chat:history:response', {
              success: true,
              data: response.data
            });

          } catch (error) {
            console.error(` [History Error] User ${userId}:`, error.message);

            io.to(`user:${userId}`).emit('chat:error', {
              success: false,
              message: 'Failed to fetch history'
            });
          }
        });

        socket.on('chat:clear', async () => {
          try {
            console.log(` [Clear] User ${userId} clearing history`);

            const response = await axios.delete(
              `${PYTHON_BACKEND_URL}/chat/history/${userId}`
            );

            io.to(`user:${userId}`).emit('chat:clear:response', {
              success: true,
              message: 'Chat history cleared'
            });

          } catch (error) {
            console.error(` [Clear Error] User ${userId}:`, error.message);

            io.to(`user:${userId}`).emit('chat:error', {
              success: false,
              message: 'Failed to clear history'
            });
          }
        });

        socket.on('disconnect', () => {
          console.log(` [Socket] User ${userId} disconnected - Socket: ${socket.id}`);
          userSocketMap.delete(userId);
          console.log(` [UserMap] Removed user ${userId} (remaining: ${userSocketMap.size})`);
        });

        socket.on('error', (error) => {
          console.error(` [Socket Error] User ${userId}:`, error);
        });

      } catch (error) {
        console.error(` [Connection Error] CRITICAL:`, error);
        console.error(`   Call stack:`, error.stack);
        socket.disconnect();
      }
    });

    return io;
  }
