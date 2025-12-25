import { ENV_VAR } from "../env_var/ENV_VAR.js"
import { transporter } from "./mail.js"
import { sendVerificationSucessEmailTemplate, sendVerifyEmailTemplates } from "./mail.template.js"

export const sendEmailVerification = async (recipientEmail,code,subject) => {
    const opts = {
        from: 'Trường Đại Học Văn Hiến',
        to: recipientEmail,
        subject: subject,
        html: sendVerifyEmailTemplates.replace("020504",code)
    }
    try{
        const info = await transporter.sendMail(opts)
        console.log(`Mail đã được gửi`, info.response);
    }catch(e){
        console.log(`Có lỗi khi gửi mail xác thực: ${e}`);
        throw new Error(`Lỗi gửi mail xác thực: ${e}`)
    }
}

export const sendVerificationSuccessEmail = async (recipientEmail,qrcode) => {
    const opts = {
        from : `${ENV_VAR.NAME_SCHOOL}`,
        to: recipientEmail,
        subject: 'THÔNG BÁO XÁC NHẬN THÀNH CÔNG',
        html: sendVerificationSucessEmailTemplate.replace('./qr.png',qrcode)
    }

    try{
        const info = await transporter.sendMail(opts)
        console.log(`Mail thông báo xác thực thành công đã được gửi: ${info.response}`);
    }catch(e){
        console.log(`Có lỗi khi gửi mail thông báo xác thực thành công`);
        throw new Error(`Lỗi khi gửi mail thông báo xác thực thành công: ${e}`)
    }
}

export const sendWelcomeGoogleEmail = async (recipientEmail, displayName) => {
    const opts = {
        from: `${ENV_VAR.NAME_SCHOOL}`,
        to: recipientEmail,
        subject: 'Chào mừng bạn đến với ứng dụng!',
        html: `
            <h2>Chào mừng, ${displayName || 'bạn'}! 👋</h2>
            <p>Tài khoản Google của bạn đã được liên kết thành công.</p>

            <h3>Bạn có thể:</h3>
            <ul>
                <li>✅ Đăng nhập bằng Google bất cứ lúc nào</li>
                <li>✅ Thiết lập mật khẩu để đăng nhập bằng email (trong Settings)</li>
                <li>✅ Sử dụng "Quên mật khẩu" nếu cần đặt lại</li>
            </ul>

            <p>Cảm ơn bạn đã sử dụng ứng dụng của chúng tôi!</p>
            <p><strong>${ENV_VAR.NAME_SCHOOL}</strong></p>
        `
    }

    try {
        const info = await transporter.sendMail(opts)
        console.log(`Mail chào mừng Google được gửi: ${info.response}`);
    } catch (e) {
        console.log(`Có lỗi khi gửi mail chào mừng Google: ${e}`);

    }
}