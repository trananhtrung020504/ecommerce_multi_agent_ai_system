/**
 * Mobile API Routes - PROTECTED
 * 
 * Each feature route manages its own authentication:
 * - Public endpoints don't use mobileAuth
 * - Protected endpoints use mobileAuth middleware
 * 
 * Example: Authorization: Bearer <jwt-token>
 */

import express from 'express'


import userRoutes from './user.routes.js'
import bannerRoutes from '../banner/banner.routes.js'
import categoryRoutes from '../category/category.routes.js'
import productRoutes from '../product/product.routes.js'
import cartRoutes from '../cart/cart.routes.js'
import botRoutes from '../chatbot/bot.routes.js'
import shippingMethodRoutes from '../shipping_method/shipping_method.routes.js'
import voucherRoutes from '../voucher/voucher.routes.js'
import walletRoutes from '../wallet/wallet.routes.js'
import paymentRoutes from '../payment/payment.routes.js'
import orderRoutes from '../order/order.routes.js'
import reviewRoutes from '../review/review.routes.js'
import transactionWalletRoutes from '../transaction_wallet/transaction_wallet.routes.js'
import { mobileAuth } from '../../middlewares/auth/mobile.auth.js'

const router = express.Router()


router.use('/user', userRoutes)
router.use('/payment', paymentRoutes)


router.use(mobileAuth)

router.use('/banner', bannerRoutes)
router.use('/products', productRoutes)
router.use('/shipping-method', shippingMethodRoutes)
router.use('/category', categoryRoutes)
router.use('/cart', cartRoutes)
router.use('/chat/bot', botRoutes)
router.use('/voucher', voucherRoutes)
router.use('/wallet', walletRoutes)
router.use('/order', orderRoutes)
router.use('/transaction-wallet', transactionWalletRoutes)
router.use('/review', reviewRoutes)

export default router
