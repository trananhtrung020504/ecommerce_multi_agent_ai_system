import ShippingMethod from "../../../models/shipping_method/shipping_method.js"


export const getAllShippingMethod = async (req,res) => {
    const shippingMethods = await ShippingMethod.find().lean()

    return res.status(200).json({
        message: "Lấy thành công phương thức giao hàng",
        shippingMethods
    })
}