import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../utils/logo_picker.dart';

/// Reusable Brand Logo for Thanvibiz Expense
/// Uses the official "THANVIBIZ Expense" horizontal logo (`assets/images/thanvibiz_expense_logo.png`)
/// across the animated before-landing splash screen, login/register screens, and all screens inside the app.
class ThanvibizLogo extends StatelessWidget {
  static const String officialExpenseLogoAsset =
      'assets/images/thanvibiz_expense_tracker_logo.png';

  final double size;
  final bool showText;
  final bool isTamil;
  final bool animate;

  const ThanvibizLogo({
    super.key,
    this.size = 88,
    this.showText = true,
    this.isTamil = false,
    this.animate = true,
  });

  /// Horizontal banner variant used on after-login screens (Dashboard, Settings, etc.)
  const factory ThanvibizLogo.horizontal({
    Key? key,
    double height,
    bool isTamil,
    bool allowTapToChange,
  }) = _ThanvibizHorizontalLogo;

  /// Compact logo badge for AppBars and headers on all screens inside the app
  static Widget appBarBadge(
    BuildContext context, {
    double size = 32,
    bool isTamil = false,
    bool allowTapToChange = true,
  }) {
    final auth = context.watch<AuthProvider>();
    final customLogo = auth.currentUserLogo;
    final badge = buildLogoImage(
      customLogo,
      size: size,
      maxWidth: size * 3.1,
    );
    if (!allowTapToChange) return badge;
    return GestureDetector(
      onTap: () => showChangeLogoModal(context, isTamil: isTamil),
      child: badge,
    );
  }

