
import crypto from 'crypto';
import { VNPay, ignoreLogger, ProductCode, VnpLocale, dateFormat } from 'vnpay';
import moment from 'moment';
import axios from 'axios';
import Wallet from '../../models/wallet/wallet.js';
import TransactionWallet from '../../models/wallet/transaction_wallet.js';
import CryptoJS from 'crypto-js';
import { formatPaymentDate } from '../../util/format_date_paymeny.js';
import { ENV_VAR } from '../../config/env_var/ENV_VAR.js';
import { emitToUser } from '../../socket-handler.js';
import messageChatbotRoomModel from '../../models/chabot_room/message_room.js';
import chatbotRoomModel from '../../models/chabot_room/chatbot_room.js';




  export const createVNPayPayment = async (req, res) => {
    console.log('đã vào paymeny');
    try {
      const { amount, orderInfo } = req.body;
      const userId = req.userId 

      const userWalletExist = await Wallet.findOneAndUpdate({userId},{$setOnInsert:{userId}},{upsert:true,new:true})

      const transactionCode = CryptoJS.lib.WordArray.random(20).toString(CryptoJS.enc.Hex)
      orderInfo.userId = userId
      orderInfo.walletId = userWalletExist._id
      orderInfo.transactionCode = transactionCode


      const transactionWallet = await TransactionWallet.create(orderInfo)

      const vnpay = new VNPay({
        tmnCode: '64DFOLZV',
        secureSecret: 'O6J4Z89F24EL7WDPFXJEJBX47AGBLQVO',
        vnpayHost: 'https://sandbox.vnpayment.vn',
        testMode: true,
        hashAlgorithm: 'SHA512',
        loggerFn: ignoreLogger,
      });

      const tomorrow = new Date();
      tomorrow.setDate(tomorrow.getDate() + 1);

      const paymentUrl = vnpay.buildPaymentUrl({
        vnp_Amount: Number(amount),
        vnp_IpAddr: '127.0.0.1',
        vnp_TxnRef: 'TEST' + Date.now(),
        vnp_OrderInfo: JSON.stringify(orderInfo),
        vnp_OrderType: ProductCode.Other,
        vnp_ReturnUrl: `${ENV_VAR.SERVER_DEPLOY_URL}/api/mobile/payment/vnpay/return`,
        vnp_Locale: VnpLocale.VN,
        vnp_CreateDate: dateFormat(new Date()),
        vnp_ExpireDate: dateFormat(tomorrow),
      });



      return res.status(200).json({

        paymentUrl,


      })


    } catch (error) {
      console.log('Error',error);
      res.status(500).json({ error: error.message });
    }
  }


    /*
        Req  [Object: null prototype] {
        vnp_Amount: '10000000',
        vnp_BankCode: 'ZALOPAY',
        vnp_BankTranNo: '245569297',
        vnp_CardType: 'QRCODE',
        vnp_OrderInfo: '{"type":"deposit","paymentMethod":"VNPAY","amount":100000,"userId":"697c587e90f979666276189d","walletId":"6997edcb85af11ccf28c48e6","transactionCode":"7646d6829e42655797362186713353c05947a881"}',
        vnp_PayDate: '20260221213617',
        vnp_ResponseCode: '00',
        vnp_TmnCode: '64DFOLZV',
        vnp_TransactionNo: '15428557',
        vnp_TransactionStatus: '00',
        vnp_TxnRef: 'TEST1771684561519',
        vnp_SecureHash: '553ac4a248064fad1eb997672ac17127ec1a26189bc835b3ff2facf834276fbdac04cf6b860b9bbb626eab871e30c34fe5df5e61da499d7b502daeb16d2666f8'
      }
      */
  export const vnpayReturn = async (req, res) => {
    const {vnp_OrderInfo,vnp_Amount,vnp_TxnRef,vnp_PayDate,vnp_ResponseCode,vnp_TransactionNo} = req.query
    const parseOrderInfo = JSON.parse(vnp_OrderInfo)

      console.log('Req ',req.query);

      const userWallet = await Wallet.findOne({userId: parseOrderInfo.userId})

      if (vnp_ResponseCode === '00') {

        console.log('Wallet User: ',userWallet);
        const type = parseOrderInfo.type
        const formatVnPayAmount = vnp_Amount / 100
        let balanceAfter;
        if(type === 'deposit'){
          balanceAfter = userWallet.balanceAfter + formatVnPayAmount
          console.log('Vào Deposit');
        } else if (type === 'spend') {
          balanceAfter = userWallet.balanceAfter - formatVnPayAmount
          console.log('Vào spend');
        }



        const updatedTransaction = await TransactionWallet.findOneAndUpdate({
          "transactionCode": parseOrderInfo.transactionCode,
        },{
          $set: {
            "paidAt": formatPaymentDate(vnp_PayDate),
            "status":"paid",
            "amount": formatVnPayAmount,
            "transactionNo":  vnp_TransactionNo,
            "balanceAfter": balanceAfter
          }
        },{
          new: true
        })

        console.log('Updated Wallet User: ',updatedTransaction);

        userWallet.balanceAfter = balanceAfter
        await userWallet.save()


        const io = req.app.io;
        if (io && updatedTransaction.userId) {
          emitToUser(io, updatedTransaction.userId, 'payment:success', {
            transactionCode: parseOrderInfo.transactionCode,
            amount: formatVnPayAmount,
            transactionNo: vnp_TransactionNo,
            balanceAfter: balanceAfter,
            paidAt: formatPaymentDate(vnp_PayDate),
            type: type
          });
          console.log(`[Payment] Socket event emitted to user ${updatedTransaction.userId}`);
        }

        return res.redirect(`${ENV_VAR.CLIENT_URL}payment?success=true&transactionId=${vnp_TransactionNo}&balanceAfter=${balanceAfter}`)






      } else {
        return res.redirect(`${ENV_VAR.CLIENT_URL}payment?success=false&transactionId=${vnp_TransactionNo}&balanceAfter=${userWallet.balanceAfter}`)






      }

  }


  export const createZaloPay = async (req,res) => {
    try {
      const {amount,type, chatRoomId} = req.body
      const userId = req.userId
      const normalizedType = (type || 'DEPOSIT').toUpperCase()


      if (!amount || !type || !userId) {

        return res.status(400).json({
          success: false,
          message: 'Missing required fields: amount, type, userId'
        });
      }

      if (isNaN(amount) || amount <= 0) {

        return res.status(400).json({
          success: false,
          message: 'Amount must be a positive number'
        });
      }




      const fiveMinutesAgo = new Date(Date.now() - 5 * 60 * 1000);
      const existingTransaction = await TransactionWallet.findOne({
        userId,
        type: normalizedType,
        status: 'pending',
        paymentMethod: 'ZALOPAY',
        amount: Number(amount),
        createdAt: { $gte: fiveMinutesAgo }
      });

      if (existingTransaction) {
        if (chatRoomId && !existingTransaction.chatRoomId) {
          await TransactionWallet.updateOne(
            { _id: existingTransaction._id },
            { $set: { chatRoomId } }
          );
          existingTransaction.chatRoomId = chatRoomId;
        }


        return res.json({
          success: true,
          paymentMethod: 'zalopayapp',
          order_url: existingTransaction.orderUrl || `${ENV_VAR.CLIENT_URL}payment`,
          zp_trans_token: existingTransaction.zpTransToken || '',
          transactionCode: existingTransaction.transactionCode
        });
      }


      const userWalletExist = await Wallet.findOneAndUpdate(
        {userId},
        {$setOnInsert:{userId}},
        {upsert:true,new:true}
      )


      const transactionCode = CryptoJS.lib.WordArray.random(20).toString(CryptoJS.enc.Hex)



      const transactionWallet = await TransactionWallet.create({
        userId,
        walletId: userWalletExist._id,
        type: normalizedType,
        status: 'pending',
        paymentMethod: 'ZALOPAY',
        transactionCode,
        amount: Number(amount),
        chatRoomId: chatRoomId || undefined
      })

      const config = {
        app_id: '2553',
        key1: 'PcY4iZIKFCIdgZvA6ueMcMHHUbRLYjPL',
        key2: 'kLtgPl8HHhfvMuDHPwKfgfsY4Ydm9eIz',
        endpoint: 'https://sb-openapi.zalopay.vn/v2/create',
      };

      const transID = Math.floor(Math.random() * 1000000);
      const order = {
        app_id: config.app_id,
        app_trans_id: `${moment().format('YYMMDD')}_${transID}`,
        app_user: userId.toString(),
        app_time: Date.now(),
        item: JSON.stringify([]),
        embed_data: JSON.stringify({
          redirecturl: `${ENV_VAR.CLIENT_URL}payment`,
          transactionCode,
          userId: userId.toString(),
          chatRoomId: chatRoomId || ''
        }),
        amount: Number(amount),
        description: `Nạp tiền ${normalizedType === 'DEPOSIT' ? 'vào ví' : 'từ ví'}`,
        bank_code: '',
        callback_url: `${ENV_VAR.SERVER_DEPLOY_URL}/api/mobile/payment/zalopay/callback`,
      };


      const data = `${config.app_id}|${order.app_trans_id}|${order.app_user}|${order.amount}|${order.app_time}|${order.embed_data}|${order.item}`;
      order.mac = crypto
        .createHmac('sha256', config.key1)
        .update(data)
        .digest('hex');

      console.log('ZaloPay Request:', order);

      const response = await axios.post(config.endpoint, null, { params: order });

      console.log('ZaloPay Response:', response.data);

      if (response.data.return_code === 1) {

        await TransactionWallet.updateOne(
          { _id: transactionWallet._id },
          {
            $set: {
              orderUrl: response.data.order_url,
              zpTransToken: response.data.zp_trans_token
            }
          }
        );

        return res.json({
          success: true,
          paymentMethod: 'zalopayapp',
          order_url: response.data.order_url,
          zp_trans_token: response.data.zp_trans_token,
          transactionCode
        });
      } else {
        return res.status(400).json({
          success: false,
          message: response.data.return_message,
        });
      }
    } catch (error) {
      console.log('Error', error);
      res.status(500).json({ error: error.message });
    }
  }

  export const zaloPayCallback = async (req, res) => {
    try {


      const { data, mac } = req.body;
      const key2 = "kLtgPl8HHhfvMuDHPwKfgfsY4Ydm9eIz";


      const macCheck = crypto
        .createHmac("sha256", key2)
        .update(data)
        .digest("hex");

      if (macCheck !== mac) {
        return res.json({ return_code: -1, return_message: "mac not equal" });
      }


      const callbackData = JSON.parse(data);

      const { app_trans_id, amount, zp_trans_id, embed_data } = callbackData;


      let transactionCode;
      let callbackChatRoomId;
      try {
        const embedParsed = JSON.parse(embed_data);
        transactionCode = embedParsed.transactionCode;
        callbackChatRoomId = embedParsed.chatRoomId;
      } catch (err) {
        console.log("Could not parse embed_data");
      }

      if (!transactionCode) {
        return res.json({ return_code: 0, return_message: "transactionCode not found" });
      }



      const transactionWallet = await TransactionWallet.findOne({ transactionCode });

      if (!transactionWallet) {
        return res.json({ return_code: 0, return_message: "transaction not found" });
      }


      if (transactionWallet.status === 'paid') {
        return res.json({ return_code: 1, return_message: "success" });
      }

      if (!transactionWallet.chatRoomId && callbackChatRoomId) {
        await TransactionWallet.updateOne(
          { _id: transactionWallet._id },
          { $set: { chatRoomId: callbackChatRoomId } }
        );
        transactionWallet.chatRoomId = callbackChatRoomId;
      }

      if (!transactionWallet.chatRoomId) {
        const fallbackRoom = await chatbotRoomModel.findOne({ userId: transactionWallet.userId }).select('_id');
        if (fallbackRoom?._id) {
          await TransactionWallet.updateOne(
            { _id: transactionWallet._id },
            { $set: { chatRoomId: fallbackRoom._id } }
          );
          transactionWallet.chatRoomId = fallbackRoom._id;
          console.log(`[Payment] Fallback chatRoomId applied: ${String(fallbackRoom._id)}`);
        }
      }


      const userWallet = await Wallet.findOne({ userId: transactionWallet.userId });

      if (!userWallet) {
        return res.json({ return_code: 0, return_message: "wallet not found" });
      }


      const formatZaloPayAmount = Number(amount);
      const balanceBefore = userWallet.balanceAfter;
      let balanceAfter;
      const type = transactionWallet.type.toUpperCase();

      if (type === 'DEPOSIT') {
        balanceAfter = userWallet.balanceAfter + formatZaloPayAmount;
      } else if (type === 'SPEND') {
        balanceAfter = userWallet.balanceAfter - formatZaloPayAmount;
      } else {
        balanceAfter = userWallet.balanceAfter;
      }


      const updatedTransaction = await TransactionWallet.findOneAndUpdate(
        { transactionCode },
        {
          $set: {
            status: 'paid',
            paidAt: new Date(),
            amount: formatZaloPayAmount,
            transactionNo: zp_trans_id,
            balanceAfter
          }
        },
        { new: true }
      );


      userWallet.balanceAfter = balanceAfter;
      await userWallet.save();


      const io = req.app.io;
      if (io && updatedTransaction.userId) {
        const emitUserId = String(updatedTransaction.userId);
        emitToUser(io, updatedTransaction.userId, 'payment:success', {
          transactionCode: transactionCode,
          amount: formatZaloPayAmount,
          transactionNo: zp_trans_id,
          balanceBefore: balanceBefore,
          balanceAfter: balanceAfter,
          paidAt: new Date().toISOString(),
          type: updatedTransaction.type
        });
        console.log(`[Payment] Socket event emitted to user ${emitUserId}`);
      }


      if (updatedTransaction.chatRoomId) {
        const successText = `Thanh toán ZaloPay thành công. Bạn đã nạp ${formatZaloPayAmount.toLocaleString('vi-VN')} VND và được cộng +${formatZaloPayAmount.toLocaleString('vi-VN')} xu (1 VND = 1 xu). Số dư trước giao dịch: ${balanceBefore.toLocaleString('vi-VN')} xu. Số dư sau giao dịch: ${balanceAfter.toLocaleString('vi-VN')} xu.`;
        const botMessage = await messageChatbotRoomModel.create({
          userId: updatedTransaction.userId,
          roomId: updatedTransaction.chatRoomId,
          message: successText,
          content: {
            transactionCode,
            amount: formatZaloPayAmount,
            balanceBefore,
            balanceAfter,
            paidAt: new Date().toISOString()
          },
          isBot: true,
          type: 'answer_question',
          interrupted: false
        });

        if (io) {
          console.log(`[Payment] Emitting ai:response for user=${String(updatedTransaction.userId)} room=${String(updatedTransaction.chatRoomId)}`);
          emitToUser(io, updatedTransaction.userId, 'ai:response', {
            data: botMessage
          });
          console.log(`[Payment] Chatbot success message emitted for user ${String(updatedTransaction.userId)}`);
        }
      } else {
        console.log(`[Payment] Skip ai:response because chatRoomId is empty for transactionCode=${transactionCode}`);
      }

      return res.json({ return_code: 1, return_message: "success" });
    } catch (error) {
      console.error("Callback error:", error);
      return res.json({ return_code: 0, return_message: error.message });
    }
  };





























































































































































export const getAllTransactions = (req, res) => res.status(200).json({ success: true, data: [] });
export const getTransactionById = (req, res) => res.status(200).json({ success: true, data: {} });
export const getTransactionsByOrder = (req, res) => res.status(200).json({ success: true, data: [] });
export const getTransactionStats = (req, res) => res.status(200).json({ success: true, data: {} });
export const searchTransactions = (req, res) => res.status(200).json({ success: true, data: [] });
