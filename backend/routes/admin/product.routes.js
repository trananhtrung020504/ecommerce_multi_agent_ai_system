import express from 'express';
import { getAllProducts, getProductById, searchProducts } from '../../controllers/Admin/Product/GET/product.get.js';
import { createProduct } from '../../controllers/Admin/Product/POST/product.post.js';
import { updateProduct } from '../../controllers/Admin/Product/PUT/product.put.js';
import { deleteProduct } from '../../controllers/Admin/Product/DELETE/product.delete.js';

const router = express.Router();

/**
 * Admin Product Routes
 * Base: /api/admin/products
 */

router.get('/', getAllProducts);
router.get('/search', searchProducts);
router.get('/:id', getProductById);
router.post('/', createProduct);
router.put('/:id', updateProduct);
router.delete('/:id', deleteProduct);

export default router;
