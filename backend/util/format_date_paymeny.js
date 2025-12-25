export const formatPaymentDate = (date) => {
    const year = date.substring(0,4)
    const month = date.substring(4,6)
    const day = date.substring(6,8)
    const hour = date.substring(8,10)
    const minute = date.substring(10,12)
    const second = date.substring(12,14)

    return new Date(`${year}-${month}-${day}T${hour}:${minute}:${second}`)
}