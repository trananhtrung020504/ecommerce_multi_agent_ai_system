import User from "../../../../models/user/user.model.js";

export const banUser = async (req, res) => {
    try {
        const { id } = req.params;
        const user = await User.findByIdAndUpdate(id, { isBlock: true }, { new: true });

        if (!user) {
            return res.status(404).json({ success: false, message: "Không tìm thấy người dùng" });
        }

        return res.status(200).json({
            success: true,
            message: "Đã khóa người dùng",
            data: user
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi ban user: ${error.message}`
        });
    }
};

export const unbanUser = async (req, res) => {
    try {
        const { id } = req.params;
        const user = await User.findByIdAndUpdate(id, { isBlock: false }, { new: true });

        if (!user) {
            return res.status(404).json({ success: false, message: "Không tìm thấy người dùng" });
        }

        return res.status(200).json({
            success: true,
            message: "Đã mở khóa người dùng",
            data: user
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi unban user: ${error.message}`
        });
    }
};
