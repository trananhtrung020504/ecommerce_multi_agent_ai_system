class TransactionWalletItem {
  final String transactionWalletId;
  final String type;
  final DateTime paidAt;
  final int amount;
  final int balanceAfter;
  final String? transactionCode;

  TransactionWalletItem({
    required this.transactionWalletId,
    required this.type,
    required this.paidAt,
    required this.amount,
    required this.balanceAfter,
    this.transactionCode,
  });

  factory TransactionWalletItem.fromMap(Map<String, dynamic> map) {
    return TransactionWalletItem(
      transactionWalletId: map['_id'],
      type: map['type'],
      paidAt: DateTime.parse(map['paidAt']).toLocal(),
      amount: map['amount'],
      balanceAfter: map['balanceAfter'],
      transactionCode: map['transactionCode'] as String?,
    );
  }

  TransactionWalletItem copyWith({
    String? transactionWalletId,
    String? type,
    DateTime? paidAt,
    int? amount,
    int? balanceAfter,
    String? transactionCode,
  }) {
    return TransactionWalletItem(
      transactionWalletId: transactionWalletId ?? this.transactionWalletId,
      type: type ?? this.type,
      paidAt: paidAt ?? this.paidAt,
      amount: amount ?? this.amount,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      transactionCode: transactionCode ?? this.transactionCode,
    );
  }
}






class TransactionGroupDate {
  final String month;
  final String year;

  TransactionGroupDate({required this.month, required this.year});

  factory TransactionGroupDate.fromMap(Map<String, dynamic> map) {
    return TransactionGroupDate(month: map['month'].toString(), year: map['year'].toString());
  }
}

class TransactionWalletGroup {
  final TransactionGroupDate date;
  final List<TransactionWalletItem> transactionItems;

  TransactionWalletGroup({required this.date, required this.transactionItems});

  factory TransactionWalletGroup.fromData(TransactionGroupDate date,List<TransactionWalletItem> transactionWalletItems){
    return TransactionWalletGroup(date: date, transactionItems: transactionWalletItems);
}


}

class TransactionWalletModel {
  final List<TransactionWalletGroup> transactionGroups;
  TransactionWalletModel({
    required this.transactionGroups,
  });

  factory TransactionWalletModel.fromData(List<TransactionWalletGroup> transactionGroups) {
    return TransactionWalletModel(
     transactionGroups: transactionGroups);
  }

  TransactionWalletModel copyWith({
  List<TransactionWalletGroup>? transactionGroups
  }) {
    return TransactionWalletModel(
      transactionGroups: transactionGroups ?? this.transactionGroups,
    );
  }
}
