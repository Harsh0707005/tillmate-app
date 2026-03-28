/*
  Author Name: Harsh Master
  File Name: pos_inline_search
  Description: Inline product search with autocomplete dropdown overlay for POS screen.
               Matches web POS behavior - type to search, dropdown results, auto-add on single result.
*/

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class POSInlineSearch extends StatefulWidget {
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final Function(Map<String, dynamic>) onProductSelected;
  /// When the user submits the field (e.g. Enter / barcode scanner), look up product by code and add to cart.
  /// This allows hardware barcode scanners to work when the search field (keyboard) is focused.
  final Function(String)? onCodeSubmitted;
  final bool isDark;
  final double height;

  const POSInlineSearch({
    Key? key,
    required this.serverUrl,
    required this.token,
    required this.setupToken,
    required this.onProductSelected,
    this.onCodeSubmitted,
    this.isDark = false,
    this.height = 32,
  }) : super(key: key);

  @override
  State<POSInlineSearch> createState() => _POSInlineSearchState();
}

class _POSInlineSearchState extends State<POSInlineSearch> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;
  Timer? _debounce;
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      // Delay removal so tap on overlay item can register
      Future.delayed(const Duration(milliseconds: 200), () {
        if (!_focusNode.hasFocus) {
          _removeOverlay();
        }
      });
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();

    if (query.trim().length < 2) {
      _removeOverlay();
      setState(() {
        _results = [];
        _hasSearched = false;
      });
      return;
    }

    _debounce = Timer(const Duration(seconds: 1), () {
      _searchProducts(query.trim());
    });
  }

  Future<void> _searchProducts(String query) async {
    if (widget.serverUrl == null || widget.token == null || widget.setupToken == null) return;

    setState(() {
      _isLoading = true;
    });
    _showOverlay();

    try {
      final uri = Uri.parse('${widget.serverUrl}/products/search').replace(
        queryParameters: {
          'token': widget.setupToken ?? '',
          'query': query,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = List<Map<String, dynamic>>.from(data['data'] ?? []);

        setState(() {
          _results = products;
          _isLoading = false;
          _hasSearched = true;
        });

        // Auto-add if only one result
        if (products.length == 1) {
          _selectProduct(products[0]);
          return;
        }

        _showOverlay();
      } else {
        setState(() {
          _results = [];
          _isLoading = false;
          _hasSearched = true;
        });
        _showOverlay();
      }
    } catch (e) {
      debugPrint('Error searching products: $e');
      if (!mounted) return;
      setState(() {
        _results = [];
        _isLoading = false;
        _hasSearched = true;
      });
      _showOverlay();
    }
  }

  void _selectProduct(Map<String, dynamic> product) {
    widget.onProductSelected(product);
    _controller.clear();
    _removeOverlay();
    setState(() {
      _results = [];
      _hasSearched = false;
    });
    // Keep focus so user can keep scanning/typing
  }

  void _onSubmitted(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;

    // When barcode/code callback is provided (e.g. from POS), treat submit as barcode scan so scanner works with keyboard open
    if (widget.onCodeSubmitted != null) {
      widget.onCodeSubmitted!(trimmed);
      _controller.clear();
      _removeOverlay();
      setState(() {
        _results = [];
        _hasSearched = false;
      });
      return;
    }

    // Fallback: select first result if available
    if (_results.isNotEmpty) {
      _selectProduct(_results.first);
    }
  }

  void _showOverlay() {
    _removeOverlay();

    if (!_hasSearched && !_isLoading) return;

    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 4),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            color: widget.isDark ? AppColors.greyscaleColor[800] : Colors.white,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 300),
              decoration: BoxDecoration(
                border: Border.all(
                  color: widget.isDark
                      ? AppColors.greyscaleColor[600]!
                      : AppColors.greyscaleColor[200]!,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _buildOverlayContent(context),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildOverlayContent(BuildContext overlayContext) {
    final loc = AppLocalizations.of(overlayContext);
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_hasSearched && _results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            loc.posNoProductsFound,
            style: TextStyle(
              color: AppColors.greyscaleColor[400],
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: _results.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: widget.isDark
            ? AppColors.greyscaleColor[700]
            : AppColors.greyscaleColor[100],
      ),
      itemBuilder: (context, index) {
        final product = _results[index];
        return _buildResultItem(context, product);
      },
    );
  }

  Widget _buildResultItem(BuildContext context, Map<String, dynamic> product) {
    final loc = AppLocalizations.of(context);
    return InkWell(
      onTap: () => _selectProduct(product),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: product['image'] != null
                  ? CachedNetworkImage(
                      imageUrl: product['image'],
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        width: 40,
                        height: 40,
                        color: AppColors.greyscaleColor[200],
                      ),
                      errorWidget: (_, __, ___) => Container(
                        width: 40,
                        height: 40,
                        color: AppColors.greyscaleColor[200],
                        child: Icon(
                          Icons.image_not_supported,
                          size: 18,
                          color: AppColors.greyscaleColor[400],
                        ),
                      ),
                    )
                  : Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.greyscaleColor[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        Icons.inventory_2,
                        size: 18,
                        color: AppColors.greyscaleColor[400],
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? '',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: widget.isDark ? Colors.white : AppColors.greyscaleColor[900],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.posProductCode(product['code'] ?? ''),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.greyscaleColor[500],
                    ),
                  ),
                ],
              ),
            ),
            // Price
            Text(
              '\$${product['price'] ?? '0.00'}',
              style: TextStyle(
                fontFamily: 'Geist',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: widget.isDark ? Colors.white : AppColors.greyscaleColor[900],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return CompositedTransformTarget(
      link: _layerLink,
      child: Container(
        height: widget.height,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: widget.isDark ? AppColors.greyscaleColor[700] : Colors.white,
          border: Border.all(
            color: widget.isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: const Color(0x16191924).withOpacity(0.03),
              offset: const Offset(0, 1),
              blurRadius: 1.5,
              spreadRadius: 0.1,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              size: 16,
              color: AppColors.greyscaleColor[400],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _onSearchChanged,
                onSubmitted: _onSubmitted,
                style: TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: widget.isDark ? Colors.white : AppColors.greyscaleColor[900],
                  letterSpacing: -0.14,
                ),
                decoration: InputDecoration(
                  hintText: loc.posSearchByNameOrCode,
                  hintStyle: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyscaleColor[400],
                    letterSpacing: -0.14,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (_controller.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _controller.clear();
                  _removeOverlay();
                  setState(() {
                    _results = [];
                    _hasSearched = false;
                  });
                },
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.greyscaleColor[400],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
