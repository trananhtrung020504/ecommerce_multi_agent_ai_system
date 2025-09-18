import { OrderService } from "../../../services/order.service.js"

export const getAllOrder = async (req, res) => {
    try {
        const userId = req.userId
        const result = await OrderService.getUserOrders(userId)

        return res.status(200).json({ 
            success: true,
            profile: result.profile, 
            orders: result.orders 
        })
    } catch (error) {

        return res.status(400).json({
            success: false,
            message: error.message || "Lỗi lấy đơn hàng"
        })
    }
}

export const getOrderByStatus = async (req, res) => {
    try {
        const { status } = req.body
        const userId = req.userId
        const page = req.query.page || 1
        const limit = req.query.limit || 4

        const orders = await OrderService.getOrdersByStatus(userId, status, page, limit)

        return res.status(200).json({
            success: true,
            length: orders.length,
            orders
        })
    } catch (error) {

        return res.status(400).json({
            success: false,
            message: error.message
        })
    }
}

export const getOrdersByReviewStatus = async (req, res) => {
    try {
        const userId = req.userId
        const isReview = req.query.isReview === 'true'

        const orders = await OrderService.getOrdersForReview(userId, isReview)

        return res.status(200).json({
            success: true,
            length: orders.length,
            orders
        })
    } catch (error) {

        return res.status(400).json({
            success: false,
            message: error.message
        })
    }
}
