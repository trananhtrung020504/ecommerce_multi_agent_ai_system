import User from "../../../../models/user/user.model.js";
import Profile from "../../../../models/user/profile.model.js";

export const getAllUsers = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const skip = (page - 1) * limit;

        const users = await User.find()
            .select('-password -refreshToken')
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })
            .lean();


        const userIds = users.map(u => u._id.toString());
        const profiles = await Profile.find({ userId: { $in: userIds } }).lean();


        const mergedUsers = users.map(user => {
            const profile = profiles.find(p => p.userId === user._id.toString());
            return {
                ...user,
                name: profile?.fullName || 'N/A',
                phone: profile?.phoneNumber || '',
                avatar: profile?.avatar?.url || '',
                status: user.isBlock ? 'banned' : 'active'
            };
        });

        const total = await User.countDocuments();

        return res.status(200).json({
            success: true,
            data: mergedUsers,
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
            message: `Lỗi fetch users: ${error.message}`
        });
    }
};

export const searchUsers = async (req, res) => {
    try {
        const { query } = req.query;
        if (!query) {
            return res.status(400).json({ success: false, message: "Thiếu query tìm kiếm" });
        }


        const profiles = await Profile.find({
            fullName: { $regex: query, $options: 'i' }
        }).select('userId').lean();

        const profileUserIds = profiles.map(p => p.userId);

        const users = await User.find({
            $or: [
                { email: { $regex: query, $options: 'i' } },
                { _id: { $in: profileUserIds } }
            ]
        }).select('-password -refreshToken').lean();

        const userIds = users.map(u => u._id.toString());
        const allProfiles = await Profile.find({ userId: { $in: userIds } }).lean();

        const mergedUsers = users.map(user => {
            const profile = allProfiles.find(p => p.userId === user._id.toString());
            return {
                ...user,
                name: profile?.fullName || 'N/A',
                phone: profile?.phoneNumber || '',
                avatar: profile?.avatar?.url || '',
                status: user.isBlock ? 'banned' : 'active'
            };
        });

        return res.status(200).json({
            success: true,
            data: mergedUsers
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi search users: ${error.message}`
        });
    }
};
