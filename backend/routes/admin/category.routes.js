import express from 'express';
import { upload } from '../../config/cloudinary/cloudinary.js';
import { getAllCategories, getCategoryById } from '../../controllers/Admin/Category/GET/category.get.js';
import { createCategory } from '../../controllers/Admin/Category/POST/category.post.js';
import { updateCategory } from '../../controllers/Admin/Category/PUT/category.put.js';
import { deleteCategory, deleteAllCategories } from '../../controllers/Admin/Category/DELETE/category.delete.js';

const router = express.Router();

/**
 * Admin Category Routes
 * Base: /api/admin/categories
 */

router.get('/', getAllCategories);
router.get('/:id', getCategoryById);
router.post('/', upload.single('file'), createCategory);
router.put('/:id', upload.single('file'), updateCategory);
router.delete('/:id', deleteCategory);
router.delete('/all', deleteAllCategories);

export default router;
