import Category from "../../../models/category/category.js"
import { deleteImageOrVideo } from "../../../services/upload.service.js"

export const deleteAllCategory = async (req,res) => {
    const categories = await Category.find({})

    if(!categories || categories.length === 0){
        return res.status(200).json({
            message: "Không có danh mục nào để xoá"
        })
    }

    const deletePromises = categories.filter(cate => cate.image?.publicId).map(cate => deleteImageOrVideo(cate.image.publicId,'image','Category'))



    await Promise.all(deletePromises)

    await Category.deleteMany({})


    return res.status(200).json({
        message: "Đã xoá thành công toàn bộ danh mục",
        categories
    })
}

export const deleteCategoryById = async (req,res) => {
    const {categoryId} = req.params

    const deletedCategory = await Category.findByIdAndDelete(categoryId)

    if(!deletedCategory){
        return res.status(404).json({
            message: "Không thể xoá do không tìm thấy danh mục này"
        })
    }

    if(deletedCategory.image.publicId){
        await deleteImageOrVideo(deletedCategory.image.publicId,'image','Category')
    }

    return res.status(200).json({
        message : `Xoá danh mục (${deletedCategory.name}) thành công`
    })
}