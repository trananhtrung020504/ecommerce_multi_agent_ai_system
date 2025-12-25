class WalletModel {
  final String walletId;
  final int money;

  WalletModel({required this.walletId,required this.money});

  factory WalletModel.fromMap(Map<String,dynamic> map){
    return WalletModel(walletId: map['_id'], money: map['balanceAfter']);
  }

  WalletModel copyWith({
    String? walletId,
    int? money
}){
    return WalletModel(walletId: walletId ?? this.walletId, money: money ?? this.money);
  }
}