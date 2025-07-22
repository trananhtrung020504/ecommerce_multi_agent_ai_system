import express from 'express';
import { getAllVouchers, getVoucherById } from '../../controllers/Admin/Voucher/GET/voucher.get.js';
import { createVoucher } from '../../controllers/Admin/Voucher/POST/voucher.post.js';
import { updateVoucher } from '../../controllers/Admin/Voucher/PUT/voucher.put.js';
import { deleteVoucher } from '../../controllers/Admin/Voucher/DELETE/voucher.delete.js';

const router = express.Router();

/**
 * Admin Voucher Routes
 * Base: /api/admin/vouchers
 */

router.get('/', getAllVouchers);
router.get('/:id', getVoucherById);
router.post('/', createVoucher);
router.put('/:id', updateVoucher);
router.delete('/:id', deleteVoucher);

export default router;
