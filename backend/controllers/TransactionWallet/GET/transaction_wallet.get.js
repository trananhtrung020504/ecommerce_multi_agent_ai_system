import mongoose from "mongoose";
import TransactionWallet from "../../../models/wallet/transaction_wallet.js";

export const getTransactionWallet = async (req,res) => {

    const userId = new mongoose.Types.ObjectId(req.userId)








   const transactions = await TransactionWallet.aggregate([
        {
            $match : {
                userId,
                status: "paid"
            }
        },
        {
            $sort: {paidAt: -1}
        },
        {

            /*
                - Record 1
                Tính _id → { month: 2, year: 2026 }
                Chưa có group này
                Tạo group mới
                Push record 1 vào

                - Record 2
                Tính _id → { month: 2, year: 2026 }
                Group đã tồn tại
                Lấy group đó ra
                Push record 2 vào

                - Record 3
                Tính _id → { month: 3, year: 2026 }
                Chưa có group
                Tạo group mới
                Push record 3 vào

            */
            $group:{
                _id: {

                    month: {$month: "$paidAt"},
                    year: {$year: "$paidAt"}, 
                },
                list: {
                    $push :{
                        _id: "$_id",
                        type: "$type",
                        amount: "$amount",
                        balanceAfter: "$balanceAfter",
                        paidAt: "$paidAt",
                        transactionCode: "$transactionCode"
                    }
                }
            }
        },
        {
            $sort: {
                "_id.year": -1,
                "_id.month": -1,

            }
        }
   ])

    return res.status(200).json({

        transactionsWallet: transactions
    })
}


/*
Câu hỏi luyện viết truy vấn :
"Hãy viết một câu truy vấn Aggregation để lấy Lịch sử giao dịch thành công của một người dùng cụ thể. 
Yêu cầu kết quả trả về phải được gom nhóm theo từng tháng và năm (dựa trên trường paidAt).

Trong mỗi nhóm tháng/năm đó, hãy liệt kê danh sách các giao dịch bao gồm:
- ID phiên giao dịch, loại giao dịch, số tiền giao dịch, số dư sau giao dịch và thời gian thanh toán.
- Cuối cùng, hãy sắp xếp các nhóm này theo thời gian mới nhất (năm giảm dần, tháng giảm dần) để người dùng dễ theo dõi.
"
*/