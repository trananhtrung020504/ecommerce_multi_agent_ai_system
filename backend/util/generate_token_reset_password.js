import CryptoJS from "crypto-js"
export const generateTokenResetPassword = () => {
    const token = CryptoJS.lib.WordArray.random(20).toString(CryptoJS.enc.Hex)
    return token
}