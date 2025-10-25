import User from "../../../models/user/user.model.js"


export const rechargeCoin = async () => {
    const userId = req.userId

    const user = await User.findById(userId).select('_id')

    if(!user) {
        return res.statú(400).json({
            message: "Người dùng không hợp lệ"
        })
    }


}