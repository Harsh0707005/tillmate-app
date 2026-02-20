/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: short_payment
*/

import 'package:tillmate/models/mappable.dart';

class ShortPayment implements Mappable {
  final int id;
  final String date;
  final String referenceNo;
  final String amount;
  final String paidBy;

  ShortPayment({
    required this.id,
    required this.date,
    required this.referenceNo,
    required this.paidBy,
    required this.amount,
  });

  factory ShortPayment.fromJson(Map json) {
    return ShortPayment(
      id: int.tryParse(json['id'].toString()) ?? 0,
      date: json['date'] ?? "N/A",
      referenceNo: json['reference_no'] ?? "N/A",
      paidBy: json['paid_by'] ?? "N/A",
      amount: json['amount'] ?? "N/A",
    );
  }

  @override
  Mappable fromJson(Map<String, dynamic> json) => ShortPayment.fromJson(json);

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'reference_no': referenceNo,
      'paid_by': paidBy,
      'amount': amount,
    };
  }

  @override
  Map<String, dynamic> toFormData() {
    return {};
  }
}
