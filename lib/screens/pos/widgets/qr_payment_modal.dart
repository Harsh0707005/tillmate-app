/*
  Author Name: Harsh Master
  File Name: qr_payment_modal
  Description: QR payment modal - create Powertranz transaction, show QR, poll for completion
*/

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class QrPaymentModal extends StatefulWidget {
  final double grandTotal;
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final VoidCallback onPaymentComplete;
  final VoidCallback onCancel;

  const QrPaymentModal({
    super.key,
    required this.grandTotal,
    required this.serverUrl,
    required this.token,
    required this.setupToken,
    required this.onPaymentComplete,
    required this.onCancel,
  });

  @override
  State<QrPaymentModal> createState() => _QrPaymentModalState();
}

class _QrPaymentModalState extends State<QrPaymentModal> {
  static const int _qrTimeoutSeconds = 120;
  static const int _pollIntervalMs = 2000;

  String _orderId = '';
  String? _qrImageUrl;
  int _timeLeft = _qrTimeoutSeconds;
  Timer? _countdownTimer;
  Timer? _pollTimer;
  bool _isLoading = true;
  bool _isExpired = false;
  String? _errorMessage;
  bool _paymentCompleted = false;

  @override
  void initState() {
    super.initState();
    _generateNewOrderId();
    _startQrFlow();
  }

