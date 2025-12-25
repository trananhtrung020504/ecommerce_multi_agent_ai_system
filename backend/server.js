import express from 'express'
import { createServer } from 'http'
import cookieParser from 'cookie-parser'
import cors from 'cors'
import './config/passport/passport.js'
import passport from 'passport';
import { ENV_VAR } from './config/env_var/ENV_VAR.js';
import { connectDB } from './config/db/db.js';
import { initRoutes } from './routes/index.js';
import { initializeSocket } from './socket-handler.js';
const app = express()
const PORT = ENV_VAR.PORT


const httpServer = createServer(app)


const corsOptions = {
  origin: ['http://localhost:3000', 'http://localhost:3001', 'http://127.0.0.1:3000', 'http://127.0.0.1:3001'],
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  optionsSuccessStatus: 200
}


app.use(cors(corsOptions))
app.use(express.json())
app.use(express.urlencoded({ extended: true }))
app.use(cookieParser())



app.use(passport.initialize())



const io = initializeSocket(httpServer);


initRoutes(app, io)


app.use((err, req, res, next) => {
  console.error(err);
  return res.status(500).json({ message: `Internal server error: ${err}` });
});

httpServer.listen(PORT, async (req, res) => {
  await connectDB()
})











