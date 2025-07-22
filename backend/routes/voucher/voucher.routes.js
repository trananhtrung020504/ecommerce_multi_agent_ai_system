import express from 'express'
import { upload } from '../../config/cloudinary/cloudinary.js';
import { createVoucher } from '../../controllers/Voucher/POST/voucher.post.js';
import { getVoucherByCode, getVouchers } from '../../controllers/Voucher/GET/voucher.get.js';
import { updateVoucherById } from '../../controllers/Voucher/PUT/voucher.put.js';
import { deleteVoucherById } from '../../controllers/Voucher/DELETE/voucher.delete.js';

const router = express.Router()

/**
 * Voucher Routes
 * Note: Auth middleware applied at parent route (mobile/admin)
 */

router.get('/',getVouchers)
router.get('/apply',getVoucherByCode)
router.post('/',createVoucher)
router.put('/:voucherId',updateVoucherById)
router.delete('/:voucherId',deleteVoucherById)
export default router;