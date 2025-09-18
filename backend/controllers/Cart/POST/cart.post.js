import Cart from "../../../models/cart/cart.model.js"
import Product from "../../../models/product/product.js"

export const addToCart = async (req, res) => {
    const { productId, quantity } = req.body;
    const userId = req.userId;
    const parseQuantity = Number.parseInt(quantity);

    if (!productId || Number.isNaN(parseQuantity) || parseQuantity <= 0) {
        return res.status(400).json({ message: "Dữ liệu không hợp lệ" });
    }


    const product = await Product.findById(productId).select('stock');
    if (!product) return res.status(404).json({ message: "Sản phẩm không tồn tại" });


    let cart = await Cart.findOne({ userId });

    if (!cart) {
        cart = await Cart.create({ userId, products: [] });
    }


    const itemIndex = cart.products.findIndex(p => p.productId.toString() === productId);

    if (itemIndex > -1) {

        const newQuantity = cart.products[itemIndex].quantity + parseQuantity;
        if (newQuantity > product.stock) {
            return res.status(400).json({ message: `Kho chỉ còn ${product.stock} sản phẩm` });
        }
        cart.products[itemIndex].quantity = newQuantity;
    } else {

        if (parseQuantity > product.stock) {
            return res.status(400).json({ message: `Kho chỉ còn ${product.stock} sản phẩm` });
        }
        cart.products.push({ productId, quantity: parseQuantity });
        cart.totalProducts += 1
    }


    await cart.save();
    const cartPopulated = await cart.populate({
        path: "products.productId",
        select: "name slug isHot price media viewCount averageScore stock"
    });

    return res.status(200).json({
        message: "Cập nhật giỏ hàng thành công",
        cartNew: cartPopulated
    });
};



















































































































































