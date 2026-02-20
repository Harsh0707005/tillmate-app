/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: customer_group
*/

import 'package:tillmate/models/mappable.dart';

class CustomerGroup implements Mappable {
  final int id;
  final String name;
  final String percentage;

  CustomerGroup(
      {required this.id, required this.name, required this.percentage});

  factory CustomerGroup.fromJson(Map json) {
    return CustomerGroup(
      id: int.tryParse(json["id"].toString()) ?? 0,
      name: json["name"] ?? "N/A",
      percentage: json["percentage"] ?? "N/A",
    );
  }

  @override
  Mappable fromJson(Map<String, dynamic> json) => CustomerGroup.fromJson(json);

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'percentage': percentage,
    };
  }

  @override
  Map<String, dynamic> toFormData() {
    return {
      'name': name,
      'percentage': percentage,
    };
  }
}
