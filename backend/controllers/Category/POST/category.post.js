import Category from "../../../models/category/category.js";
import slug from 'slug'
import { uploadImageOrVideo } from "../../../services/upload.service.js";

export const createCategory = async (req,res) =>{
   const {name} = req.body

   if(!name){
    return res.status(400).json({
        message: "Vui lòng điền tên danh mục"
    })
   }

   const slugCategory = slug(name)

   const categoryExist = await Category.exists({slug:slugCategory})

   if(categoryExist){
    return res.status(400).json({
        message: "Danh mục đã tồn tại với tên này"
    })
   }

   const file = req.file
   let obj = {}
   obj.name = name
   obj.slug = slugCategory
   if(file){
    const buffer = file.buffer
    const type = file.mimetype.split('/')[0]
    const uploadPromise = await uploadImageOrVideo(buffer,type,'Category','Create Category')
    obj.image = {
        publicId : uploadPromise.publicId,
        source: uploadPromise.url
    }
   }

    const newCategory = await Category.create(obj)

    return res.status(200).json({
        message: "Danh mục đã được tạo",
        data: newCategory
    })
}