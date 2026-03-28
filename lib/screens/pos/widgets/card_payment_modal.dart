/*
  Author Name: Harsh Master
  File Name: card_payment_modal
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class CardPaymentModal extends StatefulWidget {
  final double grandTotal;
  final bool powertranzConfigured;
  /// Called with (paymentType, note).
  /// paymentType: 'qr' | 'terminal'
  /// note: optional offline terminal note
  final Function(String paymentType, String? note) onPaymentComplete;

  const CardPaymentModal({
    super.key,
    required this.grandTotal,
    this.powertranzConfigured = true,
    required this.onPaymentComplete,
  });

  @override
  State<CardPaymentModal> createState() => _CardPaymentModalState();
}

class _CardPaymentModalState extends State<CardPaymentModal> {
  bool _showOfflineNotes = false;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final mq = MediaQuery.of(context);
    final availableHeight = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.75).clamp(320.0, 600.0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 420, maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _showOfflineNotes
              ? _OfflineNotesScreen(
                  key: const ValueKey('notes'),
                  grandTotal: widget.grandTotal,
                  noteController: _noteController,
                  isDark: isDark,
                  themeColor: themeColor,
                  onBack: () => setState(() => _showOfflineNotes = false),
                  onConfirm: () => widget.onPaymentComplete(
                    'terminal',
                    _noteController.text.trim().isNotEmpty
                        ? _noteController.text.trim()
                        : null,
                  ),
                )
              : _SelectionScreen(
                  key: const ValueKey('select'),
                  grandTotal: widget.grandTotal,
                  powertranzConfigured: widget.powertranzConfigured,
                  isDark: isDark,
                  themeColor: themeColor,
                  onQr: () => widget.onPaymentComplete('qr', null),
                  onOfflineTerminal: () =>
                      setState(() => _showOfflineNotes = true),
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Selection screen — two square cards side-by-side (matches web layout)
// ---------------------------------------------------------------------------

class _SelectionScreen extends StatelessWidget {
  final double grandTotal;
  final bool powertranzConfigured;
  final bool isDark;
  final dynamic themeColor;
  final VoidCallback onQr;
  final VoidCallback onOfflineTerminal;

  const _SelectionScreen({
    super.key,
    required this.grandTotal,
    required this.powertranzConfigured,
    required this.isDark,
    required this.themeColor,
    required this.onQr,
    required this.onOfflineTerminal,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding, AppSpacing.kDefaultPadding,
              AppSpacing.kDefaultPadding, AppSpacing.kDefaultPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.posCompletePaymentQrCard,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.close,
                  color: isDark
                      ? AppColors.greyscaleColor[300]
                      : AppColors.greyscaleColor[500],
                ),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // Two square option cards
        Padding(
          padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
          child: Row(
            children: [
              // QR card
              Expanded(
                child: _OptionCard(
                  icon: FontAwesomeIcons.qrcode,
                  label: loc.posQrShort,
                  isDark: isDark,
                  themeColor: themeColor,
                  enabled: powertranzConfigured,
                  disabledHint: loc.posPowertranzNotConfigured,
                  onTap: onQr,
                ),
              ),
              const SizedBox(width: 16),
              // Offline Terminal card
              Expanded(
                child: _OptionCard(
                  icon: FontAwesomeIcons.cashRegister,
                  label: loc.posOfflineTerminal,
                  isDark: isDark,
                  themeColor: themeColor,
                  onTap: onOfflineTerminal,
                ),
              ),
            ],
          ),
        ),

        // Grand Total footer
        Container(
          padding: EdgeInsets.only(
            left: AppSpacing.kDefaultPadding,
            right: AppSpacing.kDefaultPadding,
            top: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[50],
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.posGrandTotalAllCaps,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: AppColors.greyscaleColor[400],
                ),
              ),
              Text(
                '\$${grandTotal.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: themeColor?.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Square card button — matches web's 149px height payment-option-btn
class _OptionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final dynamic themeColor;
  final VoidCallback onTap;
  final bool enabled;
  final String? disabledHint;

  const _OptionCard({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.themeColor,
    required this.onTap,
    this.enabled = true,
    this.disabledHint,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.isDark
        ? AppColors.greyscaleColor[600]!
        : AppColors.greyscaleColor[200]!;
    final bg = widget.isDark ? AppColors.greyscaleColor[700]! : Colors.white;
    final hoverBg = widget.isDark
        ? AppColors.greyscaleColor[600]!
        : AppColors.greyscaleColor[50]!;
    final disabledColor = AppColors.greyscaleColor[300]!;

    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: widget.enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.enabled
          ? widget.onTap
          : () {
              if (widget.disabledHint != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(widget.disabledHint!),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 140,
        decoration: BoxDecoration(
          color: !widget.enabled
              ? (widget.isDark
                  ? AppColors.greyscaleColor[700]
                  : AppColors.greyscaleColor[50])
              : (_pressed ? hoverBg : bg),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              size: 32,
              color: !widget.enabled
                  ? disabledColor
                  : (widget.isDark
                      ? AppColors.greyscaleColor[200]
                      : AppColors.greyscaleColor[700]),
            ),
            const SizedBox(height: 10),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: !widget.enabled
                    ? disabledColor
                    : (widget.isDark ? Colors.white : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Offline terminal notes screen
// ---------------------------------------------------------------------------

class _OfflineNotesScreen extends StatelessWidget {
  final double grandTotal;
  final TextEditingController noteController;
  final bool isDark;
  final dynamic themeColor;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  const _OfflineNotesScreen({
    super.key,
    required this.grandTotal,
    required this.noteController,
    required this.isDark,
    required this.themeColor,
    required this.onBack,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header with back arrow
        Padding(
          padding: const EdgeInsets.fromLTRB(8, AppSpacing.kDefaultPadding,
              AppSpacing.kDefaultPadding, AppSpacing.kDefaultPadding),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(
                  Icons.arrow_back,
                  color: isDark
                      ? AppColors.greyscaleColor[300]
                      : AppColors.greyscaleColor[600],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                loc.posOfflineTerminal,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.close,
                  color: isDark
                      ? AppColors.greyscaleColor[300]
                      : AppColors.greyscaleColor[500],
                ),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        Padding(
          padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Grand total display
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.greyscaleColor[700]
                      : AppColors.greyscaleColor[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? AppColors.greyscaleColor[600]!
                        : AppColors.greyscaleColor[200]!,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      loc.posAmountToCharge,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.greyscaleColor[400],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${grandTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: themeColor?.shade600 ??
                            (isDark ? Colors.white : AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Notes field
              Row(
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 16,
                    color: AppColors.greyscaleColor[400],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    loc.posNotesLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteController,
                maxLines: 3,
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: loc.posOptionalReferenceOrNote,
                  hintStyle:
                      TextStyle(color: AppColors.greyscaleColor[400], fontSize: 14),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.greyscaleColor[700]
                      : AppColors.greyscaleColor[50],
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.greyscaleColor[600]!
                          : AppColors.greyscaleColor[200]!,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.greyscaleColor[600]!
                          : AppColors.greyscaleColor[200]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: themeColor?.shade400 ?? Colors.blue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Footer: Confirm button
        Container(
          padding: EdgeInsets.only(
            left: AppSpacing.kDefaultPadding,
            right: AppSpacing.kDefaultPadding,
            top: 16,
            bottom: MediaQuery.of(context).padding.bottom + 16,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[50],
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onConfirm,
              icon: const Icon(Icons.check, size: 18),
              label: Text(
                loc.posConfirmPayment,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor?.shade500 ?? const Color(0xFF2D71F8),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
