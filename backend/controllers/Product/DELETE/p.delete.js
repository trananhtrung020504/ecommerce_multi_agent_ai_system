import Product from "../../../models/product/product.js"
import { deleteImageOrVideo } from "../../../services/upload.service.js"


export const deleteProductById = async (req,res) => {
    const {productId} = req.params


    const productExist = await Product.findByIdAndDelete(productId).select('media')


    if(!productExist){
        return res.status(404).json({
            message:"Không tìm thấy sản phẩm để xoá"
        })
    }

    const mediaFiles = productExist.media



    console.log(mediaFiles);

    if(mediaFiles.length > 0){
        const deletePromise = mediaFiles.map((file) => {
            return deleteImageOrVideo(file.publicId,file.type,'product')
        })

        await Promise.all(deletePromise)
    }

    return res.status(200).json({
        message: "Đã xoá sản phẩm thành công"
    })
}

export const deleteAllProduct = async (req,res) => {
    const products = await Product.find().select('_id media')

    const deletePromises = products.flatMap((p) => {
        const deletePromise = p.media.map((media) => {
            return deleteImageOrVideo(media.publicId,media.type,'product')
        })
        return deletePromise
    })

    await Promise.all(deletePromises)

    await Product.deleteMany({})

    return res.status(200).json({
        message: "Đã xoá toàn bộ sản phẩm"
    })
}