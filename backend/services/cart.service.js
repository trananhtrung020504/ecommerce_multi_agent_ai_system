/**
 * Cart Service - Business logic for shopping cart operations
 * Used by both mobile and admin routes
 */

import Cart from '../models/cart/cart.model.js'
import Product from '../models/product/product.js'
import mongoose from 'mongoose'

export class CartService {
    static async getUserCart(userId) {
        const cart = await Cart.findOne({ userId })
            .populate({
                path: 'products.productId',
                select: 'name price media stock'
            })

        if (!cart) {
            throw new Error("Không tìm thấy giỏ hàng")
        }

        return cart
    }

    static async addToCart(userId, productId, quantity = 1) {
        if (!mongoose.Types.ObjectId.isValid(productId)) {
            throw new Error("ProductId không hợp lệ")
        }

        if (quantity <= 0) {
            throw new Error("Số lượng phải lớn hơn 0")
        }

        const product = await Product.findById(productId)
        if (!product) {
            throw new Error("Sản phẩm không tồn tại")
        }

        if (product.stock < quantity) {
            throw new Error(`Sản phẩm chỉ còn ${product.stock} trong kho`)
        }

        let cart = await Cart.findOne({ userId })
        if (!cart) {
            cart = await Cart.create({
                userId,
                products: [{ productId, quantity }],
                totalProducts: quantity
            })
        } else {
            const existingProduct = cart.products.find(
                p => p.productId.toString() === productId
            )

            if (existingProduct) {
                existingProduct.quantity += quantity
            } else {
                cart.products.push({ productId, quantity })
            }

            cart.totalProducts = cart.products.reduce((sum, p) => sum + p.quantity, 0)
            await cart.save()
        }

        return await cart.populate({
            path: 'products.productId',
            select: 'name price media stock'
        })
    }

    static async removeFromCart(userId, productId) {
        const cart = await Cart.findOne({ userId })
        if (!cart) {
            throw new Error("Không tìm thấy giỏ hàng")
        }

        cart.products = cart.products.filter(
            p => p.productId.toString() !== productId
        )
        cart.totalProducts = cart.products.reduce((sum, p) => sum + p.quantity, 0)

        await cart.save()
        return await cart.populate({
            path: 'products.productId',
            select: 'name price media stock'
        })
    }

    static async updateCartQuantity(userId, productId, newQuantity) {
        if (newQuantity <= 0) {
            return this.removeFromCart(userId, productId)
        }

        const cart = await Cart.findOne({ userId })
        if (!cart) {
            throw new Error("Không tìm thấy giỏ hàng")
        }

        const product = cart.products.find(p => p.productId.toString() === productId)
        if (!product) {
            throw new Error("Sản phẩm không trong giỏ hàng")
        }

        product.quantity = newQuantity
        cart.totalProducts = cart.products.reduce((sum, p) => sum + p.quantity, 0)

        await cart.save()
        return await cart.populate({
            path: 'products.productId',
            select: 'name price media stock'
        })
    }

    static async clearCart(userId) {
        const cart = await Cart.findOne({ userId })
        if (!cart) {
            throw new Error("Không tìm thấy giỏ hàng")
        }

        cart.products = []
        cart.totalProducts = 0
        await cart.save()

        return cart
    }
}
