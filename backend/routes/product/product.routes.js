import express from 'express'
import { upload } from '../../config/cloudinary/cloudinary.js';
import { getDetailProductById, getProductByCategory, getProductsByCondition, getProductsHomePage } from '../../controllers/Product/GET/p.get.js';
import { searchProducts } from '../../controllers/Product/GET/search.get.js';
import { createProduct, reviewProduct} from '../../controllers/Product/POST/p.post.js';
import { updateProduct } from '../../controllers/Product/PUT/p.put.js';
import { deleteAllProduct, deleteProductById } from '../../controllers/Product/DELETE/p.delete.js';

const router = express.Router()

/**
 * Product Routes
 * Note: Auth middleware applied at parent route (mobile/admin)
 */

router.get('/home',getProductsHomePage)
router.get('/search',searchProducts)
router.get('/conditions',getProductsByCondition)
router.get('/category/:categoryId',getProductByCategory)
router.get('/:productId',getDetailProductById)
router.put('/:productId', upload.fields([{name: 'media',maxCount: 8}]), updateProduct)
router.delete('/all',deleteAllProduct)
router.delete('/:productId',deleteProductById)
router.post('/',upload.fields([{name: 'media',maxCount: 8}]),createProduct)
router.post('/:productId/review',reviewProduct)


export default router;