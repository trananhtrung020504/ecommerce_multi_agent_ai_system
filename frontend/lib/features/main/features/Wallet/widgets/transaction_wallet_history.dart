import 'package:flutter/material.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/model/transaction_wallet/transaction_wallet_model.dart';


class TransactionWalletHistory extends StatelessWidget {
  final bool isDark;
  final TransactionWalletModel transactions;
  const TransactionWalletHistory({super.key,required this.isDark, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.pink, width: 2),
            ),
          ),
          child: Text(
            'Tất cả',
            style: TextStyle(
              color: Colors.pink,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
        SizedBox(height: 12),
        MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: ListView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: transactions.transactionGroups.length,
            itemBuilder: (context, idx) {
              final transactionGroup = transactions.transactionGroups[idx];
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.transparent
                          : Colors.blue.shade50.withValues(
                        alpha: 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${transactionGroup.date.month}/${transactionGroup.date.year}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    color: isDark
                        ? Colors.grey.shade900.withValues(
                      alpha: 0.5,
                    )
                        : Colors.white54,
                    child: ListView.separated(
                      physics:
                      NeverScrollableScrollPhysics(),
                      separatorBuilder: (context, idx) {
                        return Divider(
                          height: 1,
                          thickness: 0.5,
                          color: isDark
                              ? Colors.grey.shade900
                              : Colors.grey.shade900
                              .withValues(alpha: 0.2),
                        );
                      },
                      shrinkWrap: true,
                      itemCount: transactionGroup.transactionItems.length,
                      itemBuilder: (context, idx) {
                        final transaction = transactionGroup.transactionItems[idx];
                        return ListTile(
                          contentPadding:
                          EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          title: Text(
                            transaction.type == 'DEPOSIT' ? 'Nạp xu vào ví' : "Mua sản phẩm",
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                          subtitle: Text(
                            formatDateType1(transaction.paidAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                          trailing: Text(
                            transaction.type == 'DEPOSIT' ? '+ ${transaction.amount.toVND()}' : '- ${transaction.amount.toVND()}',
                            style: TextStyle(
                              fontSize: 12,
                              color: transaction.type == 'DEPOSIT'
                                  ? (isDark ? const Color(0xFF10B981) : const Color(0xFF059669))
                                  : (isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626)),
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          leading: Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade400
                                    .withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                Icons
                                    .monetization_on_outlined,
                                size: 20,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
