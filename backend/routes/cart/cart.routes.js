import express from 'express'
import { addToCart } from '../../controllers/Cart/POST/cart.post.js';
import { updateCart } from '../../controllers/Cart/PUT/cart.put.js';
import { getCartByUserId, getCartQuantity } from '../../controllers/Cart/GET/cart.get.js';
import { clearCart } from '../../controllers/Cart/DELETE/cart.delete.js';

const router = express.Router()

/**
 * Cart Routes
 * Note: Auth middleware applied at parent route (mobile/admin)
 */

router.get('/',getCartByUserId)
router.get('/quantity',getCartQuantity)
router.post('/',addToCart)
router.put('/',updateCart)
router.delete('/',clearCart)

export default router;