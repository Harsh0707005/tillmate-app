/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: role
*/

import 'package:tillmate/models/mappable.dart';

class Role implements Mappable {
  final int id;
  final String name;
  final String? description;
  final int warehouseRequired;
  final int billerRequired;
  final int customerDetailsRequired;

  Role({
    required this.id,
    required this.name,
    this.description,
    this.warehouseRequired = 0,
    this.billerRequired = 0,
    this.customerDetailsRequired = 0,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? "N/A",
      description: json['description'],
      warehouseRequired:
          int.tryParse(json['warehouse_required'].toString()) ?? 0,
      billerRequired: int.tryParse(json['biller_required'].toString()) ?? 0,
      customerDetailsRequired:
          int.tryParse(json['customer_details_required'].toString()) ?? 0,
    );
  }

  @override
  Mappable fromJson(Map<String, dynamic> json) => Role.fromJson(json);

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'warehouse_required': warehouseRequired,
      'biller_required': billerRequired,
      'customer_details_required': customerDetailsRequired,
    };
  }

  @override
  Map<String, dynamic> toFormData() {
    return {
      'name': name,
      'description': description,
      'warehouse_required': warehouseRequired,
      'biller_required': billerRequired,
      'customer_details_required': customerDetailsRequired,
    };
  }
}
