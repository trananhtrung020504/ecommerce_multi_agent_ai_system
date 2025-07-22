import express from 'express'
import { mobileAuth } from '../../middlewares/auth/mobile.auth.js'
import { forgotPassword, loginEmail, googleSignInLogin, logout, signUpEmail, verificationEmail, verifyForgotPassword } from '../../controllers/User/POST/u.post.js'
import { checkAuth, getUserProfile, refreshToken, testDeeplink } from '../../controllers/User/GET/u.get.js'
import { ENV_VAR } from '../../config/env_var/ENV_VAR.js'

const router = express.Router()

/**
 * User Routes - Mixed public and protected
 * 
 * Public routes (no auth required):
 * - POST /signup
 * - POST /login-email
 * - POST /refresh-token
 * - POST /forgot-password
 * - GET /verify/forgot-password
 * - GET /test
 * 
 * Protected routes (mobileAuth required):
 * - POST /verification
 * - GET /check-auth
 * - GET /profile
 */


router.post('/signup', signUpEmail)
router.post('/login-email', loginEmail)
router.post('/auth-google-token', googleSignInLogin)
router.post('/refresh-token', refreshToken)
router.post('/forgot-password', forgotPassword)
router.get('/verify/forgot-password', verifyForgotPassword)
router.get('/test', testDeeplink)


router.use(mobileAuth)


router.post('/verification', verificationEmail)
router.post('/logout', logout)
router.get('/check-auth', checkAuth)
router.get('/profile', getUserProfile)

export default router