  /// Renders either a custom user logo (base64 data URI or URL) or the official Thanvibiz Expense logo asset.
  static Widget buildLogoImage(
    String? customLogo, {
    required double size,
    double? maxWidth,
  }) {
    final effectiveWidth = maxWidth ?? (size * 3.1);
    if (customLogo != null && customLogo.trim().isNotEmpty) {
      final trimmed = customLogo.trim();
      if (trimmed.startsWith('data:image')) {
        try {
          final commaIndex = trimmed.indexOf(',');
          if (commaIndex != -1) {
            final Uint8List bytes =
                base64Decode(trimmed.substring(commaIndex + 1));
            return ConstrainedBox(
              constraints:
                  BoxConstraints(maxHeight: size, maxWidth: effectiveWidth),
              child: Image.memory(
                bytes,
                height: size,
                fit: BoxFit.contain,
                alignment: Alignment.centerLeft,
                errorBuilder: (_, __, ___) =>
                    _officialAssetImage(size, maxWidth: effectiveWidth),
              ),
            );
          }
        } catch (_) {}
      } else if (trimmed.startsWith('http://') ||
          trimmed.startsWith('https://')) {
        return ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: size, maxWidth: effectiveWidth),
          child: Image.network(
            trimmed,
            height: size,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
            errorBuilder: (_, __, ___) =>
                _officialAssetImage(size, maxWidth: effectiveWidth),
          ),
        );
      }
    }
    return _officialAssetImage(size, maxWidth: effectiveWidth);
  }

  static Widget _officialAssetImage(double size, {double? maxWidth}) {
    final effectiveWidth = maxWidth ?? (size * 3.1);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: size,
        maxWidth: effectiveWidth,
      ),
      child: Image.asset(
        officialExpenseLogoAsset,
        height: size,
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/images/thanvibiz_login_logo.png',
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  /// Modal Bottom Sheet allowing the user to upload/change or reset their after-login logo.
  static Future<void> showChangeLogoModal(
    BuildContext context, {
    bool isTamil = false,
  }) async {
    final auth = context.read<AuthProvider>();
    final urlController = TextEditingController(
      text: (auth.currentUserLogo != null &&
              auth.currentUserLogo!.startsWith('http'))
          ? auth.currentUserLogo!
          : '',
    );

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Consumer<AuthProvider>(
          builder: (context, authProv, _) {
            final hasCustom = authProv.hasCustomLogo;
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isTamil
                                      ? 'செயலி லோகோவை மாற்ற'
                                      : 'Change App Logo',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  isTamil
                                      ? 'உங்கள் லோகோ உள்நுழைவுக்குப் பிறகு அனைத்து பக்கங்களிலும் தோன்றும்'
                                      : 'Your custom logo will appear on all screens after login',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Current Logo Preview Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F7FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFDDD6FE)),
                        ),
                        child: Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: buildLogoImage(
                              authProv.currentUserLogo,
                              size: 64,
                              maxWidth: 230,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Upload Image File Button
                      ElevatedButton.icon(
                        onPressed: () async {
                          final dataUrl = await LogoPicker.pickLogoAsDataUrl();
                          if (dataUrl != null && dataUrl.isNotEmpty) {
                            await authProv.setCustomLogo(dataUrl);
                            if (sheetCtx.mounted) {
                              Navigator.pop(sheetCtx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isTamil
                                        ? 'உங்கள் புதிய லோகோ வெற்றிகரமாக மாற்றப்பட்டது!'
                                        : 'Your custom logo has been updated across all screens!',
                                  ),
                                  backgroundColor: AppColors.success,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(
                          Icons.upload_file_rounded,
                          color: Colors.white,
                        ),
                        label: Text(
                          isTamil
                              ? 'லோகோ படத்தைத் தேர்ந்தெடுக்க (Upload Image)'
                              : 'Choose / Upload Logo Image from Device',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Optional Image URL Input
                      TextField(
                        controller: urlController,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          labelText: isTamil
                              ? 'அல்லது லோகோ Image URL உள்ளிடவும்'
                              : 'Or Paste Logo Image URL (https://...)',
                          hintText: 'https://example.com/my-logo.png',
                          prefixIcon: const Icon(
                            Icons.link_rounded,
                            color: AppColors.primary,
                          ),
                          suffixIcon: TextButton(
                            onPressed: () async {
                              final url = urlController.text.trim();
                              if (url.isNotEmpty) {
                                await authProv.setCustomLogo(url);
                                if (sheetCtx.mounted) {
                                  Navigator.pop(sheetCtx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isTamil
                                            ? 'லோகோ வெற்றிகரமாக மாற்றப்பட்டது!'
                                            : 'Custom logo updated!',
                                      ),
                                      backgroundColor: AppColors.success,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            },
                            child: Text(
                              isTamil ? 'சேமி' : 'Apply',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),

                      if (hasCustom) ...[
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await authProv.resetCustomLogo();
                            if (sheetCtx.mounted) {
                              Navigator.pop(sheetCtx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isTamil
                                        ? 'இயல்புநிலை Thanvibiz Expense லோகோ மீண்டும் வைக்கப்பட்டது'
                                        : 'Restored default Thanvibiz Expense logo',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.restore_rounded,
                            color: AppColors.danger,
                          ),
                          label: Text(
                            isTamil
                                ? 'இயல்புநிலை Thanvibiz லோகோவுக்கு மாற்று'
                                : 'Reset to Default Thanvibiz Expense Logo',
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFECDD3)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoContent = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: size * 3.4,
            maxHeight: size * 1.35,
          ),
          child: Image.asset(
            officialExpenseLogoAsset,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/images/thanvibiz_login_logo.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 8),
          Text(
            AppStrings.appTagline(isTamil),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );

    if (!animate) return logoContent;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, val, child) {
        final opacity = val.clamp(0.0, 1.0);
        final scale = 0.85 + (0.15 * val);
        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        );
      },
      child: logoContent,
    );
  }
}

class _ThanvibizHorizontalLogo extends ThanvibizLogo {
  final double height;
  @override
  final bool isTamil;
  final bool allowTapToChange;

  const _ThanvibizHorizontalLogo({
    super.key,
    this.height = 46,
    this.isTamil = false,
    this.allowTapToChange = true,
  }) : super(size: height, showText: false, isTamil: isTamil);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final customLogo = auth.currentUserLogo;
    final hasCustom = auth.hasCustomLogo;

    final Widget content = ThanvibizLogo.buildLogoImage(
      hasCustom ? customLogo : null,
      size: hasCustom ? height * 1.2 : height * 1.08,
      maxWidth: height * 3.6,
    );

    if (!allowTapToChange) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => ThanvibizLogo.showChangeLogoModal(context, isTamil: isTamil),
      child: content,
    );
  }
}
