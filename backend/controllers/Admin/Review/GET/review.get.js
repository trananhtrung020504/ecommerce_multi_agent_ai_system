import Review from "../../../../models/review/review_model.js";
import Profile from "../../../../models/user/profile.model.js";

export const getAllReviews = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const skip = (page - 1) * limit;

        const reviews = await Review.find()
            .populate('productId', 'name media')
            .populate('userId', 'email')
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })
            .lean();

        const userIds = reviews.map(r => r.userId?._id?.toString()).filter(Boolean);
        const profiles = await Profile.find({ userId: { $in: userIds } }).lean();

        const transformedReviews = reviews.map(review => {
            const profile = profiles.find(p => p.userId === review.userId?._id?.toString());
            return {
                ...review,
                user: {
                    ...review.userId,
                    name: profile?.fullName || 'N/A',
                    avatar: profile?.avatar?.url || ''
                },
                product: review.productId,
                status: 'approved'
            };
        });

        const total = await Review.countDocuments();

        return res.status(200).json({
            success: true,
            data: transformedReviews,
            pagination: {
                page,
                limit,
                total,
                pages: Math.ceil(total / limit)
            }
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi fetch reviews: ${error.message}`
        });
    }
};

export const getReviewById = async (req, res) => {
    try {
        const { id } = req.params;
        const review = await Review.findById(id)
            .populate('productId', 'name media')
            .populate('userId', 'email')
            .lean();

        if (!review) {
            return res.status(404).json({ success: false, message: "Không tìm thấy đánh giá" });
        }

        const profile = await Profile.findOne({ userId: review.userId?._id?.toString() }).lean();

        const transformedReview = {
            ...review,
            user: {
                ...review.userId,
                name: profile?.fullName || 'N/A',
                avatar: profile?.avatar?.url || ''
            },
            product: review.productId,
            status: 'approved'
        };

        return res.status(200).json({ success: true, data: transformedReview });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};
