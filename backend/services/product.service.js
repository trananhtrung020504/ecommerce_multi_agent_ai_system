/**
 * Product Service - Business logic for product operations
 * Used by both mobile and admin routes
 */

import Product from '../models/product/product.js'
import mongoose from 'mongoose'

export class ProductService {

    static async getAllProducts(page = 1, limit = 10, filters = {}) {
        const skip = (page - 1) * limit
        let query = {}

        if (filters.category) {
            query.category = filters.category
        }

        if (filters.search) {
            query.$or = [
                { name: { $regex: filters.search, $options: 'i' } },
                { description: { $regex: filters.search, $options: 'i' } }
            ]
        }

        if (filters.minPrice || filters.maxPrice) {
            query.price = {}
            if (filters.minPrice) query.price.$gte = filters.minPrice
            if (filters.maxPrice) query.price.$lte = filters.maxPrice
        }

        const total = await Product.countDocuments(query)
        const products = await Product.find(query)
            .skip(skip)
            .limit(limit)
            .populate('userId', 'email')
            .sort({ createdAt: -1 })

        return {
            products,
            total,
            pages: Math.ceil(total / limit)
        }
    }


    static async getProductById(productId) {
        if (!mongoose.Types.ObjectId.isValid(productId)) {
            throw new Error("ProductId không hợp lệ")
        }

        const product = await Product.findById(productId)
            .populate('userId', 'email')

        if (!product) {
            throw new Error("Sản phẩm không tồn tại")
        }

        return product
    }


    static async getProductsByCategory(categoryId, page = 1, limit = 10) {
        const skip = (page - 1) * limit

        const products = await Product.find({ category: categoryId })
            .skip(skip)
            .limit(limit)
            .populate('userId', 'email')
            .sort({ createdAt: -1 })

        return products
    }


    static async searchProducts(keyword, limit = 20) {
        const products = await Product.find({
            $or: [
                { name: { $regex: keyword, $options: 'i' } },
                { description: { $regex: keyword, $options: 'i' } }
            ]
        })
            .limit(limit)
            .sort({ averageScore: -1 })

        return products
    }


    static async getTopRatedProducts(limit = 10) {
        const products = await Product.find()
            .sort({ averageScore: -1 })
            .limit(limit)

        return products
    }
}
