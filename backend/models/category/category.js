import mongoose from "mongoose";

/*
    1 sản phẩm chỉ có 1 category duy nhất, nhưng 1 category có thể có nhiều sản phẩm

    Sử dụng Cloudinary URL transformation để resize ảnh động (ví dụ w_70,h_70) trực tiếp trên backend,
    giảm băng thông và tăng tốc độ tải trang trên thiết bị di động.

    const originalUrl = product.thumbnail.url;

    const smallThumbnailUrl = originalUrl.replace(
    '/upload/',
    '/upload/w_70,h_70,c_fill/'
    );
*/

const categorySchema = mongoose.Schema({
    name: {
        type:String,
        required: true,
        unique:true
    },
    description: {
        type: String,
        default: ''
    },
    image: {
        publicId: {
            type: String,
            required: true
        },
        source: {
            type: String,
            required : true
        }
    },
    slug: {
        type :String,
        required: true,
        unique: true
    },
    isActive: {
        type: Boolean,
        default: true
    }
}, {
    timestamps: true
})

const Category = mongoose.model('Category',categorySchema)

export default Category;