
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:laptrinhdidong/model/transaction_wallet/transaction_wallet_model.dart';

void showSnackbarCustom({required BuildContext context, required String text}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        text,
        style: const TextStyle(color: Colors.white),
      ),
    ),
  );
}

extension PriceFormat on int {
  String toVND(){
    return NumberFormat.currency(
      locale: 'vi_VN',
      symbol: "xu"
    ).format(this);
  }
}

String formatDateType1 (DateTime time) {
  return DateFormat('HH:mm - dd/MM/yyyy').format(time);
}

String formatDateType2 (DateTime time) {
  return DateFormat('MM/yyyy').format(time);
}



List<TransactionWalletItem> parseTransactionGroup (TransactionWalletModel transactionModel){


  final transactionItems = transactionModel.transactionGroups.expand((transactionGroup) => transactionGroup.transactionItems).map((item) => item).toList();

  return transactionItems;
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {






    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }



    String cleanText = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (cleanText.isEmpty) {
      return newValue.copyWith(text: '');
    }


    final formatter = NumberFormat.decimalPattern('vi_VN');


    int value = int.parse(cleanText);


    String newText = formatter.format(value);


    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),


    );
  }
}
