import TransactionWallet from "../../../../models/wallet/transaction_wallet.js";
import Profile from "../../../../models/user/profile.model.js";

export const getAllTransactions = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const skip = (page - 1) * limit;

        const transactions = await TransactionWallet.find()
            .populate('userId', 'email')
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })
            .lean();

        const userIds = transactions.map(t => t.userId?._id?.toString()).filter(Boolean);
        const profiles = await Profile.find({ userId: { $in: userIds } }).lean();

        const transformedTransactions = transactions.map(t => {
            const profile = profiles.find(p => p.userId === t.userId?._id?.toString());
            return {
                ...t,
                user: {
                    ...t.userId,
                    name: profile?.fullName || 'N/A',
                },
                paymentMethodDisplay: t.paymentMethod === 'VNPAY' ? 'VNPay' : (t.paymentMethod === 'ZALOPAY' ? 'ZaloPay' : 'Xu'),
                status: t.status === 'paid' ? 'completed' : 'pending'
            };
        });

        const total = await TransactionWallet.countDocuments();

        return res.status(200).json({
            success: true,
            data: transformedTransactions,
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
            message: `Lỗi fetch transactions: ${error.message}`
        });
    }
};

export const getTransactionById = async (req, res) => {
    try {
        const { id } = req.params;
        const transaction = await TransactionWallet.findById(id)
            .populate('userId', 'email')
            .lean();

        if (!transaction) {
            return res.status(404).json({ success: false, message: "Không tìm thấy giao dịch" });
        }

        const profile = await Profile.findOne({ userId: transaction.userId?._id?.toString() }).lean();

        const transformedTransaction = {
            ...transaction,
            user: {
                ...transaction.userId,
                name: profile?.fullName || 'N/A',
            },
            paymentMethodDisplay: transaction.paymentMethod === 'VNPAY' ? 'VNPay' : (transaction.paymentMethod === 'ZALOPAY' ? 'ZaloPay' : 'Xu'),
            status: transaction.status === 'paid' ? 'completed' : 'pending'
        };

        return res.status(200).json({ success: true, data: transformedTransaction });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};

export const getTransactionStats = async (req, res) => {
    try {
        const stats = await TransactionWallet.aggregate([
            { $facet: {
                paid: [
                    { $match: { status: 'paid', type: 'DEPOSIT' } },
                    { $group: {
                        _id: null,
                        totalRevenue: { $sum: '$amount' },
                        count: { $sum: 1 }
                    }}
                ],
                refund: [
                    { $match: { status: 'paid', type: 'REFUND' } },
                    { $group: {
                        _id: null,
                        totalRefunds: { $sum: '$amount' },
                        count: { $sum: 1 }
                    }}
                ],
                pending: [
                    { $match: { status: 'pending' } },
                    { $group: {
                        _id: null,
                        pendingPayments: { $sum: '$amount' },
                        count: { $sum: 1 }
                    }}
                ],
                total: [
                    { $group: {
                        _id: null,
                        totalTransactions: { $sum: 1 }
                    }}
                ],
                paidDeposits: [
                    { $match: { status: 'paid', type: 'DEPOSIT' } },
                    { $group: {
                        _id: null,
                        count: { $sum: 1 }
                    }}
                ],
                pendingDeposits: [
                    { $match: { status: 'pending', type: 'DEPOSIT' } },
                    { $group: {
                        _id: null,
                        totalAmount: { $sum: '$amount' },
                        count: { $sum: 1 }
                    }}
                ]
            }}
        ]);

        const result = stats[0];
        const data = {
            totalRevenue: result.paid[0]?.totalRevenue || 0,
            totalRefunds: result.refund[0]?.totalRefunds || 0,
            totalTransactions: result.total[0]?.totalTransactions || 0,
            pendingPayments: result.pending[0]?.pendingPayments || 0,

            paidDepositsCount: result.paidDeposits[0]?.count || 0,
            pendingDepositsCount: result.pendingDeposits[0]?.count || 0,
            pendingDepositsAmount: result.pendingDeposits[0]?.totalAmount || 0
        };

        return res.status(200).json({
            success: true,
            data
        });
    } catch (error) {
        return res.status(500).json({ success: false, message: error.message });
    }
};
