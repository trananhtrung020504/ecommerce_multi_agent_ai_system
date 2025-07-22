import Product from "../../../../models/product/product.js";
import { deleteImageOrVideo, uploadImageOrVideo } from "../../../../services/upload.service.js";
import slug from "slug";

const transformProduct = (product) => ({
    ...product.toObject(),
    categoryId: product.categories?.[0]?._id?.toString() || '',
    category: product.categories?.[0] || null,
    description: Array.isArray(product.description) ? product.description.join('\n') : product.description,
    media: product.media?.map(m => ({
        url: m.source,
        type: m.type
    })),
    status: product.stock > 0 ? 'active' : 'inactive'
});

export const updateProduct = async (req, res) => {
    try {
        const { id } = req.params;
        const newData = { ...req.body };

        const productExist = await Product.findById(id).select('_id media');
        if (!productExist) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy sản phẩm để cập nhật"
            });
        }

        if (newData.name) {
            newData.slug = slug(newData.name);
        }

        const mediaFiles = req.files && req.files['media'] ? req.files['media'] : [];
        if (mediaFiles.length > 0) {
            const uploadPromise = mediaFiles.map((file) => {
                const buffer = file.buffer;
                const type = file.mimetype.split('/')[0];
                return uploadImageOrVideo(buffer, type, 'product', 'Admin cập nhật sản phẩm');
            });

            const newMedia = await Promise.all(uploadPromise);


            if (productExist.media && productExist.media.length > 0) {
                const deletePromise = productExist.media.map((file) => {
                    return deleteImageOrVideo(file.publicId, file.type, 'product');
                });
                await Promise.all(deletePromise);
            }

            const formatMedia = newMedia.map((media, i) => ({
                source: media.url,
                publicId: media.publicId,
                type: mediaFiles[i].mimetype.split('/')[0]
            }));

            newData.media = formatMedia;
        }

        const updatedProduct = await Product.findByIdAndUpdate(id, newData, { new: true });


        const populatedProduct = await Product.findById(id).populate('categories');
        const transformedData = transformProduct(populatedProduct);

        return res.status(200).json({
            success: true,
            message: "Cập nhật sản phẩm thành công",
            data: transformedData
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi cập nhật sản phẩm: ${error.message}`
        });
    }
};
