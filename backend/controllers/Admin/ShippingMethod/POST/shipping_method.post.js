import ShippingMethod from "../../../../models/shipping_method/shipping_method.js";
import slug from 'slug';

export const createShippingMethod = async (req, res) => {
    try {
        const { name, cost, estimatedDays, description } = req.body;

        if (!name || cost === undefined) {
            return res.status(400).json({ success: false, message: "Thiếu tên hoặc giá vận chuyển" });
        }

        const newMethod = await ShippingMethod.create({
            title: name,
            subTitle: estimatedDays || description || "N/A",
            price: cost,
            slug: slug(name),
            isActive: true
        });


        const transformedData = {
            ...newMethod.toObject(),
            name: newMethod.title,
            cost: newMethod.price,
            estimatedDays: newMethod.subTitle,
            description: newMethod.subTitle
        };

        return res.status(201).json({
            success: true,
            message: "Tạo phương thức vận chuyển thành công",
            data: transformedData
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi tạo phương thức vận chuyển: ${error.message}`
        });
    }
};
