import mongoose from "mongoose";

const profileSchema = mongoose.Schema({
    userId : {
        type: mongoose.Types.ObjectId,
        ref: "User",
        required: true,
        index: true
    },
    fullName : {
        type : String,
        required: true
    },
    avatar : {
       url : {
        type : String,
        default : "https://res.cloudinary.com/dtyhhlovk/image/upload/v1767552272/default_avatar_fllgjv.webp"
       },
       publicId: {
        type: String,
        default: "default_avatar_fllgjv"
       }
    },
    gender: {
        type: String,
        enum : ['male','female'],
        default: 'male'
    },
    dateOfBirth: {
        type : Date,
        default: new Date('1970-01-01T00:00:00Z')
    },

    coin : {
        type: Number,
        default: 0
    },
    phoneNumber: {
        type: String,
    }
},{
    timestamps: true
})


const Profile = mongoose.model('Profile',profileSchema)
export default Profile