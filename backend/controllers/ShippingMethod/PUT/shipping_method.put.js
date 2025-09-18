import ShippingMethod from "../../../models/shipping_method/shipping_method.js"
import slug from 'slug'
export const updateShippingMethod = async (req,res) => {
    let newData = {...req.body}
    const {shippingMethodId} = req.params
    const price = newData.price
    const name = newData.name
    if(price){
        const parseNumber = Number.parseInt(price)
        if(Number.isNaN(parseNumber) || parseNumber < 0 ){
            return res.status(400).json({
                message: "Giá không hợp lệ"
            })
        }
        newData.price = parseNumber
    }

    if(name){
        newData.slug = slug(name)
    }


    const updatedShippingMethod = await ShippingMethod.findByIdAndUpdate(shippingMethodId,newData,{new:true})

    if(!updatedShippingMethod){
        return res.status(404).json({
            message:"Không tìm thấy phương thức giao hàng với mã ID này để cập nhật"
        })
    }

    return res.status(200).json({
        message: "Cập nhật thành công dữ liệu mới cho phương thức giao hàng",
        updatedShippingMethod
    })
}