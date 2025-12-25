import {v2 as cloudinary} from 'cloudinary'
import { ENV_VAR } from '../env_var/ENV_VAR.js'
import multer from 'multer'

cloudinary.config({
    cloud_name:ENV_VAR.CLOUDINARY_NAME,
    api_key:ENV_VAR.CLOUDINARY_API_KEY,
    api_secret:ENV_VAR.CLOUDINARY_API_SECRET,
})


export const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fieldSize: 5 * 1024 * 1024
    }
})


export default cloudinary