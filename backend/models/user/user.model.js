import mongoose from "mongoose";
import bcrypt, { genSalt } from 'bcryptjs'

const userSchema = mongoose.Schema({
    profileId:{
        type: mongoose.Types.ObjectId,
        ref: "Profile",
    },
    googleId : {
        type : String,
        default : null,},
    providers : {
        type : String,
        enum : ['email','google'],
        default: 'email',
    },
    email : {
        type: String,
        required: true,
        unique: true
    },
    password : {
        type: String,
        required: true
    },  
    role : {
        type : String,
        enum : ['user','admin'],
        default: 'user'
    },
    emailVerified : {
        type: Boolean,
        default: false,
    },
    emailCode: String,
    emailCodeExpiresAt: Date,


    resetPasswordCode: String,
    resetPasswordCodeExpiresAt: Date,



    resetPasswordToken: String,
    resetPasswordTokenExpiresAt:Date,
    refreshToken: {
        type: String
    },
    isBlock: {
        type: Boolean,
        default: false,
    },

    messageBlock : {
        type: String,
        default : ''
    },
    lastLogin : {
        type: Date
    }


},{
    timestamps: true
})


const User = mongoose.model('User',userSchema)
export default User;