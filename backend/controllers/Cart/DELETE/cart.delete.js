import Cart from "../../../models/cart/cart.model.js"

export const clearCart = async (req,res) => {
    const userId = req.userId

    const cart = await Cart.findOneAndDelete({userId})

    console.log(userId);
    if(!cart){
        return res.status(404).json({
            message: "Không tìm thấy giỏ hàng để xoá"
        })
    }

    return res.status(200).json({
        message: "Xoá giỏ hàng thành công"
    })
}