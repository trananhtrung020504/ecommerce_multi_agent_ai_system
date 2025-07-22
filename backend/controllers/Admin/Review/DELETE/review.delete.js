import Review from "../../../../models/review/review_model.js";

export const deleteReview = async (req, res) => {
    try {
        const { id } = req.params;
        const review = await Review.findByIdAndDelete(id);
        if (!review) {
            return res.status(404).json({ success: false, message: "Không tìm thấy đánh giá" });
        }
        return res.status(200).json({ success: true, message: "Xóa đánh giá thành công" });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};
