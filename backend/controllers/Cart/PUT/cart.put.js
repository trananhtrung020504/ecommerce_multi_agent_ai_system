import Cart from "../../../models/cart/cart.model.js"
import Product from "../../../models/product/product.js"



export const updateCart = async (req,res) => {
    const {productId,quantity} = req.body

    console.log('Quantity: ',quantity);
    const userId = req.userId

    if(!productId || quantity === undefined){
        return res.status(400).json({
            message: "Vui lòng điền đầy đủ dữ liệu"
        })
    }

    const parseQuantity = Number.parseInt(quantity)

    if(Number.isNaN(parseQuantity)  || parseQuantity < 0){
        return res.status(400).json({
            message: "Số lượng không hợp lệ"
        })
    }

    const productExist = await Product.findOne({_id:productId}).select('_id stock')

    if(!productExist){
        return res.status(404).json({
            message : "Không tìm thấy sản phẩm với ID này"
        })
    }

    const cartExists = await Cart.exists({userId})

    if(!cartExists) {
        return res.status(404).json({
            message:"Không tìm thấy giỏ hàng của người dúng"
        })
    }


    const productExistIncart = await Cart.findOne(
        {
            userId,
            "products":{
                $elemMatch:{
                    "productId":productId
                }
            }
        }
    )

    if(!productExistIncart) return res.status(400).json({
        message: "Không tìm thấy item với mã ID này trong giỏ hàng"
    })

    const totalProducts = productExistIncart.totalProducts

    if(parseQuantity === 0){
        const cartNew = await Cart.findOneAndUpdate(
            { userId },
            {
              $pull: {
                products: { productId }
              },
              $set : {
                totalProducts: totalProducts - 1 >= 0 ? totalProducts -1  : 0
              }
            },
            { new: true }
          ).populate({
            path: "products.productId",
            select: "name slug isHot price media viewCount averageScore stock"
        })

          return res.status(200).json({
            message: "Đã xoá sản phẩm khỏi giỏ hàng",
            cartItemsLength: cartNew.products.length,
            cartNew
          })
    }

    const checkQuantity = parseQuantity > productExist.stock

    if(checkQuantity){
        await Cart.findOneAndUpdate(
            {
                userId, 
                products: {
                    $elemMatch : {
                        "productId": productId
                    }
                },
            },{
                $set : {
                    "products.$.quantity": productExist.stock
                }
        })


        const cartNew = await Cart.findOneAndUpdate({
            userId
        },{
            $pull : {

                products : {
                    quantity: 0
                }
            }
        },{
            new: true
        }).populate({
            path: "products.productId",
            select: "name slug isHot price media viewCount averageScore stock"
        })
        return res.status(200).json({
            message: `Số lượng không hợp lệ. Số lượng sản phẩm còn: (${productExist.stock}) < Số lượng cần mua: (${parseQuantity})`,
            cartItemsLength: cartNew.products.length,
            cartNew,
        })
    }
    console.log('Body: ',req.body);

    const cartNew = await Cart.findOneAndUpdate(
        {
            userId,

            'products':{
                $elemMatch: {
                    'productId': productId
                }
            }
        },
        {
            $set : {

                'products.$.quantity' : parseQuantity




            }
        },
        {
            new: true,








        }
    ).populate({
        path: "products.productId",
        select: "name slug isHot price media viewCount averageScore stock"

    })

    return res.status(200).json({
        message: "Cập nhật số lượng thành công",
        cartItemsLength: cartNew.products.length,
        cartNew
    })
}