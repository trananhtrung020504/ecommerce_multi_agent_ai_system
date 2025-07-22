import express from 'express';
import { getAllOrders, getOrderById } from '../../controllers/Admin/Order/GET/order.get.js';
import { updateOrderStatus } from '../../controllers/Admin/Order/PUT/order.put.js';

const router = express.Router();

/**
 * Admin Order Routes
 * Base: /api/admin/orders
 */

router.get('/', getAllOrders);
router.get('/:id', getOrderById);
router.put('/:id/status', updateOrderStatus);

export default router;
