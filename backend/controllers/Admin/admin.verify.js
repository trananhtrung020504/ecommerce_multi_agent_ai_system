import User from "../../models/user/user.model.js";
import { verifyToken } from "../../config/jwt/jwt.js";

/**
    - Đây là endpoint dùng để  kiểm tra xem tài khoản này có phải là admin hay không thông qua việc truy vấn user và kiểm tra role
    - Còn middlewware là để kiểm tra xem token có hợp lệ hay ko, nếu hợp lệ gắn id user vào req, để sử dụng ở logout ...

 */
export const verifyAuth = async (req, res) => {
    try {

        const accessToken = req.cookies.accessToken;

        if (!accessToken) {
            return res.status(401).json({
                success: false,
                message: "Không tìm thấy token"
            });
        }


        let decoded;
        try {
            decoded = verifyToken(accessToken);
        } catch (err) {
            return res.status(401).json({
                success: false,
                message: "Token không hợp lệ hoặc hết hạn"
            });
        }


        const user = await User.findById(decoded.userId).select('-password -refreshToken');

        if (!user) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy người dùng"
            });
        }


        if (user.role !== 'admin') {
            return res.status(403).json({
                success: false,
                message: "Bạn không có quyền truy cập trang quản trị"
            });
        }

        return res.status(200).json({
            success: true,
            message: "Xác thực thành công",
            user: {
                id: user._id,
                email: user.email,
                role: user.role,
                fullName: user.fullName || user.email.split('@')[0]
            }
        });
    } catch (error) {
        console.error(`[Verify Auth Error]: ${error}`);
        return res.status(500).json({
            success: false,
            message: "Lỗi xác thực"
        });
    }
};
