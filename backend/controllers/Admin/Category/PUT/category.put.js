import Category from "../../../../models/category/category.js";
import slug from 'slug'
import { deleteImageOrVideo, uploadImageOrVideo } from "../../../../services/upload.service.js";

export const updateCategory = async (req, res) => {
    try {
        const { id } = req.params;
        const updateData = { ...req.body };

        const categoryExist = await Category.findById(id);
        if (!categoryExist) {
            return res.status(404).json({ success: false, message: "Không tìm thấy danh mục" });
        }

        if (updateData.name) {
            updateData.slug = slug(updateData.name);
        }

        const file = req.file;
        if (file) {
            const buffer = file.buffer;
            const type = file.mimetype.split('/')[0];
            const uploadResult = await uploadImageOrVideo(buffer, type, 'Category', 'Admin cập nhật danh mục');


            if (categoryExist.image?.publicId) {
                await deleteImageOrVideo(categoryExist.image.publicId, 'image', 'Category');
            }

            updateData.image = {
                publicId: uploadResult.publicId,
                source: uploadResult.url
            };
        }

        const updatedCategory = await Category.findByIdAndUpdate(id, updateData, { new: true });

        return res.status(200).json({
            success: true,
            message: "Cập nhật danh mục thành công",
            data: updatedCategory
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi cập nhật danh mục: ${error.message}`
        });
    }
};
