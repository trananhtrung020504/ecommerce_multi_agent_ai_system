import Voucher from "../../../../models/voucher/voucher.js";
import slug from 'slug';

export const createVoucher = async (req, res) => {
    try {
        const {
            name, voucherCode, discountPercent, quantity, expiresAt, isActive, 
            startDate
        } = req.body;

        if (!name || !voucherCode || !discountPercent || !quantity || !expiresAt) {
            return res.status(400).json({ success: false, message: "Thiếu thông tin bắt buộc (tên, mã, % giảm, số lượng, ngày hết hạn)" });
        }

        const voucherExist = await Voucher.exists({ voucherCode: voucherCode.toUpperCase() });
        if (voucherExist) {
            return res.status(400).json({ success: false, message: "Mã voucher đã tồn tại" });
        }

        const newVoucher = await Voucher.create({
            name,
            slug: slug(name),
            voucherCode: voucherCode.toUpperCase(),
            discountPercent,
            quantity,
            startDate: startDate ? new Date(startDate) : new Date(),
            expiresAt: new Date(expiresAt),
            isActive: isActive !== undefined ? isActive : true
        });

        return res.status(201).json({
            success: true,
            message: "Tạo voucher thành công",
            data: newVoucher
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi tạo voucher: ${error.message}`
        });
    }
};
