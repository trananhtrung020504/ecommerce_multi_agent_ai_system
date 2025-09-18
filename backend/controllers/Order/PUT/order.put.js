import { OrderService } from "../../../services/order.service.js"

export const updateOrderStatus = async (req, res) => {
    try {
        const { status } = req.body
        const orderId = req.params.orderId

        const order = await OrderService.updateOrderStatus(orderId, status)

        return res.status(200).json({
            success: true,
            message: "Cập nhật trạng thái thành công",
            order
        })
    } catch (error) {

        return res.status(400).json({
            success: false,
            message: error.message
        })
    }
}

export const cancelOrder = async (req, res) => {
    try {
        const orderId = req.params.orderId
        const userId = req.userId

        const order = await OrderService.cancelOrder(orderId, userId)

        return res.status(200).json({
            success: true,
            message: "Hủy đơn hàng thành công",
            order
        })
    } catch (error) {

        return res.status(400).json({
            success: false,
            message: error.message
        })
    }
}

