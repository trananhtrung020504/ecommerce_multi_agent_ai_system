import express from 'express'
import { productReview } from '../../controllers/Review/POST/review.p.js';
import { getProductReviews } from '../../controllers/Review/GET/product_reviews.js';

const router = express.Router()

/**
 * Review Routes
 * 
 * Note: Authentication is handled by parent route (mobile.auth or admin.auth)
 * These routes assume req.userId is already set by parent middleware
 */

router.get('/', getProductReviews)
router.post('/', productReview)

export default router