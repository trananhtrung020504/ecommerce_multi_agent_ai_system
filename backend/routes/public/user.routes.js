import express from 'express'
import { forgotPassword, loginEmail, signUpEmail, verifyForgotPassword } from '../../controllers/User/POST/u.post.js'
import { refreshToken, testDeeplink } from '../../controllers/User/GET/u.get.js'

const router = express.Router()

/**
 * Public User Routes (No authentication required)
 */

router.post('/signup', signUpEmail)
router.post('/login-email', loginEmail)
router.post('/refresh-token', refreshToken)
router.post('/forgot-password', forgotPassword)
router.get('/verify/forgot-password', verifyForgotPassword)
router.get('/test', testDeeplink)

export default router
