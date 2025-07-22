import Product from "../../../../models/product/product.js";
import slug from "slug";
import { getNextProductNumber } from "../../../../util/get_next_product_number.js";
import { uploadImageOrVideo } from "../../../../services/upload.service.js";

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

export const createProduct = async (req, res) => {
    try {
        const {
            name, price, description, stock, categories, categoryId, gender, size, isHot, status
        } = req.body;

        if (!name || !price) {
            return res.status(400).json({ success: false, message: "Tên và giá là bắt buộc" });
        }

        const slugProduct = slug(name);
        const productExist = await Product.exists({ slug: slugProduct });

        if (productExist) {
            return res.status(400).json({
                success: false,
                message: "Sản phẩm đã tồn tại với tên này"
            });
        }


        let uploadResult = [];
        const mediaFiles = req.files && req.files['media'] ? req.files['media'] : [];

        if (mediaFiles.length > 0) {
            const uploadPromise = mediaFiles.map(async (file) => {
                const buffer = file.buffer;
                const type = file.mimetype.split('/')[0];
                return uploadImageOrVideo(buffer, type, 'product', 'Admin upload product');
            });

            const results = await Promise.all(uploadPromise);
            uploadResult = results.map((image, i) => ({
                source: image.url,
                publicId: image.publicId,
                type: mediaFiles[i].mimetype.split('/')[0]
            }));
        }

        const numberProductCode = await getNextProductNumber();
        const productCode = `PROD${numberProductCode}`;


        const productCategories = categories && Array.isArray(categories) && categories.length > 0 
            ? categories 
            : categoryId ? [categoryId] : [];

        const newProduct = await Product.create({
            userId: req.adminId || req.userId,
            name,
            price,
            size,
            description,
            media: uploadResult,
            productCode,
            slug: slugProduct,
            gender,
            categories: productCategories,
            stock: stock || 0,
            isHot: isHot === 'true' || isHot === true,
            status: status || 'active'
        });


        const populatedProduct = await Product.findById(newProduct._id).populate('categories');
        const transformedData = transformProduct(populatedProduct);

        return res.status(201).json({
            success: true,
            message: "Sản phẩm đã được tạo thành công",
            data: transformedData
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi tạo sản phẩm: ${error.message}`
        });
    }
};
