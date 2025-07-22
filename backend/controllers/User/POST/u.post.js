import { generateToken } from "../../../config/jwt/jwt.js";
import { sendEmailVerification, sendVerificationSuccessEmail, sendWelcomeGoogleEmail } from "../../../config/mail/mail.controller.js";
import bcrypt from 'bcryptjs'
import crypto from 'crypto'
import { randomCode } from "../../../util/random_verifycation_code.js";
import cryptojs from 'crypto-js'
import qrcode from 'qrcode'
import { sendVerificationSucessEmailTemplate, sendVerifyEmailTemplates } from "../../../config/mail/mail.template.js";
import { uploadQrToCloudinary } from "../../../services/upload.service.js";
import User from "../../../models/user/user.model.js";
import Profile from "../../../models/user/profile.model.js";
import QR_CODE from "../../../models/qr/qrcode.model.js";
import { ENV_VAR } from "../../../config/env_var/ENV_VAR.js";
import { generateTokenResetPassword } from "../../../util/generate_token_reset_password.js";
import { OAuth2Client } from 'google-auth-library';

export const signUpEmail = async (req,res) => {
    console.log('Signup chạy');
    try{
        const {email,password} = req.body;

        if(!email || !password){
            return res.status(400).json({
                message: "Vui lòng điền đầy đủ tất cả các trường"
            })
        }

        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

        if(!emailRegex.test(email)){
            return res.status(400).json({
                message : "Email không hợp lệ"
            })
        }

        const user = await User.findOne({email})

        if(user){
            return res.status(400).json({
                message : "Email đã tồn tại"
            })
        }

        const code = randomCode()

        const salt = await bcrypt.genSalt(10)
        const hashedPassword =  await bcrypt.hash(password,salt)

        let newUser = await User.create({
            email,
            password: hashedPassword,
            emailCode: code,
            emailCodeExpiresAt: Date.now() +  60 * 60 * 1000
        })

        const fullName = email.split('@')[0]

        const userProfile = await Profile.create({
            userId : newUser._id,
            fullName
        })

        newUser.profileId = userProfile._id
        await newUser.save()

        const userId = newUser._id
        const role = newUser.role
        const {accessToken,refreshToken} = generateToken({userId,role})

        await sendEmailVerification(email,code,'Xác nhận Email của bạn')

        return res.status(200).json({
            user: {
                ...newUser._doc,
                password: undefined,
                refreshToken: undefined,
                providers: undefined,
            },
            message: "Mã xác thực đã được gửi đến email của bạn",
            accessToken: accessToken,
            refreshToken: refreshToken
        })
    }catch(e){
        return res.status(500).json({
            message : `Lỗi server : ${e}`
        })
    }
}

export const verificationEmail = async (req,res) => {
    try{
        const {code} = req.body
        const userId = req.userId
        if(!code){
            return res.status(400).json({
                message: "Không nhận được mã code để xác thực"
            })
        }

        const user = await User.findOne({
            'emailCode':code,
            'emailCodeExpiresAt': {$gt : Date.now()}
        }).select('-password -refreshToken')

        if(!user){
            return res.status(400).json({
                message: "Mã xác thực không đúng | Mã xác thực đã hết hạn"
            })
        }

        if(user.emailVerified){
            return res.status(400).json({
                message : "Mã xác thực đã được sử dụng"
            })
        }

        user.emailVerified = true
        user.emailCode = undefined
        user.emailCodeExpiresAt = undefined

        const random = cryptojs.lib.WordArray.random(32)
        const token = random.toString(cryptojs.enc.Hex)




        const qr_code_url = `https://www.google.com/search?sca_esv=e0457649d842e147&sxsrf=AE3TifP3VfxGUCSPd3hx3jYjA7IrfCHv2A:1766412798277&udm=2&fbs=AIIjpHyNLa7NbKa1H9FnKAJNsjCPuuyZ8axF70qppVREZw12J16j6TEYGEwZz6y4Q0FA_xMYeajm3AQJueG4kgRvMz5m4gb8lReUYTx4dpKIdUhuq5lu93rZe3kiiX8CSRF2VIZqXwg25T1M8uXp9m1UlyGj8xNnz6k5zzLW4xI1sKqBocByupNqWacL4IQmZHEP_9IdakkglKTKwtixgC0kUgoJMt7ThNSH3RBrTscshHuWwzhKjhjpl5L7csOJ9Ibx-UPUXaRY&q=ch%C3%B3+hi%E1%BA%BFu+ngu&sa=X&ved=2ahUKEwi_yvi6sNGRAxX6zTQHHWFnMO4QtKgLegQIFxAB&biw=1536&bih=695&dpr=1.25`

        const qr_buffer = await qrcode.toBuffer(qr_code_url)
        const qrObject = await uploadQrToCloudinary(qr_buffer)
        const qrImageUrl = qrObject.secure_url
        const public_id_QrImageUrl = qrObject.publicId
        const newQrCode = {
            token,
            userId,
            type: 'verification',
            image:{
                url : qrImageUrl,
                publicId: public_id_QrImageUrl
            }
        }
        await Promise.all([
            user.save(),
            QR_CODE.create(newQrCode),
            sendVerificationSuccessEmail(user.email,qrImageUrl)
        ])

        console.log(sendVerificationSucessEmailTemplate.replace('./qr.png',qrImageUrl));

        return res.status(200).json({
            message: "Tài khoản của bạn đã được xác thực thành công"
        })


    }catch(e){
        console.log(`Lỗi: ${e}`);
        res.status(500).json({
            message : `Lỗi server: ${e}`
        })
    }
}

