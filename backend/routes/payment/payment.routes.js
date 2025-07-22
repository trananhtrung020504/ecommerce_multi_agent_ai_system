
import express from 'express';
import {  createVNPayPayment, createZaloPay,vnpayReturn, zaloPayCallback } from '../../controllers/Payment/payment.controller.js';
import { mobileAuth } from '../../middlewares/auth/mobile.auth.js';

const router = express.Router();

/**
 * Payment Routes
 * Public callback endpoints (no auth required - called by payment providers)
 */
router.get('/vnpay/return', vnpayReturn);
router.post('/zalopay/callback', zaloPayCallback);

/**
 * Protected payment creation endpoints (auth required)
 */
router.use(mobileAuth);
router.post('/vnpay/create', createVNPayPayment);
router.post('/zalopay/create', createZaloPay);

export default router;






