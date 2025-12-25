import 'package:laptrinhdidong/model/voucher/image_voucher.dart';

class VoucherModel {
  final String voucherId;
  final String name;
  final int discountPercent;
  final int quantity;
  final bool isActive;
  final DateTime expiresAt;
  final String voucherCode;
  VoucherModel({
    required this.voucherId,
    required this.name,
    required this.quantity,
    required this.discountPercent,
    required this.expiresAt,
    required this.isActive,
    required this.voucherCode
  });

  factory VoucherModel.fromMap(Map<String, dynamic> map) {
    return VoucherModel(
      voucherId: map['_id'],
      name: map['name'] ?? 'none',
      quantity: map['quantity'] ?? 0,
      discountPercent: map['discountPercent'] ?? 0,
      expiresAt: map['expiresAt'] != null ? DateTime.parse(map['expiresAt']) : DateTime.now() ,
      isActive: map['isActive'] ?? false,
      voucherCode: map['voucherCode']
    );
  }

  VoucherModel copyWith({
    String? name,
    ImageVoucher? image,
    String? type,
    int? quantity,
    int? activeCondition,
    int? discountPercent,
    DateTime? expiresAt,
    bool? isActive,
    String? voucherId,
    String? voucherCode
  }) {
    return VoucherModel(
      voucherId: voucherId ?? this.voucherId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      discountPercent: discountPercent ?? this.discountPercent,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      voucherCode: voucherCode ?? this.voucherCode
    );
  }
}
