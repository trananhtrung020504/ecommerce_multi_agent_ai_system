import { verifyJWT, handleAuthError } from './shared.auth.js'

/**
 * Mobile authentication middleware
 * Extracts token from Authorization header: "Bearer <token>"
 * Sets req.userId, req.userType = 'mobile'
 */
export const mobileAuth = async (req, res, next) => {
    try {
        const authHeader = req.headers.authorization


        if (!authHeader) {
            return res.status(401).json({
                success: false,
                message: 'Không tìm thấy Authorization header'
            })
        }


        if (!authHeader.startsWith('Bearer ')) {
            return res.status(401).json({
                success: false,
                message: 'Authorization header phải có format: Bearer <token>'
            })
        }


        const token = authHeader.substring(7)

        if (!token) {
            return res.status(401).json({
                success: false,
                message: 'Token không được để trống'
            })
        }


        const decoded = verifyJWT(token)


        req.userId = decoded.userId
        req.userType = 'mobile'

        console.log(`[Mobile Auth] ${req.method} ${req.path} | userId: ${req.userId}`)
        next()
    } catch (error) {
        const { statusCode, message } = handleAuthError(error)
        console.log(`[Mobile Auth] ${message}:`, error.message)
        return res.status(statusCode).json({
            success: false,
            message: message
        })
    }
}
