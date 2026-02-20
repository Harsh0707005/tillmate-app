/*
  Author Name: Harsh Master
  File Name: barcode_scanner_popup
  Description: Compact popup dialog with inline camera strip for barcode scanning.
*/

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';

class BarcodeScannerPopup extends StatefulWidget {
  final Function(String)? onBarcodeDetected;
  final bool isLoading;

  const BarcodeScannerPopup({
    super.key,
    this.onBarcodeDetected,
    this.isLoading = false,
  });

  @override
  State<BarcodeScannerPopup> createState() => _BarcodeScannerPopupState();
}

class _BarcodeScannerPopupState extends State<BarcodeScannerPopup>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _hasScanned = false;
  late AnimationController _animController;
  late Animation<double> _scanLineAnimation;
  Orientation? _lastOrientation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    // After 1s, simulate flip button so front camera starts (no dependency on back camera)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) _controller.switchCamera();
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentOrientation = MediaQuery.of(context).orientation;

    // If orientation changed, restart the camera
    if (_lastOrientation != null && _lastOrientation != currentOrientation) {
      _restartCamera();
    }
    _lastOrientation = currentOrientation;
  }

  Future<void> _restartCamera() async {
    try {
      await _controller.stop();
      await Future.delayed(const Duration(milliseconds: 100));
      await _controller.start();
    } catch (e) {
      debugPrint('Error restarting camera: $e');
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    // Don't scan if already scanning or processing a barcode
    if (_hasScanned || widget.isLoading) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    _hasScanned = true;

    // Call the callback if provided, otherwise close dialog (for backward compatibility)
    if (widget.onBarcodeDetected != null) {
      widget.onBarcodeDetected!(barcode.rawValue!);
      // Reset the flag after 2 seconds to prevent misscanning
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _hasScanned = false);
        }
      });
    } else {
      // Original behavior: close dialog
      Navigator.pop(context, barcode.rawValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final cameraHeight = isLandscape ? 180.0 : 200.0;

    return Dialog(
      alignment: Alignment.topLeft,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.fromLTRB(16, 80, 0, 16),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isLandscape ? 450 : 320,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 4, 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.qr_code_scanner,
                        size: 22,
                        color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Scan Barcode',
                        style: TextStyle(
                          fontFamily: 'Geist',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : AppColors.greyscaleColor[900],
                        ),
                      ),
                      const Spacer(),
                      // Camera switch (front/rear)
                      IconButton(
                        icon: Icon(
                          Icons.flip_camera_android,
                          color: AppColors.greyscaleColor[400],
                          size: 22,
                        ),
                        tooltip: 'Flip camera',
                        onPressed: () => _controller.switchCamera(),
                      ),
                      // Flash toggle
                      ValueListenableBuilder<MobileScannerState>(
                        valueListenable: _controller,
                        builder: (context, state, child) {
                          final torchOn = state.torchState == TorchState.on;
                          return IconButton(
                            icon: Icon(
                              torchOn ? Icons.flash_on : Icons.flash_off,
                              color: torchOn
                                  ? Colors.amber
                                  : AppColors.greyscaleColor[400],
                              size: 22,
                            ),
                            onPressed: () => _controller.toggleTorch(),
                          );
                        },
                      ),
                      // Close button
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          color: AppColors.greyscaleColor[400],
                          size: 22,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                // Camera strip
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: cameraHeight,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          // Camera preview with landscape rotation correction
                          SizedBox.expand(
                            child: ValueListenableBuilder<MobileScannerState>(
                              valueListenable: _controller,
                              builder: (context, state, child) {
                                final camSize = state.size;
                                // Check if camera feed is portrait while device is landscape
                                final feedIsPortrait = camSize.height > camSize.width;
                                final needsRotation = isLandscape && feedIsPortrait;

                                Widget scanner = child!;
                                if (needsRotation) {
                                  scanner = LayoutBuilder(
                                    builder: (context, constraints) {
                                      // After rotating 90°, the width and height swap.
                                      // Scale up so the rotated feed covers the container.
                                      final scaleX = constraints.maxWidth / constraints.maxHeight;
                                      final scaleY = constraints.maxHeight / constraints.maxWidth;
                                      final scale = scaleX > scaleY ? scaleX : scaleY;
                                      return Transform.scale(
                                        scale: scale,
                                        child: Transform.rotate(
                                          angle: -1.5708, // -90° in radians (π/2)
                                          child: child,
                                        ),
                                      );
                                    },
                                  );
                                }
                                return scanner;
                              },
                              child: MobileScanner(
                                controller: _controller,
                                onDetect: _onDetect,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          // Scanning overlay with corner markers
                          _ScanOverlay(animation: _scanLineAnimation),
                        ],
                      ),
                    ),
                  ),
                ),

                // Hint text
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Point camera at a barcode',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 13,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                ),
              ],
            ),
            // Loading overlay
            if (widget.isLoading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDark ? Colors.white : AppColors.greyscaleColor[900]!,
                            ),
                            strokeWidth: 3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Finding product...',
                          style: TextStyle(
                            fontFamily: 'Geist',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                          ),
                        ),
                      ],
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

/// Overlay with corner markers and animated scan line
class _ScanOverlay extends StatelessWidget {
  final Animation<double> animation;

  const _ScanOverlay({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _ScanOverlayPainter(scanLineProgress: animation.value),
        );
      },
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  final double scanLineProgress;

  _ScanOverlayPainter({required this.scanLineProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final cornerLength = size.width * 0.08;
    const cornerWidth = 3.0;
    const cornerColor = Color(0xFF2D71F8);

    final cornerPaint = Paint()
      ..color = cornerColor
      ..strokeWidth = cornerWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Top-left corner
    canvas.drawLine(Offset(0, 0), Offset(cornerLength, 0), cornerPaint);
    canvas.drawLine(Offset(0, 0), Offset(0, cornerLength), cornerPaint);

    // Top-right corner
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cornerLength, 0), cornerPaint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), cornerPaint);

    // Bottom-left corner
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), cornerPaint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cornerLength), cornerPaint);

    // Bottom-right corner
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - cornerLength, size.height), cornerPaint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - cornerLength), cornerPaint);

    // Scanning line
    final lineY = size.height * scanLineProgress;
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          cornerColor.withOpacity(0),
          cornerColor.withOpacity(0.8),
          cornerColor.withOpacity(0),
        ],
      ).createShader(Rect.fromLTWH(0, lineY, size.width, 2));
    canvas.drawRect(Rect.fromLTWH(0, lineY, size.width, 2), linePaint);
  }

  @override
  bool shouldRepaint(covariant _ScanOverlayPainter oldDelegate) =>
      oldDelegate.scanLineProgress != scanLineProgress;
}
