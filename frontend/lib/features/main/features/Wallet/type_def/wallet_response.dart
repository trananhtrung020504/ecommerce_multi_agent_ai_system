import 'package:laptrinhdidong/model/wallet/wallet_model.dart';

sealed class GetMyWalletReponse {}


class GetMyWalletSuccess extends GetMyWalletReponse{
  final WalletModel wallet;

  GetMyWalletSuccess({required this.wallet});
}

class GetMyWalletFailed extends GetMyWalletReponse{
  final String message;

  GetMyWalletFailed({required this.message});
}

sealed class CreateVNPAYPaymentSessionResponse {}

class CreateVNPAYPaymentSessionSuccess extends CreateVNPAYPaymentSessionResponse{
  final String paymentUrl;
  CreateVNPAYPaymentSessionSuccess({required this.paymentUrl});
}

class CreateVNPAYPaymentSessionFailed extends CreateVNPAYPaymentSessionResponse{
  final String message;

  CreateVNPAYPaymentSessionFailed({required this.message});
}

sealed class CreateZALOPayPaymentSessionResponse {}

class CreateZALOPayPaymentSessionSuccess extends CreateZALOPayPaymentSessionResponse{
  final String orderUrl;
  final String zpTransToken;
  final String transactionCode;
  CreateZALOPayPaymentSessionSuccess({
    required this.orderUrl,
    required this.zpTransToken,
    required this.transactionCode,
  });
}

class CreateZALOPayPaymentSessionFailed extends CreateZALOPayPaymentSessionResponse{
  final String message;

  CreateZALOPayPaymentSessionFailed({required this.message});
}