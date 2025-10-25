import User from "../../../models/user/user.model.js";
import Wallet from "../../../models/wallet/wallet.js";


export const getWalletByUserId = async (req,res) => {
    const userId = req.userId;


    const wallet = await Wallet.findOneAndUpdate({userId},{$setOnInsert: {userId}},{new: true,upsert:true})

    return res.status(200).json({
        wallet
    })
}