  void _generateNewOrderId() {
    _orderId = 'POS-${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Get base URL (without /api) for qr-cash.php
  String get _baseUrl {
    final url = widget.serverUrl ?? '';
    if (url.contains('/api')) {
      return url.replaceAll(RegExp(r'/api.*$'), '').replaceAll(RegExp(r'/$'), '');
    }
    return url.replaceAll(RegExp(r'/$'), '');
  }

  /// Extract subdomain from server URL (e.g. abc from https://abc.usetillmate.com)
  String get _subdomain {
    try {
      final uri = Uri.parse(widget.serverUrl ?? '');
      final host = uri.host;
      if (host.contains('.')) {
        final parts = host.split('.');
        if (parts.length >= 2) {
          return parts.first;
        }
      }
    } catch (_) {}
    return 'tillmatepos';
  }

  Future<void> _startQrFlow() async {
    setState(() {
      _isLoading = true;
      _isExpired = false;
      _errorMessage = null;
      _qrImageUrl = null;
    });

    try {
      final createUri = Uri.parse('${widget.serverUrl}/powertranz/create-transaction').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );

      final response = await http.post(
        createUri,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'order_id': _orderId,
          'amount': widget.grandTotal,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final qrUrl = '$_baseUrl/qr-cash.php?amount=${widget.grandTotal.toStringAsFixed(2)}&order_id=$_orderId&subdomain=$_subdomain';

          setState(() {
            _qrImageUrl = qrUrl;
            _isLoading = false;
            _timeLeft = _qrTimeoutSeconds;
          });

          _startCountdown();
          _startPolling();
        } else {
          throw Exception(data['message'] ?? 'Failed to create transaction');
        }
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to create QR transaction');
      }
    } catch (e) {
      debugPrint('QR flow error: $e');
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  /// Regenerate QR with a new order ID
  void _regenerateQr() {
    _stopPolling();
    _generateNewOrderId();
    _startQrFlow();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _timeLeft--;
        if (_timeLeft <= 0) {
          timer.cancel();
          _countdownTimer = null;
          _stopPolling();
          _isExpired = true;
        }
      });
    });
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(Duration(milliseconds: _pollIntervalMs), (timer) async {
      if (!mounted || _paymentCompleted || _isExpired) {
        timer.cancel();
        return;
      }

      try {
        final statusUri = Uri.parse(
          '${widget.serverUrl}/powertranz/transaction-status/$_orderId',
        );
        final uriWithToken = widget.setupToken != null && widget.setupToken!.isNotEmpty
            ? statusUri.replace(queryParameters: {'token': widget.setupToken!})
            : statusUri;

        final response = await http.get(
          uriWithToken,
          headers: {
            'Authorization': 'Bearer ${widget.token}',
            'Accept': 'application/json',
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final status = data['transaction']?['status'] ?? '';
          if (status == 'completed') {
            _paymentCompleted = true;
            timer.cancel();
            _pollTimer = null;
            _countdownTimer?.cancel();
            _countdownTimer = null;
            if (mounted) {
              widget.onPaymentComplete();
            }
          }
        }
      } catch (e) {
        debugPrint('Poll error: $e');
      }
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final mq = MediaQuery.of(context);
    final availableHeight = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.9).clamp(400.0, 900.0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.greyscaleColor[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Complete Payment - QR',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onCancel,
                    icon: Icon(Icons.close, color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500]),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Error state
                    if (_errorMessage != null) ...[
                      Icon(Icons.error_outline, size: 64, color: AppColors.roseColor[500]),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.roseColor[600], fontSize: 14),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: _regenerateQr,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ]
                    // Loading state
                    else if (_isLoading) ...[
                      const SizedBox(height: 48),
                      const CircularProgressIndicator(),
                      const SizedBox(height: 24),
                      Text(
                        'Generating QR Code...',
                        style: TextStyle(color: AppColors.greyscaleColor[500], fontSize: 14),
                      ),
                    ]
                    // Expired state
                    else if (_isExpired) ...[
                      Icon(Icons.timer_off_outlined, size: 64, color: AppColors.orangeColor[500]),
                      const SizedBox(height: 16),
                      Text(
                        'QR Code Expired',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The QR code has expired. Generate a new one to continue.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.greyscaleColor[500],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _regenerateQr,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Generate New QR Code'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor?.shade500 ?? const Color(0xFF2D71F8),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ]
                    // Active QR state
                    else ...[
                      Text(
                        'Waiting for Payment',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_qrImageUrl != null)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final size = (constraints.maxWidth - 48).clamp(180.0, 280.0);
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.greyscaleColor[200]!),
                              ),
                              child: Image.network(
                                _qrImageUrl!,
                                width: size,
                                height: size,
                                fit: BoxFit.contain,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return SizedBox(
                                    width: 220,
                                    height: 220,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress.expectedTotalBytes != null
                                            ? loadingProgress.cumulativeBytesLoaded /
                                                loadingProgress.expectedTotalBytes!
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 220,
                                    height: 220,
                                    color: AppColors.greyscaleColor[100],
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.qr_code_2, size: 80, color: AppColors.greyscaleColor[400]),
                                        const SizedBox(height: 8),
                                        Text(
                                          'QR unavailable',
                                          style: TextStyle(color: AppColors.greyscaleColor[500], fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Supported by ',
                            style: TextStyle(color: AppColors.greyscaleColor[500], fontSize: 14),
                          ),
                          Text(
                            'Powertranz',
                            style: TextStyle(
                              color: AppColors.greyscaleColor[600],
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Timer with color change when low
                      Text(
                        _formatTime(_timeLeft),
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w600,
                          color: _timeLeft <= 30
                              ? AppColors.roseColor[500]
                              : (themeColor?.shade500 ?? Colors.blue),
                        ),
                      ),
                      if (_timeLeft <= 30) ...[
                        const SizedBox(height: 8),
                        Text(
                          'QR code expiring soon',
                          style: TextStyle(
                            color: AppColors.roseColor[500],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        'Scan or share this QR Code to complete payment',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.greyscaleColor[500],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.only(
                left: AppSpacing.kDefaultPadding,
                right: AppSpacing.kDefaultPadding,
                top: 16,
                bottom: MediaQuery.of(context).padding.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'GRAND TOTAL',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                  Text(
                    '\$${widget.grandTotal.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: themeColor?.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.onCancel,
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Choose Other Methods'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
