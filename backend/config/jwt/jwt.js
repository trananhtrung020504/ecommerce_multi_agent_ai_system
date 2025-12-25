import jwt from 'jsonwebtoken'
import { ENV_VAR } from '../env_var/ENV_VAR.js'

export const generateToken = ({userId,role}) => {

    const secret = ENV_VAR.JWT_SECRET;

    const accessToken = jwt.sign(
        {userId, role, id: userId},
        secret,
        {expiresIn: '120d'}
    )
    const refreshToken = jwt.sign(
        {userId, id: userId},
        secret,
        {expiresIn: '120d'}
    )

    return {accessToken, refreshToken};
}

export const verifyToken = (token) => {
    return jwt.verify(token, ENV_VAR.JWT_SECRET)
}

