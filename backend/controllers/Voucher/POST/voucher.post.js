import Voucher from "../../../models/voucher/voucher.js"
import { uploadImageOrVideo } from "../../../services/upload.service.js"
import slug from 'slug'



export const createVoucher = async (req,res) => {
    const {discountPercent,quantity,name,voucherCode} = req.body

    if(!discountPercent || !quantity || !name || !voucherCode) {
        return res.status(400).json({
            message: "Dữ liệu không hợp lệ"
        })
    }

    const parseDiscountPercent = Number.parseInt(discountPercent)
    const parseQuantity = Number.parseInt(quantity)

    if(Number.isNaN(parseDiscountPercent) || Number.isNaN(parseQuantity)){
        return res.status(400).json({
            "message": "Dữ liệu phải là số"
        })
    }

    if(parseDiscountPercent < 0 || parseQuantity < 0) {
        return res.status(400).json({
            message: "Giá giảm >= 0 && số lượng > 0"
        })
    }

    const voucherSlug = slug(name)

    const voucherExist = await Voucher.exists({
        slug: voucherSlug
    })

    if(voucherExist){
        return res.status(400).json({
            message: "Đã tồn tại mã giảm giá với tên này"
        })
    }

    const voucher = await Voucher.create({
        discountPercent: parseDiscountPercent,
        quantity:  parseQuantity,
        name,
        slug: voucherSlug,
        voucherCode,
        expiresAt : Date.now() + 7 * 24 * 60 * 60 * 1000
    })

    return res.status(200).json({
        message : "Tạo mã giảm giá thành công",
        voucher
    })
}







































































