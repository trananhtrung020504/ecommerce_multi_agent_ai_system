import express from 'express'
import { upload } from '../../config/cloudinary/cloudinary.js';
import { getBanner } from '../../controllers/Banner/GET/banner.get.js';
import { createBanner } from '../../controllers/Banner/POST/banner.post.js';
import { deleteAllBanner } from '../../controllers/Banner/DELETE/banner.delete.js';


const router = express.Router()

router.get('/',getBanner)
router.post('/',upload.array('banner',4), createBanner)
router.delete('/',deleteAllBanner)




export default router;