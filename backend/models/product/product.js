import mongoose from 'mongoose'

const productSchema = mongoose.Schema({
    userId : {
        type: mongoose.Types.ObjectId,
        ref : "User",
        required: true,
        index: true
    },
    slug: {
        type: String,
        required : true,
        unique: true
    },
    productCode: {
        type: String,
        required: true
    },
    isHot:{
        type: Boolean,
        default: false
    },
    name: {
        type: String,
        required: true
    },
    price: {
        type: Number,
        required: true,
    },
    media : [
        {
            source : {type:String},
            publicId: {type:String},
            type: {type:String}
        }
    ],
    description : [
        {
            type: String
        }
    ],

    gender: {
        type: String,
        enum: ['male','female'],
        required: true
    },

    size : {
        type : String,
        required : true
    },
    viewCount : {
        type: Number,
        default: 0
    },



    totalReview:{
        type: Number,
        default: 0
    },


    totalRating: {
        type: Number,
        default: 0
    },

    averageScore: {
        type: Number,
        default: 0
    },
    categories : [
        {
            type: mongoose.Types.ObjectId,
            required: true,
            ref : "Category"
        }
    ],
    stock : {
        type: Number,
        required: true
    }
},{
    timestamps: true
})

const Product = mongoose.model('Product',productSchema)

export default Product;