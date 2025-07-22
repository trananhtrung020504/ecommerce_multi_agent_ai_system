import Product from "../../../../models/product/product.js";

const transformProduct = (product) => ({
    ...product,
    categoryId: product.categories?.[0]?._id?.toString() || '',
    category: product.categories?.[0] || null,
    description: Array.isArray(product.description) ? product.description.join('\n') : product.description,
    media: product.media?.map(m => ({
        url: m.source,
        type: m.type
    })),
    status: product.stock > 0 ? 'active' : 'inactive'
});

export const getAllProducts = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const skip = (page - 1) * limit;

        const products = await Product.find()
            .populate('categories')
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })
            .lean();

        const transformedProducts = products.map(transformProduct);
        const total = await Product.countDocuments();

        return res.status(200).json({
            success: true,
            data: transformedProducts,
            pagination: {
                page,
                limit,
                total,
                pages: Math.ceil(total / limit)
            }
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi fetch products: ${error.message}`
        });
    }
};

export const getProductById = async (req, res) => {
    try {
        const { id } = req.params;
        const product = await Product.findById(id).populate('categories').lean();
        if (!product) {
            return res.status(404).json({ success: false, message: "Không tìm thấy sản phẩm" });
        }
        return res.status(200).json({ success: true, data: transformProduct(product) });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};

export const searchProducts = async (req, res) => {
    try {
        const { query } = req.query;
        const products = await Product.find({
            $or: [
                { name: { $regex: query, $options: 'i' } },
                { productCode: { $regex: query, $options: 'i' } }
            ]
        }).lean();

        const transformedProducts = products.map(transformProduct);

        return res.status(200).json({
            success: true,
            data: transformedProducts
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi search: ${error.message}`
        });
    }
};
