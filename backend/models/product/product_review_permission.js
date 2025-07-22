import mongoose from "mongoose";

const productReviewPermissionSchema = mongoose.Schema({
    productId: {
        type: mongoose.Types.ObjectId,
        required: true,
        ref: "Product"
    },
    userId: {
        type: mongoose.Types.ObjectId,
        required: true,
        ref: "User"
    },
    remainingReviews:{
        type: Number,
        default: 0
    }
})

productReviewPermissionSchema.index({userId:1,productId:1},{unique: true})

const ProductReviewPermission = mongoose.model('ProductReviewPermission',productReviewPermissionSchema)

export default ProductReviewPermission