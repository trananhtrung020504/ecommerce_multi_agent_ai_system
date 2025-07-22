import Voucher from '../../../../models/voucher/voucher.js'

export const deleteVoucher = async (req, res) => {
    try {
        const { id } = req.params

        const voucher = await Voucher.findByIdAndDelete(id)

        if (!voucher) {
            return res.status(404).json({ success: false, message: "Không tìm thấy voucher" })
        }

        return res.status(200).json({
            success: true,
            message: "Xóa voucher thành công"
        })
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi xóa voucher: ${error.message}`
        })
    }
}
