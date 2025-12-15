import { ReviewService } from "../../../services/review.service.js"

export const productReview = async (req, res) => {
    try {
        const userId = req.userId

        const result = await ReviewService.submitReview(userId, req.body)

        return res.status(200).json({ 
            success: true,
            message: result.message 
        })

    } catch (error) {

        return res.status(400).json({
            success: false,
            message: error.message || "Lỗi đánh giá sản phẩm"
        })
    }
}