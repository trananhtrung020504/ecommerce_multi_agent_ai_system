import Voucher from "../../../models/voucher/voucher.js"

export const updateVoucherById = async (req,res) => {
    const {voucherId} = req.params
    const newData = {...req.body}
    const discountPercent = newData.discountPercent
    const quantity = newData.quantity
    const activeCondition = newData.activeCondition
    const parseDiscountPercent = Number.parseInt(discountPercent)
    const parseQuantity = Number.parseInt(quantity)
    const parseActiveCondition = Number.parseInt(activeCondition)

    if(discountPercent){
        if(Number.isNaN(parseDiscountPercent) || parseDiscountPercent <= 0 || parseDiscountPercent > 100){
            return res.status(400).json({
                message: "Giá giảm phải là số && Giá giảm > 0% && Giá giảm < 100%"
            })
        }
        newData.discountPercent = discountPercent
    }

    if(quantity){
        if(Number.isNaN(parseQuantity) || parseQuantity <= 0 ){
            return res.status(400).json({
                message: "Số lượng phải là số && Số lượng > 0"
            })
        }
        newData.quantity = parseQuantity
    }

    if(activeCondition){
        if(Number.isNaN(parseActiveCondition) ){
            return res.status(400).json({
                message: "Điều kiện kích hoạt voucher phải là số "
            })
        }
        newData.activeCondition = parseActiveCondition
    }

    const updatedVoucher = await Voucher.findByIdAndUpdate(voucherId,newData,{new:true})

    if(!updatedVoucher){
        return res.status(404).json({
            message: "Không tìm thấy mã giảm giá với ID này để cập nhật"
        })
    }
    return res.status(200).json({
        message: "Cập nhật dữ liệu mới cho mã giảm giá thành công",
        voucher: updatedVoucher
    })
}