export const forgotPassword = async (req,res) => {
    const {email} = req.body;

    if(!email) return res.status(400).json({
        message: "Vui lòng điền email"
    })

    const userExist = await User.exists({email});

    if(!userExist) {
        return res.status(404).json({
            message: "Không tìm thấy người dùng với email này"
        })
    }

    const code = randomCode()

   await Promise.all([
     User.updateOne(
        {
            'email': email
        },
        {
            $set : {
                'resetPasswordCode': code,
                'resetPasswordCodeExpiresAt': Date.now() + 7 * 24 * 60 * 60 * 1000
            }
        }
    ),

     sendEmailVerification(email,code,'Đổi mật khẩu')
   ])

    return res.status(200).json({
        message: `Mã xác thực đã được gửi thành công đến {Email : ${email}}`
    })
}

export const verifyForgotPassword = async (req,res) => {
    const {code,email} = req.query

    const linkRedirectSuccess = (status,email,token) => {
        return `${ENV_VAR.CLIENT_URL}auth/verify/${email}?status=${status}&token=${token}`

    }
    const linkRedirectError = (status,message,email) => {
        return `${ENV_VAR.CLIENT_URL}auth/verify/${email}?status=${status}&message=${encodeURIComponent(message)}&isNavigateFromForgotPassword=true`

    }

    if(!code){
        const path_redirect = linkRedirectError('error','Vui lòng nhập mã xác thực',email)
        return res.redirect(path_redirect)
    }

    const userExist = await User.findOne({
        resetPasswordCode : code,
        resetPasswordCodeExpiresAt : {
            $gt: Date.now()
        }
    })

    if(!userExist){
        const path_redirect = linkRedirectError('error','Mã xác thực không hợp lệ',email)
        return res.redirect(path_redirect)    
    }

    const tokenResetPassword = generateTokenResetPassword()

    userExist.resetPasswordCode = undefined;
    userExist.resetPasswordCodeExpiresAt = undefined;
    userExist.resetPasswordToken = tokenResetPassword
    userExist.resetPasswordTokenExpiresAt = Date.now() + 7 * 24 * 60 * 60 * 1000

    await userExist.save()
    console.log('Xuống đây');

    const url = linkRedirectSuccess('success',email,tokenResetPassword)
    console.log('Url: ',url);
    return res.redirect(url)
}


