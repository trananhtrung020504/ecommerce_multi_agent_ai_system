import Order from "../../../models/order/order.js";


export const getOrders = async (req, res) => {
    const userId = new mongoose.Types.ObjectId(req.userId);



    const { isReview } = req.query; 


    let matchCondition = { userId: userId };


    if (isReview !== undefined) {

        const isReviewBool = isReview === 'true';
        matchCondition["items.isReview"] = isReviewBool;
    }

    try {
        const orders = await Order.aggregate([
            { $match: matchCondition },
            { $unwind: "$items" },

            ...(isReview !== undefined ? [{ $match: { "items.isReview": isReview === 'true' } }] : []),



            {
                $project: {
                    _id: 1,
                    status: 1,
                    items: {
                        productId: "$items.productId",
                        quantity: "$items.quantity",
                        isReview: "$items.isReview"
                    }
                }
            }
        ]);

        return res.status(200).json({ orders });
    } catch (err) {
        return res.status(500).json({ message: err.message });
    }
};