import { ENV_VAR } from "../config/env_var/ENV_VAR.js"
import jwt from 'jsonwebtoken'
export const verifyToken = async (req,res,next) => {
    const authHeader = req.headers.authorization
    console.log('AccessToken ',authHeader);
    if(!authHeader || !authHeader.startsWith('Bearer ')){
        return res.status(401).json({
            success : false,
            message : "Không nhận được token"
        })
    }

    const token = authHeader.split(' ')[1]

    try{
        const decoded = jwt.verify(token, ENV_VAR.JWT_SECRET)

        req.userId = decoded.userId 
        next()
    }catch(e){
        if(e.name === "TokenExpiredError"){
            return res.status(401).json({
                message : "TokenExpiredError"
            })
        }

        return res.status(401).json({
            message : "Token không hợp lệ"
        })
    }
}