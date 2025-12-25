/**
 * Order Service - Business logic for order operations
 * Used by both mobile and admin routes (no duplication)
 */

import mongoose from 'mongoose'
import Product from '../models/product/product.js'
import ShippingMethod from '../models/shipping_method/shipping_method.js'
import Voucher from '../models/voucher/voucher.js'
import Wallet from '../models/wallet/wallet.js'
import Cart from '../models/cart/cart.model.js'
import TransactionWallet from '../models/wallet/transaction_wallet.js'
import Profile from '../models/user/profile.model.js'
import { getNextOrderNumber } from '../util/get_next_order_number.js'
import { generateTokenResetPassword } from '../util/generate_token_reset_password.js'
import Order from '../models/order/order.js'

export class OrderService {

    static async createOrder(userId, orderData) {
        const session = await mongoose.startSession()
        session.startTransaction()

        try {
            const { orderItems, shippingId, voucher } = orderData

            if (!orderItems || orderItems.length === 0) {
                throw new Error("Không có sản phẩm")
            }


            const productIds = orderItems.map(i => i.productId)
            const products = await Product.find({
                _id: { $in: productIds }
            }).select("_id stock price name").session(session)

            if (products.length !== productIds.length) {
                throw new Error("Có sản phẩm không tồn tại")
            }

            const productMap = new Map()
            products.forEach(p => {
                productMap.set(p._id.toString(), p)
            })

            let beforePrice = 0

            for (const item of orderItems) {
                const product = productMap.get(item.productId)

                if (!product) {
                    throw new Error("Sản phẩm không tồn tại")
                }

                if (item.quantity <= 0) {
                    throw new Error("Số lượng không hợp lệ")
                }

                if (product.stock < item.quantity) {
                    throw new Error(`Sản phẩm ${product.name} chỉ còn ${product.stock}`)
                }

                beforePrice += product.price * item.quantity
                product.stock -= item.quantity
                await product.save({ session })
            }


            const shipping = await ShippingMethod.findById(shippingId).session(session)

            if (!shipping || !shipping.isActive) {
                throw new Error("Phương thức vận chuyển không hợp lệ")
            }

            const shippingPrice = shipping.price


            let discountPrice = 0
            let voucherDoc = null

            if (voucher) {
                voucherDoc = await Voucher.findOne({
                    voucherCode: voucher.toUpperCase()
                }).session(session)

                if (!voucherDoc || !voucherDoc.isActive) {
                    throw new Error("Voucher không hợp lệ")
                }

                if (voucherDoc.quantity <= 0) {
                    throw new Error("Voucher đã hết lượt sử dụng")
                }

                if (voucherDoc.expiresAt < new Date()) {
                    throw new Error("Voucher đã hết hạn")
                }

                discountPrice = Math.floor(
                    ((beforePrice + shippingPrice) * voucherDoc.discountPercent) / 100
                )

                voucherDoc.quantity -= 1
                await voucherDoc.save({ session })
            }


            const totalAmount = beforePrice + shippingPrice - discountPrice


            const wallet = await Wallet.findOne({ userId }).session(session)

            if (!wallet) {
                throw new Error("Không tìm thấy ví")
            }

            if (wallet.balanceAfter < totalAmount) {
                throw new Error(`Số dư không đủ: Số dư của bạn (${wallet.balanceAfter} < ${totalAmount})`)
            }

            wallet.balanceAfter -= totalAmount
            await wallet.save({ session })


            const transaction = await TransactionWallet.create(
                [{
                    userId,
                    walletId: wallet._id,
                    type: "SPEND",
                    status: "paid",
                    paymentMethod: "XU",
                    transactionCode: generateTokenResetPassword(),
                    transactionNo: generateTokenResetPassword(),
                    amount: totalAmount,
                    paidAt: new Date(),
                    balanceAfter: wallet.balanceAfter
                }],
                { session }
            )


            const orderCodeNumber = await getNextOrderNumber()
            const orderCode = `ORDERSKU${orderCodeNumber}`

            const order = await Order.create(
                [{
                    orderCode,
                    userId,
                    shippingMethodId: shipping._id,
                    items: orderItems.map(item => ({
                        productId: item.productId,
                        quantity: item.quantity,
                        price: productMap.get(item.productId).price
                    })),
                    beforePrice: beforePrice + shippingPrice,
                    discount: discountPrice,
                    totalAmount,
                    status: "pending",
                    transactionId: transaction[0]._id,
                }],
                { session }
            )


            await Cart.updateOne(
                { userId },
                { $set: { products: [], totalProducts: 0 } },
                { session }
            )

            await session.commitTransaction()
            session.endSession()

            return {
                order: order[0],
                transaction: transaction[0]
            }

        } catch (error) {
            await session.abortTransaction()
            session.endSession()
            throw error
        }
    }


    static async getUserOrders(userId) {
        const profile = await Profile.findOne({ userId }).select("fullName avatar phoneNumber")

        const orders = await Order.find({ userId })
            .populate({
                path: "items.productId",
                select: "name media size gender price"
            }).populate({
                path: "userId",
                select: "email"
            })
            .sort({ createdAt: -1 })
            .lean()

        return { profile, orders }
    }


