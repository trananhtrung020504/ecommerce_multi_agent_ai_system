import Voucher from "../../../models/voucher/voucher.js"
import { deleteImageOrVideo } from "../../../services/upload.service.js"


export const deleteVoucherById = async (req,res) => {
    const {voucherId} = req.params

    const voucherExist = await Voucher.findByIdAndDelete(voucherId)

    if(!voucherExist){
        return res.status(404).json({
            message: "Không thể xoá do không tìm thấy mã giảm giá này"
        })
    }

    return res.status(200).json({
        message: "Xoá mã giảm giá thành công",
        voucher:voucherExist
    })
}
























