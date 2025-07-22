import express from 'express'
import { getAllShippingMethod } from '../../controllers/ShippingMethod/GET/shipping_method.get.js'
import { createShippingMethod } from '../../controllers/ShippingMethod/POST/shipping_method.post.js'
import { updateShippingMethod } from '../../controllers/ShippingMethod/PUT/shipping_method.put.js'
import { deleteShippingMethod } from '../../controllers/ShippingMethod/DELETE/shipping_method.delete.js'
import { upload } from '../../config/cloudinary/cloudinary.js'

const router = express.Router()

router.get('/',getAllShippingMethod)
router.post('/',createShippingMethod)
router.put('/:shippingMethodId',updateShippingMethod)
router.delete('/:shippingMethodId',deleteShippingMethod)

export default router;