    static async getOrdersByStatus(userId, status, page = 1, limit = 4) {
        if (!status) {
            throw new Error("Không thể lấy đơn hàng do không nhận được trạng thái đơn hàng")
        }

        const skip = (page - 1) * limit

        const orders = await Order.find({ status, userId })
            .skip(skip)
            .limit(limit)
            .populate({
                path: "items.productId",
                select: "name media size gender price userId",
                populate: {
                    path: "userId",
                    select: "email"
                }
            })

        return orders
    }

    static async getOrdersForReview(userId, isReview) {
        const userIdMongo = new mongoose.Types.ObjectId(userId)

        const matchCondition = {
            userId: userIdMongo,
            status: 'delivered',
            "items.isReview": isReview
        }

        const orders = await Order.aggregate([
            { $match: matchCondition },
            { $unwind: "$items" },
            { $match: { "items.isReview": isReview } },


            {
                $lookup: {
                    from: "products",
                    localField: "items.productId",
                    foreignField: "_id",
                    as: "product"
                }
            },
            { $unwind: { path: "$product", preserveNullAndEmptyArrays: true } },


            {
                $lookup: {
                    from: "users",
                    localField: "product.userId",
                    foreignField: "_id",
                    as: "creator"
                }
            },
            { $unwind: { path: "$creator", preserveNullAndEmptyArrays: true } },


            {
                $lookup: {
                    from: "reviews",
                    let: { productId: "$items.productId", userId: "$userId", orderId: "$_id" },
                    pipeline: [
                        {
                            $match: {
                                $expr: {
                                    $and: [
                                        { $eq: ["$productId", "$$productId"] },
                                        { $eq: ["$userId", "$$userId"] },
                                        { $eq: ["$orderId", "$$orderId"] }
                                    ]
                                }
                            }
                        }
                    ],
                    as: "allReviews"
                }
            },


            {
                $addFields: {
                    review: {
                        $filter: {
                            input: "$allReviews",
                            as: "rev",
                            cond: {
                                $and: [
                                    { $eq: ["$$rev.productId", "$items.productId"] },
                                    { $eq: ["$$rev.userId", "$userId"] },
                                    { $eq: ["$$rev.orderId", "$_id"] }
                                ]
                            }
                        }
                    }
                }
            },


            {
                $addFields: {
                    review: { $arrayElemAt: ["$review", 0] }
                }
            },


            {
                $project: {
                    _id: "$_id",
                    orderCode: "$orderCode",
                    userId: "$userId",
                    product: {
                        _id: "$product._id",
                        name: "$product.name",
                        media: "$product.media",
                        category: "$product.category",
                        price: "$items.price",
                        size: "$product.size",
                        gender: "$product.gender"
                    },
                    items: "$items",
                    review: "$review",
                    status: "$status",
                    createdAt: "$createdAt"
                }
            },

            { $sort: { createdAt: -1 } }
        ])

        return orders
    }

    static async updateOrderStatus(orderId, newStatus) {
        if (!newStatus) {
            throw new Error("Trạng thái đơn hàng là bắt buộc")
        }

        const orderUpdated = await Order.findByIdAndUpdate(
            orderId,
            { status: newStatus },
            { new: true, runValidators: true }
        )

        if (!orderUpdated) {
            throw new Error("Không tìm thấy đơn hàng với mã ID này")
        }

        return orderUpdated
    }

    static async cancelOrder(orderId, userId) {
        const session = await mongoose.startSession()
        session.startTransaction()

        try {
            const order = await Order.findById(orderId).session(session)

            if (!order) {
                throw new Error("Không tìm thấy đơn hàng")
            }

            if (order.userId.toString() !== userId) {
                throw new Error("Bạn không có quyền hủy đơn hàng này")
            }

            if (order.status !== 'pending') {
                throw new Error(`Không thể hủy đơn hàng ở trạng thái ${order.status}. Chỉ hủy được khi đơn hàng ở trạng thái pending`)
            }


            await Order.updateOne(
                { _id: orderId },
                { status: 'cancelled' },
                { session }
            )


            const refundAmount = order.totalAmount

            const wallet = await Wallet.findOne({ userId }).session(session)
            if (!wallet) {
                throw new Error("Ví không tồn tại")
            }

            wallet.balanceAfter += refundAmount
            await wallet.save({ session })


            await TransactionWallet.create(
                [{
                    userId,
                    walletId: wallet._id,
                    type: "REFUND",
                    status: "completed",
                    paymentMethod: "XU",
                    transactionCode: generateTokenResetPassword(),
                    transactionNo: generateTokenResetPassword(),
                    amount: refundAmount,
                    paidAt: new Date(),
                    balanceAfter: wallet.balanceAfter,
                    description: `Hoàn tiền từ đơn hàng ${order.orderCode}`
                }],
                { session }
            )

            await session.commitTransaction()
            session.endSession()

            return { ...order.toObject(), status: 'cancelled' }

        } catch (error) {
            await session.abortTransaction()
            session.endSession()
            throw error
        }
    }
}
