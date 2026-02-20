/*
  Author Name: Harsh Master
  File Name: product_search_delegate
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';

class ProductSearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  final String serverUrl;
  final String? token;
  final String? setupToken;
  final Function(Map<String, dynamic>) onProductSelected;

  ProductSearchDelegate({
    required this.serverUrl,
    required this.token,
    required this.setupToken,
    required this.onProductSelected,
  });

  @override
  String get searchFieldLabel => 'Search products...';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        // Safely close the search dialog
        try {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop(null);
          }
        } catch (e) {
          debugPrint('Search delegate back button error (safe to ignore): $e');
        }
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    
    if (query.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: AppColors.greyscaleColor[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Search for products by name or code',
              style: TextStyle(
                color: AppColors.greyscaleColor[400],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _searchProducts(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: AppColors.greyscaleColor[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No products found',
                  style: TextStyle(
                    color: AppColors.greyscaleColor[400],
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        // Note: Auto-close for single product removed to prevent navigation crashes
        // Users can tap the product to select it
        
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              leading: product['image'] != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: product['image'],
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 50,
                          height: 50,
                          color: AppColors.greyscaleColor[200],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 50,
                          height: 50,
                          color: AppColors.greyscaleColor[200],
                          child: Icon(
                            Icons.image_not_supported,
                            color: AppColors.greyscaleColor[400],
                          ),
                        ),
                      ),
                    )
                  : Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.greyscaleColor[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.inventory_2,
                        color: AppColors.greyscaleColor[400],
                      ),
                    ),
              title: Text(
                product['name'],
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Code: ${product['code']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.greyscaleColor[600],
                    ),
                  ),
                  Text(
                    'Stock: ${product['qty']} | ₹${product['price']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: product['stock_status'] == 'in_stock'
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ],
              ),
              trailing: Icon(
                Icons.add_shopping_cart,
                color: AppColors.greyscaleColor[600],
              ),
              onTap: () {
                // Add product to the form
                onProductSelected(product);
                
                // Safely close the search dialog
                try {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop(product);
                  }
                } catch (e) {
                  // If navigation fails, just ignore - product is already added
                  debugPrint('Search delegate close error (safe to ignore): $e');
                }
              },
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _searchProducts(String query) async {
    try {
      final uri = Uri.parse('$serverUrl/products/search').replace(
        queryParameters: {
          'token': setupToken ?? '',
          'query': query,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      }

      return [];
    } catch (e) {
      debugPrint('Error searching products: $e');
      return [];
    }
  }
}
