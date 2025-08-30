import Category from "../../../models/category/category.js";
import slug from 'slug'
import { uploadImageOrVideo } from "../../../services/upload.service.js";

export const getAllCategory = async (req,res) => {
    const categories = await Category.find().select('-__v')

    return res.status(200).json({
        data: categories
    })
}