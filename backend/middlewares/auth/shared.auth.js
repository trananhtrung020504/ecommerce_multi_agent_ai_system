import jwt from 'jsonwebtoken'
import { ENV_VAR } from '../../config/env_var/ENV_VAR.js'

/**
 * Pure JWT verification logic - used by both mobile and admin auth
 * @param {string} token - JWT token to verify
 * @returns {object} - Decoded token { userId, iat, exp }
 * @throws {object} - JWT error { name, message }
 */
export const verifyJWT = (token) => {
    try {
        const decoded = jwt.verify(token, ENV_VAR.JWT_SECRET)
        return decoded
    } catch (error) {
        throw error
    }
}

/**
 * Handle auth errors with consistent response
 * @param {Error} error - JWT error
 * @returns {object} - { statusCode, message }
 */
export const handleAuthError = (error) => {
    if (error.name === 'TokenExpiredError') {
        return {
            statusCode: 401,
            message: 'Token đã hết hạn'
        }
    }
    if (error.name === 'JsonWebTokenError') {
        return {
            statusCode: 401,
            message: 'Token không hợp lệ'
        }
    }
    return {
        statusCode: 401,
        message: 'Lỗi xác thực'
    }
}
