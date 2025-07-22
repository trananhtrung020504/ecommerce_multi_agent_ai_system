import { verifyJWT, handleAuthError } from './shared.auth.js'

/**
 * Admin/Web authentication middleware
 * Extracts token from cookies: req.cookies.accessToken
 * Sets req.userId, req.userType = 'admin'
 * 
 * Note: Requires cookie-parser middleware in server.js
 * app.use(cookieParser())
 */
export const adminAuth = async (req, res, next) => {
    try {
        const token = req.cookies?.accessToken


        if (!token) {
            return res.status(401).json({
                success: false,
                message: 'Không tìm thấy access token trong cookie'
            })
        }

        if (typeof token !== 'string' || !token.trim()) {
            return res.status(401).json({
                success: false,
                message: 'Access token không hợp lệ'
            })
        }

        const decoded = verifyJWT(token)

        req.userId = decoded.userId
        req.userType = 'admin'

        console.log(`[Admin Auth]  userId: ${req.userId}`)
        next()
    } catch (error) {
        const { statusCode, message } = handleAuthError(error)
        console.log(`[Admin Auth]  ${message}:`, error.message)
        return res.status(statusCode).json({
            success: false,
            message: message
        })
    }
}
