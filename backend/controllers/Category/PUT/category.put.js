import Category from "../../../models/category/category.js"
import slug from 'slug'
import { uploadImageOrVideo } from "../../../services/upload.service.js"

export const updateCategory = async (req, res) => {
  try {
    const { categoryId } = req.params
    const { name, description, isActive } = req.body



    const category = await Category.findById(categoryId)
    if (!category) {

      return res.status(404).json({
        message: "Danh mục không tồn tại"
      })
    }




    if (name && name !== category.name) {
      const newSlug = slug(name)

      const existingCategory = await Category.findOne({ slug: newSlug, _id: { $ne: categoryId } })
      if (existingCategory) {

        return res.status(400).json({
          message: "Danh mục với tên này đã tồn tại"
        })
      }

      category.name = name
      category.slug = newSlug
    } else {

    }


    if (description !== undefined) {
      category.description = description
    }


    if (isActive !== undefined) {
      category.isActive = isActive
    }


    if (req.file) {

      const buffer = req.file.buffer
      const type = req.file.mimetype.split('/')[0]
      const uploadResult = await uploadImageOrVideo(buffer, type, 'Category', 'Update Category')
      if (uploadResult) {
        category.image = {
          publicId: uploadResult.publicId,
          source: uploadResult.url
        }
      }
    }

    const updatedCategory = await category.save()


    return res.status(200).json({
      message: "Cập nhật danh mục thành công",
      data: updatedCategory
    })
  } catch (error) {
    console.error(' Update category error:', error)
    return res.status(500).json({
      message: "Lỗi cập nhật danh mục",
      error: error.message
    })
  }
}
