import Voucher from "../../../models/voucher/voucher.js"



export const getVouchers = async (req,res) => {
    const vouchers = await Voucher.find({}).lean()

    return res.status(200).json({
        message: "Đã lấy thành công danh sách mã giảm giá",
        vouchers
    })
}   

export const getVoucherByCode = async (req,res) => {
    const {voucherCode} = req.body

    const delay = (ms) => {
        return new Promise((resolve) => setTimeout(resolve,ms))
    }


    if(!voucherCode){
        return res.status(400).json({
            message: "Vui lòng nhập mã giảm giá"
        })
    }
    const voucher = await Voucher.findOne({"voucherCode":voucherCode.toUpperCase()}).lean()

    if(!voucher){
        return res.status(404).json({
            message: "Không tìm thấy mã giảm giá với mã code này"
        })
    }

    if(voucher.quantity === 0){
        return res.status(400).json({
            message: "Mã giảm giá đã hết lượt sử dụng"
        })
    }

    if(voucher.expiresAt < Date.now()){
        return res.status(400).json({
            message: "Mã giảm giá đã hết hạn sử dụng"
        })
    }


    return res.status(200).json({
        message: "Lấy chi tiết thông tin mã giảm giá thành công",
        voucher
    })
}