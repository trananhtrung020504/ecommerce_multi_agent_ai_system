import Voucher from '../../../../models/voucher/voucher.js'

export const updateVoucher = async (req, res) => {
    try {
        const { id } = req.params
        const { name, voucherCode, discountPercent, expiresAt, startDate, quantity, isActive } = req.body

        const updateData = {
            ...(name && { name }),
            ...(voucherCode && { voucherCode: voucherCode.toUpperCase() }),
            ...(discountPercent !== undefined && { discountPercent }),
            ...(expiresAt && { expiresAt: new Date(expiresAt) }),
            ...(startDate && { startDate: new Date(startDate) }),
            ...(quantity !== undefined && { quantity }),
            ...(isActive !== undefined && { isActive })
        }

        const voucher = await Voucher.findByIdAndUpdate(
            id,
            updateData,
            { new: true, runValidators: true }
        )

        if (!voucher) {
            return res.status(404).json({ success: false, message: "Không tìm thấy voucher" })
        }

        return res.status(200).json({
            success: true,
            data: voucher
        })
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi update voucher: ${error.message}`
        })
    }
}
