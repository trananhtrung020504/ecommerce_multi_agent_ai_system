import mongoose from "mongoose";
import Review from "../../../models/review/review_model.js";

/**
 * Get all reviews for a specific product with pagination
 * Query params: productId, page, limit
 */
export const getProductReviews = async (req, res) => {
    try {
        const { productId, page = 1, limit = 10 } = req.query;

        if (!productId) {
            return res.status(400).json({
                success: false,
                message: 'productId is required'
            });
        }

        const productIdMongo = new mongoose.Types.ObjectId(productId);
        const pageNum = Math.max(1, parseInt(page) || 1);
        const limitNum = Math.min(50, Math.max(1, parseInt(limit) || 10));
        const skip = (pageNum - 1) * limitNum;


        const total = await Review.countDocuments({ productId: productIdMongo });


        const reviews = await Review.aggregate([
            { $match: { productId: productIdMongo } },


            {
                $lookup: {
                    from: "users",
                    localField: "userId",
                    foreignField: "_id",
                    as: "user"
                }
            },
            { $unwind: { path: "$user", preserveNullAndEmptyArrays: true } },


            {
                $project: {
                    _id: 1,
                    productId: 1,
                    userId: 1,
                    rating: 1,
                    title: 1,
                    comment: 1,
                    createdAt: 1,
                    userEmail: {
                        $ifNull: ["$user.email", "Unknown User"]
                    },
                    userName: {
                        $ifNull: ["$user.email", "Anonymous"]
                    },
                    userImage: {
                        url: {
                            $ifNull: ["$user.avatar.url", "https://res.cloudinary.com/dtyhhlovk/image/upload/v1767552272/default_avatar_fllgjv.webp"]
                        }
                    }
                }
            },


            { $sort: { createdAt: -1 } },


            { $skip: skip },
            { $limit: limitNum }
        ]);

        return res.status(200).json({
            success: true,
            total,
            page: pageNum,
            limit: limitNum,
            reviews
        });
    } catch (error) {
        console.log('Error getting product reviews:', error.message);
        return res.status(500).json({
            success: false,
            message: error.message
        });
    }
};
