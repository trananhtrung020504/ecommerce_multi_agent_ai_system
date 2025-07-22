import User from "../../models/user/user.model.js";
import bcrypt from 'bcryptjs';
import { generateToken } from "../../config/jwt/jwt.js";

/**
 * Admin Login - Sets HTTP-only cookies
 */
export const adminLogin = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: "Vui lòng điền đầy đủ các trường"
            });
        }


        const user = await User.findOne({ email: email.toLowerCase() });

        if (!user) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy người dùng với email này"
            });
        }


        if (user.role !== 'admin') {
            return res.status(403).json({
                success: false,
                message: "Bạn không có quyền truy cập trang quản trị"
            });
        }

        const isCorrectPassword = await bcrypt.compare(password, user.password);

        if (!isCorrectPassword) {
            return res.status(400).json({
                success: false,
                message: "Mật khẩu không chính xác"
            });
        }

        const userId = user._id;
        const role = user.role;
        const { accessToken, refreshToken } = generateToken({ userId, role });


        user.refreshToken = refreshToken;
        user.lastLogin = Date.now();
        await user.save();


        res.cookie('accessToken', accessToken, {
            httpOnly: true,
            secure: process.env.NODE_ENV === 'production',
            sameSite: 'strict',
            maxAge: 1 * 24 * 60 * 60 * 1000
        });

        res.cookie('refreshToken', refreshToken, {
            httpOnly: true,
            secure: process.env.NODE_ENV === 'production',
            sameSite: 'strict',
            maxAge: 7 * 24 * 60 * 60 * 1000
        });

        return res.status(200).json({
            success: true,
            message: "Đăng nhập thành công",
            user: {
                id: user._id,
                email: user.email,
                role: user.role,
                fullName: user.fullName || email.split('@')[0]
            }
        });
    } catch (error) {
        console.error(`[Admin Login Error]: ${error}`);
        return res.status(500).json({
            success: false,
            message: `Lỗi server: ${error.message}`
        });
    }
};

/**
 * Admin Logout - Clears cookies
 */
export const adminLogout = async (req, res) => {
    try {
        const userId = req.userId;


        if (userId) {
            await User.findByIdAndUpdate(userId, { refreshToken: null });
        }

        res.clearCookie('accessToken');
        res.clearCookie('refreshToken');

        return res.status(200).json({
            success: true,
            message: "Đăng xuất thành công"
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi đăng xuất: ${error.message}`
        });
    }
};

/**
 * Admin Refresh Token
 */
export const adminRefreshToken = async (req, res) => {
    try {
        const token = req.cookies?.refreshToken;

        if (!token) {
            return res.status(401).json({
                success: false,
                message: "Không tìm thấy refresh token"
            });
        }

        const user = await User.findOne({ refreshToken: token });

        if (!user) {
            return res.status(403).json({
                success: false,
                message: "Refresh token không hợp lệ hoặc đã hết hạn"
            });
        }

        const userId = user._id;
        const role = user.role;
        const { accessToken, refreshToken: newRefreshToken } = generateToken({ userId, role });


        user.refreshToken = newRefreshToken;
        await user.save();


        res.cookie('accessToken', accessToken, {
            httpOnly: true,
            secure: process.env.NODE_ENV === 'production',
            sameSite: 'strict',
            maxAge: 1 * 24 * 60 * 60 * 1000
        });

        res.cookie('refreshToken', newRefreshToken, {
            httpOnly: true,
            secure: process.env.NODE_ENV === 'production',
            sameSite: 'strict',
            maxAge: 7 * 24 * 60 * 60 * 1000
        });

        return res.status(200).json({
            success: true,
            message: "Mã xác thực mới đã được cấp"
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi refresh token: ${error.message}`
        });
    }
};
