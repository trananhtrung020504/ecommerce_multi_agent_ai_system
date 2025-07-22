import express from 'express';
import { getAllShippingMethods } from '../../controllers/Admin/ShippingMethod/GET/shipping_method.get.js';
import { createShippingMethod } from '../../controllers/Admin/ShippingMethod/POST/shipping_method.post.js';
import { updateShippingMethod } from '../../controllers/Admin/ShippingMethod/PUT/shipping_method.put.js';
import { deleteShippingMethod } from '../../controllers/Admin/ShippingMethod/DELETE/shipping_method.delete.js';

const router = express.Router();

/**
 * Admin Shipping Method Routes
 * Base: /api/admin/shipping-methods
 */

router.get('/', getAllShippingMethods);
router.post('/', createShippingMethod);
router.put('/:id', updateShippingMethod);
router.delete('/:id', deleteShippingMethod);

export default router;
