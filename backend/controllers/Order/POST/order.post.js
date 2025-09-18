import { OrderService } from "../../../services/order.service.js"

export const createOrder = async (req, res) => {
    try {
        const userId = req.userId
        const result = await OrderService.createOrder(userId, req.body)

        return res.status(201).json({
            message: "Tạo đơn hàng thành công",
            order: result.order,
            transaction: result.transaction
        })

    } catch (error) {

        return res.status(400).json({
            message: error.message || "Lỗi tạo đơn hàng"
        })
    }
}