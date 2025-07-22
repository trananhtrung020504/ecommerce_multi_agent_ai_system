import mongoose from "mongoose";

const reviewSchema = mongoose.Schema({
    productId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: "Product",
        required: true,
    },
    orderId: {
        type: mongoose.Schema.Types.ObjectId, 
        ref: "Order",
        required: true
    },
    userId: {
        type: mongoose.Schema.Types.ObjectId, 
        ref: "User",
        required: true
    },
    title: {
        type: String,
        required: true
    },
    comment: {
        type: String,
        required: true
    },
    rating: {
        type: Number,
        required: true,
        min: 1,
        max: 5
    }
}, {
    timestamps: true
});


reviewSchema.index({ productId: 1, userId: 1, orderId: 1 }, { unique: true });

const Review = mongoose.model("Review", reviewSchema);

export default Review;