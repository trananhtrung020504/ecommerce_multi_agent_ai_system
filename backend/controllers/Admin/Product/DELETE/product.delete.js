import Product from "../../../../models/product/product.js";
import { deleteImageOrVideo } from "../../../../services/upload.service.js";

export const deleteProduct = async (req, res) => {
    try {
        const { id } = req.params;
        const product = await Product.findById(id);

        if (!product) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy sản phẩm"
            });
        }


        if (product.media && product.media.length > 0) {
            const deletePromise = product.media.map((file) => {
                return deleteImageOrVideo(file.publicId, file.type, 'product');
            });
            await Promise.all(deletePromise);
        }

        await Product.findByIdAndDelete(id);

        return res.status(200).json({
            success: true,
            message: "Xoá sản phẩm thành công"
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi xóa sản phẩm: ${error.message}`
        });
    }
};
