/**
 * Wallet Service - Business logic for user wallet operations
 * Used by both mobile and admin routes
 */

import Wallet from '../models/wallet/wallet.js'
import TransactionWallet from '../models/wallet/transaction_wallet.js'
import mongoose from 'mongoose'
import { generateTokenResetPassword } from '../util/generate_token_reset_password.js'

export class WalletService {

    static async getUserWallet(userId) {
        const wallet = await Wallet.findOne({ userId })

        if (!wallet) {
            throw new Error("Không tìm thấy ví")
        }

        return wallet
    }

    static async getWalletBalance(userId) {
        const wallet = await Wallet.findOne({ userId })

        if (!wallet) {
            throw new Error("Không tìm thấy ví")
        }

        return wallet.balanceAfter
    }

    static async getWalletTransactions(userId, page = 1, limit = 10) {
        const skip = (page - 1) * limit

        const wallet = await Wallet.findOne({ userId })
        if (!wallet) {
            throw new Error("Không tìm thấy ví")
        }

        const transactions = await TransactionWallet.find({ walletId: wallet._id })
            .skip(skip)
            .limit(limit)
            .sort({ createdAt: -1 })

        return transactions
    }

    static async addBalance(userId, amount, description = "Nạp xu") {
        if (amount <= 0) {
            throw new Error("Số tiền phải lớn hơn 0")
        }

        const session = await mongoose.startSession()
        session.startTransaction()

        try {
            const wallet = await Wallet.findOne({ userId }).session(session)
            if (!wallet) {
                throw new Error("Không tìm thấy ví")
            }

            wallet.balanceAfter += amount
            await wallet.save({ session })

            const transaction = await TransactionWallet.create([{
                userId,
                walletId: wallet._id,
                type: "TOPUP",
                status: "completed",
                paymentMethod: "BANK",
                transactionCode: generateTokenResetPassword(),
                transactionNo: generateTokenResetPassword(),
                amount,
                paidAt: new Date(),
                balanceAfter: wallet.balanceAfter,
                description
            }], { session })

            await session.commitTransaction()
            session.endSession()

            return {
                wallet,
                transaction: transaction[0]
            }

        } catch (error) {
            await session.abortTransaction()
            session.endSession()
            throw error
        }
    }

    static async hasSufficientBalance(userId, amount) {
        const wallet = await Wallet.findOne({ userId })
        if (!wallet) {
            throw new Error("Không tìm thấy ví")
        }

        return wallet.balanceAfter >= amount
    }
}
