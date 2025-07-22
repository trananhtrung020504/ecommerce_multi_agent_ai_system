import express from 'express'
import { createOrder } from "../../controllers/Order/POST/order.post.js";
import { getAllOrder, getOrderByStatus, getOrdersByReviewStatus } from '../../controllers/Order/GET/order.get.js';
import { updateOrderStatus, cancelOrder } from '../../controllers/Order/PUT/order.put.js';

const router = express.Router()

/**
 * Order Routes
 * 
 * Note: Authentication is handled by parent route (mobile.auth or admin.auth)
 * These routes assume req.userId is already set by parent middleware
 */

router.get('/', getAllOrder)
router.get('/status', getOrderByStatus)
router.get('/review', getOrdersByReviewStatus)
router.post('/', createOrder)
router.put('/cancel/:orderId', cancelOrder)
router.put('/:orderId', updateOrderStatus)

export default router