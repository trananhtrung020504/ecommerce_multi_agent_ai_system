import Voucher from "../../../../models/voucher/voucher.js";

export const getAllVouchers = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const skip = (page - 1) * limit;

        const vouchers = await Voucher.find()
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })
            .lean();

        const total = await Voucher.countDocuments();

        return res.status(200).json({
            success: true,
            data: vouchers,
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
            message: `Lỗi fetch vouchers: ${error.message}`
        });
    }
};

export const getVoucherById = async (req, res) => {
    try {
        const { id } = req.params;
        const voucher = await Voucher.findById(id).lean();
        if (!voucher) {
            return res.status(404).json({ success: false, message: "Không tìm thấy voucher" });
        }

        return res.status(200).json({ success: true, data: voucher });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};
