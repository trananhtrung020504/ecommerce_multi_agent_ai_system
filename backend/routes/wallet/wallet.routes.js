import express from 'express'
import { getWalletByUserId } from '../../controllers/Wallet/GET/wallet.get.controller.js';

const router = express.Router()

/**
 * Wallet Routes
 * Note: Auth middleware applied at parent route (mobile/admin)
 */

router.get('/',getWalletByUserId)



export default router;