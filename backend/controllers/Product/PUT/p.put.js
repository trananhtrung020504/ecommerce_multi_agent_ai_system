import Product from "../../../models/product/product.js";
import { deleteImageOrVideo, uploadImageOrVideo } from "../../../services/upload.service.js";

export const updateProduct = async (req,res) => {
    const newData = {...req.body}
    const productId = req.params.productId

    const productExist = await Product.findById(productId).select('_id media')
    if(!productExist){
        return res.status(404).json({
            message: "Không tìm thấy sản phẩm để cập nhật dữ liệu"
        })
    }

    const mediaFiles =  req.files['media'] ?? []

    if(mediaFiles.length > 0){

        const uploadPromise =  mediaFiles.map((file) => {
            const buffer = file.buffer
            const type = file.mimetype.split('/')[0]
            return uploadImageOrVideo(buffer,type,'product','Cập nhật sản phẩm')
        })




        const newMedia = await Promise.all(uploadPromise)

        const deletePromise =  productExist.media.map((file) => {
            return deleteImageOrVideo(file.publicId,file.type,'product')
        })

        await Promise.all(deletePromise)

        const formatMedia = newMedia.map((media,i) => {
            return {
                "source": media.url,
                "publicId" : media.publicId,
                "type" : mediaFiles[i].mimetype.split('/')[0]
            }
        })

        newData.media = formatMedia
    }

    const newProductUpdate = await Product.findByIdAndUpdate(productId,newData,{new:true})

    return res.status(200).json({
        message: "Cập nhật sản phẩm thành công",
        product: newProductUpdate
    })
}