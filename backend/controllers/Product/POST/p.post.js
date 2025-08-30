import { uploadImageOrVideo } from "../../../services/upload.service.js";
import slug from "slug";
import { getNextProductNumber } from "../../../util/get_next_product_number.js";
import Product from "../../../models/product/product.js";
import ProductReviewPermission from "../../../models/product/product_review_permission.js";
import Order from "../../../models/order/order.js";
import mongoose from "mongoose";


export const createProduct = async (req,res) => {
    const {
        name,price,size,gender,categories,description,stock,isHot
    } = req.body 

    if(!name || !price || !size || !gender || categories.length <= 0 || !stock || isHot === undefined) return res.status(400).json({
        message : "Vui lòng điền đầy đủ thông tin"
    })

    const slugProduct = slug(name)

    const productExist = await Product.exists({slug:slugProduct})

    if(productExist) return res.status(400).json({
        message: `Sản phẩm đã tồn tại với tên này`
    })

    console.log('description: ',description);
    console.log('categories: ',categories);

    const mediaFiles = req.files['media'] ?? []
    let uploadResult
    if(mediaFiles.length > 0){
        const uploadPromise = mediaFiles.map(async (file) => {
            const buffer = file.buffer
            const type = file.mimetype.split('/')[0]
            return uploadImageOrVideo(buffer,type,'product','Đăng sản phẩm mới')
        })

        const result = await Promise.all(uploadPromise)

        uploadResult = result.map((image,i) => {
            return {
                source : image.url,
                publicId: image.publicId,
                type: mediaFiles[i].mimetype.split('/')[0]
            }
        })
    }

    const numberProductCode = await getNextProductNumber()

    const productCode = `PRODUCTSKU${numberProductCode}`

    const newProduct = await Product.create({
        userId: req.userId,
        name,
        price,
        size,
        description,
        media: uploadResult,
        productCode,
        slug:slugProduct,
        gender,
        categories,
        stock,
        isHot
    })

    return res.status(200).json({
        message: "Sản phẩm đã được tạo thành công",
        newProduct
    })
}

export const reviewProduct = async (req,res) => {
    const {review} = req.body
    const {productId} = req.params
    const userId = req.userId
    if(!review){
        return res.status(400).json({
            message:"Nhập tiêu đề đánh giá sản phẩm"
        })
    }

    const productExist = await Product.exists({_id:productId})

    if(!productExist){
        return res.status(404).json({
            message: "Không tồn tại sản phẩm với mã này"
        })
    }

    const permission = await ProductReviewPermission.findOne({productId,userId})


    if(!permission){
        return res.status(400).json({
            message: "Vui lòng mua sản phẩm để đánh giá sản phẩm"
        })
    }


    if(permission.remainingReviews <= 0){
        return res.status(400).json({
            message: "Không đủ số lượt bình luận sản phẩm"
        })
    }

    const productReview = ProductReview.create({userId,productId,review}).populate(
        [
            {path : "userId",select:"fullName avatar"},
        ]
    )

    const updateProductReviewPermission = ProductReviewPermission.findByIdAndUpdate(productId,{$inc: {remainingReviews: -1}})

    await Promise.all([
        productReview,
        updateProductReviewPermission
    ])

    return res.status(200).json({
        message: "Đánh giá sản phẩm thành công",
        productReview
    })


}








































































































































































































