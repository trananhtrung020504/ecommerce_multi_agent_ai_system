import mongoose from 'mongoose'


const bannerSchema = mongoose.Schema({
    type: {
        type: String,
        required: true,
        enum: ['image','video']
    },
    media: {
        publicId:{
            type: String,
            required: true
        },
        url : {
            type: String,
            required: true
        }
    }
})

const Banner = mongoose.model('Banner',bannerSchema)
export default Banner