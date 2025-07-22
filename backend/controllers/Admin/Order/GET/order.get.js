import Order from "../../../../models/order/order.js";
import Profile from "../../../../models/user/profile.model.js";

export const getAllOrders = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const skip = (page - 1) * limit;

        const orders = await Order.find()
            .populate('userId', 'email role')
            .populate('shippingMethodId', 'name price')
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })
            .lean();


        const userIds = orders.map(o => o.userId?._id?.toString()).filter(Boolean);
        const profiles = await Profile.find({ userId: { $in: userIds } }).lean();

        const transformedOrders = orders.map(order => {
            const profile = profiles.find(p => p.userId === order.userId?._id?.toString());
            return {
                ...order,
                orderNumber: order.orderCode,
                shippingCost: order.shippingMethodId?.price || 0,
                user: {
                    ...order.userId,
                    name: profile?.fullName || 'N/A',
                    avatar: profile?.avatar?.url || ''
                },
                paymentStatus: order.transactionId ? 'paid' : 'unpaid'
            };
        });

        const total = await Order.countDocuments();

        return res.status(200).json({
            success: true,
            data: transformedOrders,
            pagination: {
                page,
                limit,
                total,
                pages: Math.ceil(total / limit)
            }
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: `Lỗi fetch orders: ${error.message}`
        });
    }
};

export const getOrderById = async (req, res) => {
    try {
        const { id } = req.params;
        const order = await Order.findById(id)
            .populate('userId', 'email role')
            .populate('items.productId')
            .populate('shippingMethodId', 'name price')
            .lean();

        if (!order) {
            return res.status(404).json({ success: false, message: "Không tìm thấy đơn hàng" });
        }

        const profile = await Profile.findOne({ userId: order.userId?._id?.toString() }).lean();

        const transformedOrder = {
            ...order,
            orderNumber: order.orderCode,
            shippingCost: order.shippingMethodId?.price || 0,
            user: {
                ...order.userId,
                name: profile?.fullName || 'N/A',
                avatar: profile?.avatar?.url || ''
            },
            paymentStatus: order.transactionId ? 'paid' : 'unpaid'
        };

        return res.status(200).json({ success: true, data: transformedOrder });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};
