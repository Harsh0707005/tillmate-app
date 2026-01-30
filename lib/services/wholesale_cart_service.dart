/*
  Author Name: Harsh Master
  File Name: wholesale_cart_service
*/

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WholesaleCartItem {
  final int productId;
  final String name;
  final double price;
  final String? image;
  int quantity;

  WholesaleCartItem({
    required this.productId,
    required this.name,
    required this.price,
    this.image,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'name': name,
      'price': price,
      'image': image,
      'quantity': quantity,
    };
  }

  factory WholesaleCartItem.fromJson(Map<String, dynamic> json) {
    return WholesaleCartItem(
      productId: json['product_id'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      image: json['image'],
      quantity: json['quantity'],
    );
  }

  double get total => price * quantity;
}

class WholesaleCartService {
  static final WholesaleCartService _instance = WholesaleCartService._internal();
  factory WholesaleCartService() => _instance;
  WholesaleCartService._internal();

  List<WholesaleCartItem> _items = [];
  final String _storageKey = 'wholesale_cart_items';

  List<WholesaleCartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount => _items.fold(0, (sum, item) => sum + item.total);

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartJson = prefs.getString(_storageKey);
    if (cartJson != null) {
      final List<dynamic> decoded = jsonDecode(cartJson);
      _items = decoded.map((item) => WholesaleCartItem.fromJson(item)).toList();
    }
  }

  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String cartJson = jsonEncode(_items.map((item) => item.toJson()).toList());
    await prefs.setString(_storageKey, cartJson);
  }

  Future<void> addToCart(Map<String, dynamic> product, {int quantity = 1}) async {
    final int productId = product['id'];
    final int existingIndex = _items.indexWhere((item) => item.productId == productId);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(WholesaleCartItem(
        productId: productId,
        name: product['name'],
        price: (product['price'] as num).toDouble(),
        image: product['image'],
        quantity: quantity,
      ));
    }
    await saveCart();
  }

  Future<void> removeFromCart(int productId) async {
    _items.removeWhere((item) => item.productId == productId);
    await saveCart();
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    final int index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      await saveCart();
    }
  }

  Future<void> clearCart() async {
    _items.clear();
    await saveCart();
  }
}
