import Category from "../../../../models/category/category.js";
import { deleteImageOrVideo } from "../../../../services/upload.service.js";

export const deleteCategory = async (req, res) => {
    try {
        const { id } = req.params;
        const category = await Category.findById(id);

        if (!category) {
            return res.status(404).json({ success: false, message: "Không tìm thấy danh mục" });
        }

        if (category.image?.publicId) {
            await deleteImageOrVideo(category.image.publicId, 'image', 'Category');
        }

        await Category.findByIdAndDelete(id);

        return res.status(200).json({
            success: true,
            message: "Xoá danh mục thành công"
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi xóa danh mục: ${error.message}`
        });
    }
};

export const deleteAllCategories = async (req, res) => {
    try {
        const categories = await Category.find({});

        if (!categories || categories.length === 0) {
            return res.status(200).json({ success: true, message: "Không có danh mục nào để xoá" });
        }

        const deletePromises = categories
            .filter(cate => cate.image?.publicId)
            .map(cate => deleteImageOrVideo(cate.image.publicId, 'image', 'Category'));

        await Promise.all(deletePromises);
        await Category.deleteMany({});

        return res.status(200).json({
            success: true,
            message: "Đã xoá thành công toàn bộ danh mục"
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi xóa tất cả danh mục: ${error.message}`
        });
    }
};
