/**
 * Admin Transaction Routes
 * Requires: adminAuth middleware
 * Base: /api/admin/transactions
 */

import express from 'express'
import {
    getAllTransactions,
    getTransactionById,
    getTransactionStats,
} from '../../controllers/Admin/Transaction/GET/transaction.get.js'

const router = express.Router()


router.get('/', getAllTransactions)


router.get('/stats', getTransactionStats)


router.get('/:id', getTransactionById)

export default router
