/**
 * Review Service - Business logic for review operations
 * Used by both mobile and admin routes (no duplication)
 */

import mongoose from 'mongoose'
import Review from '../models/review/review_model.js'
import Order from '../models/order/order.js'
import Product from '../models/product/product.js'

export class ReviewService {

    static async submitReview(userId, reviewData) {
        const { productId, orderId, rating, comment, title } = reviewData
        console.log("submit:",reviewData);


        if (!productId || !orderId || rating === undefined || !comment || !title) {
            throw new Error("Vui lòng điền đầy đủ dữ liệu (tiêu đề, bình luận, đánh giá)")
        }


        if (!mongoose.Types.ObjectId.isValid(orderId)) {
            throw new Error("OrderId không hợp lệ")
        }
        if (!mongoose.Types.ObjectId.isValid(productId)) {
            throw new Error("ProductId không hợp lệ")
        }

        const userIdMongo = new mongoose.Types.ObjectId(userId)
        const orderIdMongo = new mongoose.Types.ObjectId(orderId)
        const productIdMongo = new mongoose.Types.ObjectId(productId)


        const ratingParse = Number.parseInt(rating)
        if (Number.isNaN(ratingParse) || ratingParse <= 0 || ratingParse > 5) {
            throw new Error("Rating không hợp lệ")
        }

        const session = await mongoose.startSession()
        session.startTransaction()

        try {

            const order = await Order.findOne(
                { _id: orderIdMongo, userId: userIdMongo, "items.productId": productIdMongo },
                null,
                { session }
            )

            if (!order) {
                throw new Error("Không có quyền hoặc đơn hàng không tồn tại")
            }


            if (order.status !== 'delivered') {
                throw new Error("Chỉ có thể đánh giá đơn hàng đã giao")
            }


            const reviewExist = await Review.findOne(
                { productId: productIdMongo, userId: userIdMongo, orderId: orderIdMongo },
                null,
                { session }
            )

            if (reviewExist) {

                const oldRating = reviewExist.rating
                await Review.updateOne(
                    { productId: productIdMongo, userId: userIdMongo, orderId: orderIdMongo },
                    { $set: { rating: ratingParse, comment, title } },
                    { session }
                )


                await Product.updateOne(
                    { _id: productIdMongo },
                    { $inc: { totalRating: ratingParse - oldRating } },
                    { session }
                )
            } else {

                await Review.create([{
                    productId: productIdMongo,
                    orderId: orderIdMongo,
                    rating: ratingParse,
                    comment,
                    title,
                    userId: userIdMongo
                }], { session })


                await Product.updateOne(
                    { _id: productIdMongo },
                    {
                        $inc: {
                            totalRating: ratingParse,
                            totalReview: 1
                        }
                    },
                    { session }
                )
            }


            await Order.updateOne(
                { _id: orderIdMongo, "items.productId": productIdMongo },
                { $set: { "items.$.isReview": true } },
                { session }
            )


            const product = await Product.findById(productIdMongo).session(session)
            if (product) {
                product.averageScore = product.totalReview === 0 ? 0 : product.totalRating / product.totalReview
                await product.save({ session })
            }

            await session.commitTransaction()
            session.endSession()

            return { message: "Đánh giá thành công", success: true }

        } catch (error) {
            await session.abortTransaction()
            session.endSession()
            throw error
        }
    }

    static async getProductReviews(productId, page = 1, limit = 10) {
        const skip = (page - 1) * limit

        const reviews = await Review.find({ productId })
            .populate('userId', 'email -_id')
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })

        return reviews
    }

    static async getUserProductReview(userId, productId) {
        const review = await Review.findOne({
            userId: new mongoose.Types.ObjectId(userId),
            productId: new mongoose.Types.ObjectId(productId)
        })

        return review || null
    }

    static async deleteReview(reviewId, userId) {
        const session = await mongoose.startSession()
        session.startTransaction()

        try {
            const review = await Review.findById(reviewId).session(session)

            if (!review) {
                throw new Error("Không tìm thấy đánh giá")
            }

            if (review.userId.toString() !== userId) {
                throw new Error("Bạn không có quyền xóa đánh giá này")
            }


            await Review.deleteOne({ _id: reviewId }, { session })


            await Product.updateOne(
                { _id: review.productId },
                {
                    $inc: {
                        totalRating: -review.rating,
                        totalReview: -1
                    }
                },
                { session }
            )


            const product = await Product.findById(review.productId).session(session)
            if (product) {
                product.averageScore = product.totalReview === 0 ? 0 : product.totalRating / product.totalReview
                await product.save({ session })
            }


            await Order.updateOne(
                { _id: review.orderId, "items.productId": review.productId },
                { $set: { "items.$.isReview": false } },
                { session }
            )

            await session.commitTransaction()
            session.endSession()

            return review

        } catch (error) {
            await session.abortTransaction()
            session.endSession()
            throw error
        }
    }
}
