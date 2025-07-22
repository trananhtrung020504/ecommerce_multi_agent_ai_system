import ShippingMethod from "../../../../models/shipping_method/shipping_method.js";

export const getAllShippingMethods = async (req, res) => {
    try {
        const methods = await ShippingMethod.find().lean();

        const transformedMethods = methods.map(m => ({
            ...m,
            name: m.title,
            cost: m.price,
            estimatedDays: m.subTitle,
            description: m.subTitle
        }));

        return res.status(200).json({
            success: true,
            data: transformedMethods,
            pagination: {
                total: methods.length
            }
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi fetch shipping methods: ${error.message}`
        });
    }
};
