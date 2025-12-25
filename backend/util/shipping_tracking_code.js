export const trackingCode = (prefix) => {
    timestamps = Date.now().toString().slice(-8)
    random = Math.floor(1000 * Math.random() + 9000)
    return `${prefix}${timestamps}${random}`
}