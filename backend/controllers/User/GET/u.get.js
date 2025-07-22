import { generateToken } from "../../../config/jwt/jwt.js";
import { ENV_VAR } from "../../../config/env_var/ENV_VAR.js";
import User from "../../../models/user/user.model.js";
import Profile from "../../../models/user/profile.model.js";


export const checkAuth = async (req,res) => {
    try{
        console.log('Đang check auth');

        const user = await User.findById(req.userId).select('-password -refreshToken -__v -providers')

        const delay = (ms) => {
            return new Promise((resolve,reject) => setTimeout(resolve,ms))
        }


        return res.status(200).json({
            user
        })
    }catch(e){
        console.log(`Lỗi Server: ${e}`)
        res.status(500).json({
            message : `Lỗi Server ${e}`
        })
    }
}

export const getUserProfile = async (req,res) => {

















    const profile = await Profile.findOne({userId:req.userId}).select('userId fullName dateOfBirth avatar')

    if(!profile){
        return res.status(404).json({
            message: "Không tìm thấy thông tin người dùng của tài khoản này"
        })
    }

    return res.status(200).json({
        profile
    })
}

export const refreshToken = async (req,res) => {
    try{
        const oldRefreshToken = req.body.refreshToken

        if(!refreshToken) {
            return res.status(401).json({
                message: "Không nhận được Refresh-Token"
            })
        }

        const user = await User.findOne({refreshToken: oldRefreshToken}).select('_id')

        if(!user) {
            return res.status(404).json({
                message:"Không tìm thấy người dùng với Refresh-Token này"
            })
        }

        try{
                const decoded = jwt.verify(oldRefreshToken, ENV_VAR.JWT_SECRET)

                const user = await User.findById(decoded.userId).select('_id role')

                if(!user){
                    return res.status(401).json({
                        message: "Không tìm thấy người dùng với Refresh-Token này"
                    })
                }

                const userId = user._id
                const role = user.role
                const {accessToken,refreshToken} = generateToken({userId,role})

                return res.status(200).json({
                    accessToken,
                    refreshToken
                })


        }catch(e){
            if(e.name === 'TokenExpiredError'){
                return res.status(401).json({
                    message : 'RefreshTokenExpired'
                })
            }

            return res.status(401).json({
                message: "Refresh-Token không hợp lệ"
            })
        }
    } catch(e) {
        console.log(`Lỗi Server : ${e}`);
        res.status(500).json({
            message : `Lỗi Server: ${e}`
        })
    }
}



export const testDeeplink = async (req, res) => {
    console.log('Đã vào đây');

    const token = 'Anh Trung ngu';


    return res.redirect(`laptrinhdidong://test?token=${token}`);
  };