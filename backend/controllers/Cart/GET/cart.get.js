import Cart from "../../../models/cart/cart.model.js"


export const getCartQuantity = async (req,res) => {
    const cart = await Cart.findOneAndUpdate({userId:req.userId},{$setOnInsert:{
        products: [],
        totalProducts: 0
    }
},{
    upsert: true,
    new: true,
    setDefaultsOnInsert: true
}

).select('totalProducts')
    console.log('cart: ',cart);
    if(!cart){
        return res.status(404).json({
            totalProducts: 0
        })
    }

    return res.status(200).json({
        cart
    })
}

export const getCartByUserId = async (req,res) => {
    const userId = req.userId

    const cart = await Cart.findOneAndUpdate(
        {
            userId
        },
        {
            $setOnInsert: {
                products: [], totalProducts: 0
            }
        },
        {
            upsert: true, new: true,setDefaultsOnInsert:true
        }
        ).populate([
        {
            path: "products.productId",
            select: "media name price stock size viewCount isHot slug averageScore"
        }
    ])

    if(!cart){
        return res.status(404).json({
            message:"Không tìm thấy giỏ hàng với mã người dùng này"
        })
    }

    return res.status(200).json({
        message: "Lấy giỏ hàng thành công",
        cart
    })
}