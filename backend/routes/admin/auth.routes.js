import express from 'express';
import { adminLogin, adminLogout, adminRefreshToken } from '../../controllers/Admin/admin.controller.js';
import { verifyAuth } from '../../controllers/Admin/admin.verify.js';
import { adminAuth } from '../../middlewares/auth/admin.auth.js';

const router = express.Router();

/**
 * Admin Auth Routes
 * Base path: /api/admin/auth
 */


router.get('/verify', verifyAuth);


router.post('/login', adminLogin);


router.post('/logout', adminAuth, adminLogout);


router.post('/refresh', adminRefreshToken);

export default router;
