import slug from 'slug'
import ShippingMethod from '../../../models/shipping_method/shipping_method.js'
import { uploadImageOrVideo } from '../../../services/upload.service.js'
export const createShippingMethod = async (req,res) => {
    const {title,price ,isActive,subTitle} = req.body

    if(!title || !subTitle || !price){
        return res.status(400).json({
            message: "Vui lòng điền đầy đủ dữ liệu"
        })
    }

    const parseNumber = Number.parseInt(price)

    if(Number.isNaN(parseNumber) || parseNumber < 0){
        return res.status({
            message: "Giá Ship không hợp lệ"
        })
    }


    const slugShippingName = slug(title)

    const shippingExist = await ShippingMethod.findOne({slug:slugShippingName})

    if(shippingExist){
        return res.status(404).json({
            message: "Đã tồn tại phương thức giao hàng này"
        })
    }

    const newShippingMethod = await ShippingMethod.create({
        title,
        subTitle,
        slug: slugShippingName,
        price: parseNumber,
        isActive: isActive ?? true
    })

    return res.status(200).json({
        message: "Tạo mới phương thức giao hàng thành công",
        newShippingMethod
    })


}