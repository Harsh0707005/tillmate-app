/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: user
*/

import 'package:tillmate/models/mappable.dart';

class User implements Mappable {
  final int id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? companyName;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.companyName,
    this.phoneNumber,
  });

  factory User.fromJson(Map json) {
    return User(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? "N/A",
      companyName: json['company_name'] ?? "N/A",
      email: json['email'],
      phoneNumber: json['phone'],
    );
  }

  @override
  Mappable fromJson(Map<String, dynamic> json) => User.fromJson(json);

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'company_name': companyName,
      'email': email,
      'phone': phoneNumber,
    };
  }

  @override
  Map<String, dynamic> toFormData() {
    return {
      'id': id,
      'name': name,
      'company_name': companyName,
      'email': email,
      'phone': phoneNumber,
    };
  }
}
