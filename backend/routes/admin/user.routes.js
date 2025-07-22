import express from 'express';
import { getAllUsers, searchUsers } from '../../controllers/Admin/User/GET/user.get.js';
import { banUser, unbanUser } from '../../controllers/Admin/User/PUT/user.put.js';

const router = express.Router();

/**
 * Admin User Routes
 * Base: /api/admin/users
 */

router.get('/', getAllUsers);
router.get('/search', searchUsers);
router.put('/:id/ban', banUser);
router.put('/:id/unban', unbanUser);

export default router;
