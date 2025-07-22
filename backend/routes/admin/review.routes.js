/**
 * Admin Review Routes
 * Requires: adminAuth middleware
 * Base: /api/admin/reviews
 */

import express from 'express'
import {
    getAllReviews,
    getReviewById,
} from '../../controllers/Admin/Review/GET/review.get.js'
import {
    approveReview,
    rejectReview,
} from '../../controllers/Admin/Review/PUT/review.put.js'
import {
    deleteReview,
} from '../../controllers/Admin/Review/DELETE/review.delete.js'

const router = express.Router()


router.get('/', getAllReviews)


router.get('/:id', getReviewById)


router.put('/:id/approve', approveReview)


router.put('/:id/reject', rejectReview)


router.delete('/:id', deleteReview)

export default router
