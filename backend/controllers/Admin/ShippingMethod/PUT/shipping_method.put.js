import ShippingMethod from "../../../../models/shipping_method/shipping_method.js";
import slug from 'slug';

export const updateShippingMethod = async (req, res) => {
    try {
        const { id } = req.params;
        const { name, cost, estimatedDays, description, isActive } = req.body;

        if (!name || cost === undefined) {
            return res.status(400).json({ success: false, message: "Thiếu tên hoặc giá vận chuyển" });
        }

        const updateData = {
            title: name,
            subTitle: estimatedDays || description || "N/A",
            price: cost,
            slug: slug(name),
        };

        if (isActive !== undefined) {
            updateData.isActive = isActive;
        }

        const updatedMethod = await ShippingMethod.findByIdAndUpdate(
            id,
            updateData,
            { new: true, runValidators: true }
        );

        if (!updatedMethod) {
            return res.status(404).json({ success: false, message: "Không tìm thấy phương thức vận chuyển" });
        }


        const transformedData = {
            ...updatedMethod.toObject(),
            name: updatedMethod.title,
            cost: updatedMethod.price,
            estimatedDays: updatedMethod.subTitle,
            description: updatedMethod.subTitle
        };

        return res.status(200).json({
            success: true,
            message: "Cập nhật phương thức vận chuyển thành công",
            data: transformedData
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi cập nhật phương thức vận chuyển: ${error.message}`
        });
    }
};
