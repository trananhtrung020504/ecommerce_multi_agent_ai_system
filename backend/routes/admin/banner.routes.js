import express from 'express';
import { getBanners } from '../../controllers/Admin/Banner/GET/banner.get.js';
import { createBanner } from '../../controllers/Admin/Banner/POST/banner.post.js';
import { updateBanner } from '../../controllers/Admin/Banner/PUT/banner.put.js';
import { deleteBanner, deleteAllBanners } from '../../controllers/Admin/Banner/DELETE/banner.delete.js';

const router = express.Router();

/**
 * Admin Banner Routes
 * Base: /api/admin/banners
 */

router.get('/', getBanners);
router.post('/', createBanner);
router.put('/:id', updateBanner);
router.delete('/:id', deleteBanner);
router.delete('/all', deleteAllBanners);

export default router;
