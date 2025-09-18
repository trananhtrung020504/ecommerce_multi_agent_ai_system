import ShippingMethod from "../../../models/shipping_method/shipping_method.js"

export const deleteShippingMethod = async (req,res) => {
    const {shippingMethodId} = req.params

    const shippingMethodExist = await ShippingMethod.exists({_id:shippingMethodId})

    if(!shippingMethodExist){
        return res.status(404).json({
            message: "Không tìm thấy phương thức giao hàng với mã ID này"
        })
    }

    const deleteShippingMethod = await ShippingMethod.findByIdAndDelete(shippingMethodId)

    return res.status(200).json({
        message: `Xoá phương thức giao hàng (${deleteShippingMethod.name}) thành công`,
        shippingMethod:deleteShippingMethod
    })
}