import express from 'express'
import { bai1, bai2, bai3 } from '../../learn/aggregate.js';


const router = express.Router()


router.get('/1',bai1)
router.get('/2',bai2)
router.get('/3',bai3)



export default router;