import Category from "../../../../models/category/category.js";
import slug from 'slug'
import { uploadImageOrVideo } from "../../../../services/upload.service.js";

export const createCategory = async (req, res) => {
    try {
        const { name } = req.body;

        if (!name) {
            return res.status(400).json({ success: false, message: "Vui lòng điền tên danh mục" });
        }

        const slugCategory = slug(name);
        const categoryExist = await Category.exists({ slug: slugCategory });

        if (categoryExist) {
            return res.status(400).json({ success: false, message: "Danh mục đã tồn tại với tên này" });
        }

        const file = req.file;
        if (!file) {
            return res.status(400).json({ success: false, message: "Vui lòng chọn ảnh cho danh mục" });
        }

        const buffer = file.buffer;
        const type = file.mimetype.split('/')[0];
        const uploadResult = await uploadImageOrVideo(buffer, type, 'Category', 'Admin upload category');

        const newCategory = await Category.create({
            name,
            slug: slugCategory,
            image: {
                publicId: uploadResult.publicId,
                source: uploadResult.url
            }
        });

        return res.status(201).json({
            success: true,
            message: "Danh mục đã được tạo thành công",
            data: newCategory
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi tạo danh mục: ${error.message}`
        });
    }
};
