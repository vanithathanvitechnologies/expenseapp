import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../api/payment_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import '../auth/edit_profile_sheet.dart';
import '../auth/login_screen.dart';
import '../auth/upgrade_plan_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showLegalDialog(
    BuildContext context, {
    required String title,
    required String body,
    required bool isTamil,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            body,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(isTamil ? 'மூடு' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider langProv) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final current = langProv.currentLanguage;
            final isTa = current == 'ta';
            return Padding(
              padding: const EdgeInsets.only(top: 20, left: 24, right: 24, bottom: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E1F5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isTa ? 'செயலி மொழி தேர்வு' : 'Language Option / மொழி தேர்வு',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isTa
                        ? 'உங்களுக்கு விருப்பமான செயலி மற்றும் குரல் பதிவு மொழியைத் தேர்ந்தெடுக்கவும்'
                        : 'Select your preferred app, voice input and category language',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),

                  // Option 1: English (Default)
                  InkWell(
                    onTap: () {
                      langProv.setLanguage('en');
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Language set to English (Default). Expenses & categories will be added in English.'),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: current == 'en' ? const Color(0xFFF3F0FF) : const Color(0xFFF9F8FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: current == 'en' ? AppColors.primary : AppColors.cardBorder,
                          width: current == 'en' ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: current == 'en' ? AppColors.primary : Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Text('🌐', style: TextStyle(fontSize: 18)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        isTa ? 'ஆங்கிலம் (English)' : 'English',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isTa ? 'இயல்புநிலை' : 'Default',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF16A34A),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  isTa
                                      ? 'ஆங்கிலத்தில் பேசலாம். வகைகள் & செலவுகள் ஆங்கிலத்தில் சேர்க்கப்படும்.'
                                      : 'Speak in English. Categories & expenses are added in English.',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (current == 'en')
                            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 24),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Option 2: Tamil
                  InkWell(
                    onTap: () {
                      langProv.setLanguage('ta');
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('மொழி தமிழுக்கு மாற்றப்பட்டது. செயலி முழுவதும் மற்றும் குரல் பதிவு தமிழில் இயங்கும்.'),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: current == 'ta' ? const Color(0xFFF3F0FF) : const Color(0xFFF9F8FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: current == 'ta' ? AppColors.primary : AppColors.cardBorder,
                          width: current == 'ta' ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: current == 'ta' ? AppColors.primary : Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Text('🇮🇳', style: TextStyle(fontSize: 18)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isTa ? 'தமிழ்' : 'தமிழ் (Tamil)',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'செயலி முழுவதும் தமிழில் மாறும். தமிழில் பேசினால் வகைகள் & செலவுகள் தமிழில் சேர்க்கப்படும்.',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (current == 'ta')
                            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final isTamil = langProv.isTamil;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 34, isTamil: isTamil),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.settingsTitle(isTamil),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.textPrimary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: ExpenseBackground(
        showFloatingElements: true,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // User Profile Pictorial Card with Custom Logo option
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C5CE7).withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => ThanvibizLogo.showChangeLogoModal(context, isTamil: isTamil),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 88,
                          height: 58,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5E1F5), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.18),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: ThanvibizLogo.buildLogoImage(
                                auth.currentUserLogo,
                                size: 42,
                                maxWidth: 76,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: const Icon(Icons.camera_alt_rounded, size: 11, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.displayUserName(auth.currentUser?.name, isTamil),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          (auth.currentUser?.hasValidEmail == true)
                              ? auth.currentUser!.email
                              : ((auth.currentUser?.phone?.isNotEmpty == true)
                                  ? '+91 ${auth.currentUser!.phone}'
                                  : 'Tap Edit Profile to add details'),
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                AppStrings.activeAccount(isTamil),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (auth.currentUser?.isTrial ?? false)
                                    ? const Color(0xFFFEF3C7)
                                    : const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                (auth.currentUser?.isTrial ?? false)
                                    ? (isTamil
                                        ? '3 நாள் சோதனை • ${auth.currentUser!.daysRemaining} நாட்கள்'
                                        : '3-Day Free Trial • ${auth.currentUser!.daysRemaining}d left')
                                    : (auth.currentUser?.subscriptionEnd != null
                                        ? '₹${PaymentConfig.amountLabel}/Mo • Valid till ${auth.currentUser!.subscriptionEnd}'
                                        : '₹${PaymentConfig.amountLabel}/Mo Plan'),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: (auth.currentUser?.isTrial ?? false)
                                      ? const Color(0xFFB45309)
                                      : AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // COMPLETE / UPDATE PROFILE DETAILS CARD
            InkWell(
              onTap: () => showEditProfileSheet(context),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: (auth.currentUser?.isProfileComplete ?? false)
                      ? Colors.white
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: (auth.currentUser?.isProfileComplete ?? false)
                        ? AppColors.cardBorder
                        : const Color(0xFFFDE68A),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: (auth.currentUser?.isProfileComplete ?? false)
                            ? const Color(0xFFEDE9FE)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.manage_accounts_rounded,
                        color: (auth.currentUser?.isProfileComplete ?? false)
                            ? AppColors.primary
                            : const Color(0xFFD97706),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.editProfileTitle(isTamil),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            (auth.currentUser?.isProfileComplete ?? false)
                                ? (isTamil
                                    ? 'பெயர், மின்னஞ்சல் & வணிக விவரங்களை மாற்ற தட்டவும்'
                                    : 'Tap to update your Name, Email or Business details')
                                : (isTamil
                                    ? 'முழு பெயர் & மின்னஞ்சல் இன்னும் நிரப்பப்படவில்லை — இப்போது சேர்க்கவும்'
                                    : 'Missing Name or Email — complete before subscription'),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: (auth.currentUser?.isProfileComplete ?? false)
                                  ? AppColors.textSecondary
                                  : const Color(0xFFB45309),
                              fontWeight: (auth.currentUser?.isProfileComplete ?? false)
                                  ? FontWeight.normal
                                  : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: (auth.currentUser?.isProfileComplete ?? false)
                            ? const Color(0xFFEDE9FE)
                            : const Color(0xFFD97706),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        (auth.currentUser?.isProfileComplete ?? false)
                            ? (isTamil ? 'மாற்று' : 'Edit')
                            : (isTamil ? 'நிரப்பு' : 'Fill'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: (auth.currentUser?.isProfileComplete ?? false)
                              ? AppColors.primary
                              : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // SUBSCRIPTION & UPGRADE PLAN CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.heroCardGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.currentUser?.planName ?? PaymentConfig.planName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          auth.currentUser?.subscriptionEnd != null
                              ? (isTamil
                                  ? '${auth.currentUser!.daysRemaining} நாட்கள் மீதம் • ${auth.currentUser!.subscriptionEnd} வரை'
                                  : '${auth.currentUser!.daysRemaining} day(s) left • Valid till ${auth.currentUser!.subscriptionEnd}')
                              : (isTamil
                                  ? '₹${PaymentConfig.amountLabel}/மாதம் • எப்போது வேண்டுமானாலும் Upgrade செய்யலாம்'
                                  : '₹${PaymentConfig.amountLabel}/month • Upgrade or extend anytime'),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UpgradePlanScreen(
                            isExpiredGate: false,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isTamil ? 'Upgrade' : 'Upgrade',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // SECURITY & PREFERENCES SECTION
            Text(
              AppStrings.securitySection(isTamil),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.8),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SwitchListTile(
                title: Text(
                  AppStrings.biometricTitle(isTamil),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                ),
                subtitle: Text(
                  AppStrings.biometricDesc(isTamil),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.fingerprint_rounded, color: AppColors.primary, size: 22),
                ),
                value: auth.biometricEnabled,
                activeThumbColor: AppColors.primary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                onChanged: (val) {
                  auth.toggleBiometric(val);
                },
              ),
            ),
            const SizedBox(height: 24),

            // GENERAL SETTINGS SECTION
            Text(
              AppStrings.generalPreferences(isTamil),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.8),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.currency_rupee_rounded, color: Color(0xFF16A34A), size: 20),
                    ),
                    title: Text(
                      AppStrings.defaultCurrency(isTamil),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      AppStrings.currencySubtitle(isTamil),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 1),

                  // Interactive Language Option Setting
                  ListTile(
                    onTap: () => _showLanguageDialog(context, langProv),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE7F3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.translate_rounded, color: AppColors.voicePink, size: 20),
                    ),
                    title: Text(
                      AppStrings.languageSettingTitle(isTamil),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      AppStrings.languageSettingSub(isTamil),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isTamil ? 'தமிழ்' : 'English',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 1),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.palette_outlined, color: AppColors.primary, size: 20),
                    ),
                    title: Text(
                      AppStrings.appTheme(isTamil),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      AppStrings.themeSubtitle(isTamil),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // LEGAL & PRIVACY SECTION (Play Store Compliance)
            Text(
              isTamil ? 'சட்ட & தனியுரிமை விவரங்கள்' : 'LEGAL & PRIVACY',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.8),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    onTap: () => _showLegalDialog(
                      context,
                      title: isTamil ? 'தனியுரிமைக் கொள்கை (Privacy Policy)' : 'Privacy Policy',
                      body: isTamil
                          ? 'Thanvibiz Expense Tracker உங்கள் செலவு, வருமானம் மற்றும் வகை தரவுகளை பாதுகாப்பான HTTPS இணைப்பு வழியாக MySQL தரவுத்தளத்தில் சேமிக்கிறது.\n\n• கைரேகை & முக அடையாள பூட்டு உங்கள் சாதனத்தில் மட்டுமே செயல்படும்.\n• குரல் பதிவு மைக் பொத்தானை அழுத்தும்போது மட்டுமே இயங்கும்.\n• உங்கள் தரவை மூன்றாம் தரப்பினருக்கு விற்பனை செய்ய மாட்டோம்.\n• கணக்கு மற்றும் தரவை நிரந்தரமாக நீக்க support@ttbilling.in என்ற மின்னஞ்சலுக்கு தொடர்பு கொள்ளவும்.'
                          : 'Thanvibiz Expense Tracker stores only the account, expense, income, and category entries you create over encrypted HTTPS connections.\n\n• Biometric unlock runs strictly on your device hardware; biometric data never leaves your phone.\n• Microphone access is used only when you tap the Voice Recorder button.\n• We never sell or share your financial data with advertisers.\n• To request permanent account and data deletion, email support@ttbilling.in from your registered email or mobile account.',
                      isTamil: isTamil,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.privacy_tip_outlined, color: Color(0xFF16A34A), size: 20),
                    ),
                    title: Text(
                      isTamil ? 'தனியுரிமைக் கொள்கை' : 'Privacy Policy',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      isTamil ? 'தரவு பாதுகாப்பு & கணக்கு நீக்க விவரங்கள்' : 'Data safety & account deletion info',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 1),
                  ListTile(
                    onTap: () => _showLegalDialog(
                      context,
                      title: isTamil ? 'விதிமுறைகள் (Terms & Conditions)' : 'Terms & Conditions',
                      body: isTamil
                          ? 'Thanvibiz Expense Tracker தனிநபர், பணியாளர் மற்றும் வணிக செலவு-வருமானங்களை கண்காணிக்கும் செயலியாகும்.\n\n• புதிய பயனர்களுக்கு 3 நாட்கள் இலவச சோதனை வழங்கப்படும்.\n• தொடர்ந்த முழு அணுகலுக்கு மாதாந்திர திட்டம் ₹200/மாதம்.\n• குரல் மூலம் பதிவான தொகை மற்றும் விவரங்களை சேமிக்கும் முன் சரிபார்ப்பது பயனரின் பொறுப்பாகும்.\n• ஆதரவுக்கு: support@ttbilling.in'
                          : 'Thanvibiz Expense Tracker is a personal, employee, and business expense & income record-keeping application.\n\n• Eligible new users receive a 3-Day Free Trial.\n• Continued full access is available via the Monthly Plan (₹200/month).\n• Please review voice-parsed amounts and categories before saving.\n• For support or billing inquiries, contact support@ttbilling.in.',
                      isTamil: isTamil,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.description_outlined, color: AppColors.primary, size: 20),
                    ),
                    title: Text(
                      isTamil ? 'விதிமுறைகள் & நிபந்தனைகள்' : 'Terms & Conditions',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      isTamil ? 'சந்தா & சேவை விதிமுறைகள்' : 'Subscription & service terms',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Logout Button
            OutlinedButton.icon(
              onPressed: () async {
                final nav = Navigator.of(context);
                await auth.logout();
                nav.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
              label: Text(
                AppStrings.logOut(isTamil),
                style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFECDD3)),
                backgroundColor: const Color(0xFFFFF1F2),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 28),

            // App Brand Info
            Center(
              child: ThanvibizLogo.horizontal(
                height: 36,
                isTamil: isTamil,
              ),
            ),
            const SizedBox(height: 8),
            if (!auth.hasCustomLogo)
              const Center(
                child: Text(
                  'v1.0.0 • Thanvibiz - Expense Tracker',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
