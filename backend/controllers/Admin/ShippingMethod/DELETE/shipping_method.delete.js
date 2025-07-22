import ShippingMethod from "../../../../models/shipping_method/shipping_method.js";

export const deleteShippingMethod = async (req, res) => {
    try {
        const { id } = req.params;

        const deletedMethod = await ShippingMethod.findByIdAndDelete(id);

        if (!deletedMethod) {
            return res.status(404).json({ success: false, message: "Không tìm thấy phương thức vận chuyển" });
        }

        return res.status(200).json({
            success: true,
            message: "Xoá phương thức vận chuyển thành công",
            data: null
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi xoá phương thức vận chuyển: ${error.message}`
        });
    }
};
