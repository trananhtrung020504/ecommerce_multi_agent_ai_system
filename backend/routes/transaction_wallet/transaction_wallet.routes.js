import express from 'express'
import { getTransactionWallet } from '../../controllers/TransactionWallet/GET/transaction_wallet.get.js';

const router = express.Router()

/**
 * Transaction Wallet Routes
 * Note: Auth middleware applied at parent route (mobile/admin)
 */

router.get('/',getTransactionWallet)

export default router;