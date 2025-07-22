import express from 'express'
import { upload } from '../../config/cloudinary/cloudinary.js';
import { getAllCategory } from '../../controllers/Category/GET/category.get.js';
import { createCategory } from '../../controllers/Category/POST/category.post.js';
import { updateCategory } from '../../controllers/Category/PUT/category.put.js';
import { deleteAllCategory, deleteCategoryById } from '../../controllers/Category/DELETE/category.delete.js';

const router = express.Router()

router.get('/',getAllCategory)
router.post('/',upload.single('file'),createCategory)
router.put('/:categoryId',upload.single('file'),updateCategory)
router.delete('/',deleteAllCategory)
router.delete('/:categoryId',deleteCategoryById)


export default router;