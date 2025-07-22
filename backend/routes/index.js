/**
 * API Routes Entry Point
 * 
 * Route Structure:
 * - /api/mobile/*      → Mobile API routes
 *   - Public endpoints (login, signup, etc.) - no auth required
 *   - Protected endpoints (profile, order, etc.) - Bearer token required
 * - /api/admin/*       → Admin/Web API (cookie-based auth)
 * - /api/aggregate/*   → Shared aggregate operations
 * 
 * Auth Flow:
 * 1. POST /api/mobile/user/login-email → get accessToken + refreshToken (no auth needed)
 * 2. POST /api/mobile/user/verification → verify email (requires token)
 * 3. GET /api/mobile/user/profile → use Authorization: Bearer <token>
 */

import mobileRoutes from './mobile/index.js'
import adminRoutes from './admin/index.js'
import aggregateRoutes from './aggregate/aggregate.routes.js'
import { handleMulterFileLimit } from '../middlewares/handle_multer.js'

export const initRoutes = (app, io) => {

    app.io = io;


    app.use('/api/mobile', mobileRoutes)


    app.use('/api/admin', adminRoutes)


    app.use('/api/aggregate', aggregateRoutes)


    app.use(handleMulterFileLimit(4))
    app.use(handleMulterFileLimit(8))
}