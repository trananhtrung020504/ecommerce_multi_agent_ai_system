

import nodemailer from 'nodemailer'
import { ENV_VAR } from '../env_var/ENV_VAR.js'

export const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: ENV_VAR.GMAIL_USER,
        pass: ENV_VAR.GMAIL_PASSWORD
    }
})