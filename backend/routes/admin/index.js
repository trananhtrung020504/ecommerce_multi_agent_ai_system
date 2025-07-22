/**
 * Admin/Web API Routes
 * 
 * All routes under /api/admin/* require adminAuth middleware (except /auth/login)
 * Authentication: Access token in cookies (set by login endpoint)
 * 
 * Cookie name: accessToken
 * Set by: res.cookie('accessToken', token, { httpOnly: true, secure: true })
 */

import express from 'express'
import { adminAuth } from '../../middlewares/auth/admin.auth.js'


import adminAuthRoutes from './auth.routes.js'
import adminUploadRoutes from './upload.routes.js'
import adminProductRoutes from './product.routes.js'
import adminOrderRoutes from './order.routes.js'
import adminCategoryRoutes from './category.routes.js'
import adminUserRoutes from './user.routes.js'
import adminBannerRoutes from './banner.routes.js'
import adminVoucherRoutes from './voucher.routes.js'
import adminShippingRoutes from './shipping.routes.js'
import adminReviewRoutes from './review.routes.js'
import adminTransactionRoutes from './transaction.routes.js'

const router = express.Router()


router.use('/auth', adminAuthRoutes)


router.use(adminAuth)


router.use('/upload', adminUploadRoutes)


router.use('/products', adminProductRoutes)
router.use('/orders', adminOrderRoutes)
router.use('/categories', adminCategoryRoutes)
router.use('/users', adminUserRoutes)
router.use('/banners', adminBannerRoutes)
router.use('/vouchers', adminVoucherRoutes)
router.use('/shipping-methods', adminShippingRoutes)
router.use('/reviews', adminReviewRoutes)
router.use('/transactions', adminTransactionRoutes)


router.get('/', (req, res) => {
    return res.status(200).json({
        message: 'Admin API Ready',
        userId: req.userId,
        userType: req.userType
    })
})

export default router
