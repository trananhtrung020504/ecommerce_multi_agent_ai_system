import Review from "../../../../models/review/review_model.js";

export const approveReview = async (req, res) => {
    try {
        const { id } = req.params;

        return res.status(200).json({ success: true, message: "Duyệt đánh giá thành công" });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};

export const rejectReview = async (req, res) => {
    try {
        const { id } = req.params;
        return res.status(200).json({ success: true, message: "Từ chối đánh giá thành công" });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};