export const loginEmail = async (req,res) => {
    console.log('Login chạy');
    try{
        const {email,password} = req.body









        if(!email || !password){
            return res.status(400).json({
                message: "Vui lòng điền đầy đủ các trường"
            })
        }

        const user = await User.findOne({email}).select('-__v -providers')

        if(!user){
            return res.status(404).json({
                message: "Không tìm thấy người dùng với email này"
            })
        }


        const isCorrectPassword = await bcrypt.compare(password,user.password)

        if(!isCorrectPassword){
            return res.status(400).json({
                message : "Mật khẩu sai hoặc tài khoản email không đúng"
            })
        }

        const userId = user._id
        const role = user.role
        const {accessToken,refreshToken} = generateToken({userId,role})


        user.refreshToken = refreshToken
        user.lastLogin = Date.now()
        await user.save()



        return res.status(200).json({
            user:{
                ...user._doc,
                password: undefined,
                refreshToken: undefined

            },
            accessToken,
            refreshToken
        })
    }catch(e){
        console.log(`Lỗi: ${e}`);
        res.status(500).json({
            message : `Lỗi server: ${e} `
        })
    }
}


export const googleSignInLogin = async (req, res) => {
    try {
        const { idToken } = req.body;

        if (!idToken) {
            return res.status(400).json({
                message: "Vui lòng cung cấp idToken"
            });
        }


        const client = new OAuth2Client(ENV_VAR.GOOGLE_CLIENT_ID);


        const ticket = await client.verifyIdToken({
            idToken: idToken,
            audience: [
                ENV_VAR.GOOGLE_CLIENT_ID,
                ENV_VAR.GOOGLE_ANDROID_CLIENT_ID
            ]
        });

        const payload = ticket.getPayload();
        const googleEmail = payload.email;
        const googleId = payload.sub;
        const displayName = payload.name;
        const picture = payload.picture;

        if (!googleEmail) {
            return res.status(400).json({
                message: "Không thể lấy email từ Google"
            });
        }


        let user = await User.findOne({ email: googleEmail });

        if (user) {

            user.googleId = googleId;
            user.providers = 'google';
            user.lastLogin = Date.now();
            await user.save();
        } else {


            const randomPassword = crypto.randomBytes(32).toString('hex');
            const salt = await bcrypt.genSalt(10);
            const hashedPassword = await bcrypt.hash(randomPassword, salt);

            user = await User.create({
                googleId: googleId,
                providers: 'google',
                email: googleEmail,
                password: hashedPassword,
                role: "user",
                emailVerified: true,
                lastLogin: Date.now()
            });


            const userProfile = await Profile.create({
                userId: user._id,
                fullName: displayName || googleEmail.split('@')[0],
                avatar: {
                    url: picture,
                    publicId: `google_avatar_${googleId}`
                }
            });

            user.profileId = userProfile._id;
            await user.save();


            await sendWelcomeGoogleEmail(googleEmail, displayName || googleEmail.split('@')[0]);
        }


        const { accessToken, refreshToken } = generateToken({
            userId: user._id,
            role: user.role
        });

        user.refreshToken = refreshToken;
        await user.save();


        return res.status(200).json({
            user: {
                ...user._doc,
                password: undefined,
                refreshToken: undefined
            },
            accessToken,
            refreshToken
        });

    } catch (error) {
        console.error('Error in googleSignInLogin:', error);
        return res.status(500).json({
            message: `Lỗi xác thực Google: ${error.message}`
        });
    }
}

/**
 * Logout - Clear refresh token from database
 * 
 * Flow:
 * 1. Frontend sends request with accessToken (in header)
 * 2. mobileAuth middleware verifies accessToken and extracts userId
 * 3. Backend finds user and clears refreshToken
 * 4. Frontend clears tokens from storage and sets user to null
 * 
 * Returns: { message: "Logout thành công" }
 */
export const logout = async (req, res) => {
    try {
        const userId = req.userId;

        if (!userId) {
            return res.status(401).json({
                message: "Không xác định được người dùng"
            });
        }


        const user = await User.findByIdAndUpdate(
            userId,
            { $set: { refreshToken: null } },
            { new: true }
        );

        if (!user) {
            return res.status(404).json({
                message: "Người dùng không tồn tại"
            });
        }

        console.log(`User ${user.email} đã logout`);

        return res.status(200).json({
            message: "Logout thành công"
        });

    } catch (error) {
        console.error('Error in logout:', error);
        return res.status(500).json({
            message: `Lỗi logout: ${error.message}`
        });
    }
}