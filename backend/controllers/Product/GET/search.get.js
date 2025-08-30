import Product from "../../../models/product/product.js";

/**
 * Remove Vietnamese diacritics to support searching for both "meo" and "mèo"
 */
function removeDiacritics(str) {
    return str.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
}

/**
 * Search products by name/query
 * Query params: query (search term), pages (page number), limit (items per page)
 */
export const searchProducts = async (req, res) => {
    try {
        const { query, pages = 1, limit = 8 } = req.query;


        if (!query || query.trim() === '') {
            return res.status(400).json({
                success: false,
                message: 'Query parameter is required'
            });
        }

        const pageNum = Math.max(1, parseInt(pages) || 1);
        const limitNum = Math.min(50, Math.max(1, parseInt(limit) || 8));
        const skip = (pageNum - 1) * limitNum;


        const normalizedQuery = removeDiacritics(query);





        const searchQuery = {
            $or: [
                { name: { $regex: query, $options: 'i' } },
                { description: { $regex: query, $options: 'i' } }
            ]
        };


        const totalDocuments = await Product.countDocuments(searchQuery);


        const products = await Product.find(searchQuery)
            .sort({ createdAt: -1 })
            .skip(skip)
            .limit(limitNum)
            .lean();




        const totalPages = Math.ceil(totalDocuments / limitNum);

        return res.status(200).json({
            success: true,
            message: `Found ${products.length} products`,
            data: {
                totalPages,
                totalDocuments,
                currentPage: pageNum,
                limit: limitNum,
                products
            }
        });
    } catch (error) {
        console.error(' Search error:', error.message);
        console.error(' Error details:', error);
        return res.status(500).json({
            success: false,
            message: 'Error searching products: ' + error.message
        });
    }
}
