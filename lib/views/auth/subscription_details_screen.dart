import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../api/payment_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import 'edit_profile_sheet.dart';
import 'upgrade_plan_screen.dart';

class SubscriptionDetailsScreen extends StatelessWidget {
  const SubscriptionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;
    final user = auth.currentUser;

    final int daysLeft = (user?.daysRemaining ?? 30).clamp(0, 365);
    final bool isTrial = user?.isTrial ?? false;
    final bool isExpired = user?.isSubscriptionExpired ?? false;
    final bool isExpiringSoon = user?.isExpiringSoon ?? false;
    final double totalCycleDays = isTrial ? 3.0 : 30.0;
    final double progress = (daysLeft / totalCycleDays).clamp(0.0, 1.0);

    final String statusLabel = isExpired
        ? (isTa ? 'முடிவடைந்தது' : 'Expired')
        : (isTrial
            ? (isTa ? 'இலவச சோதனை' : 'Free Trial')
            : (isExpiringSoon
                ? (isTa ? 'விரைவில் முடியும்' : 'Expiring Soon')
                : (isTa ? 'செயலில் உள்ளது' : 'Active')));

    final Color statusColor = isExpired
        ? AppColors.danger
        : (isExpiringSoon ? const Color(0xFFD97706) : const Color(0xFF16A34A));

    final Color statusBg = isExpired
        ? const Color(0xFFFFE4E6)
        : (isExpiringSoon ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7));

    final String paidAmountStr =
        (user?.paymentAmount ?? user?.planAmount ?? PaymentConfig.monthlyPlanPrice)
            .toStringAsFixed(0);
    final String paymentRef = (user?.paymentUtr != null && user!.paymentUtr!.trim().isNotEmpty)
        ? user.paymentUtr!.trim()
        : '-';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 36, isTamil: isTa),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.navSubscription(isTa),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: ExpenseBackground(
        showFloatingElements: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            // Hero Subscription Status Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isExpired
                    ? const LinearGradient(
                        colors: [Color(0xFFE11D48), Color(0xFFF97316)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : AppColors.heroCardGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (isExpired ? AppColors.danger : AppColors.primary)
                        .withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.workspace_premium_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isTrial
                                  ? (isTa ? '3 நாள் இலவச சோதனை' : '3-DAY FREE TRIAL')
                                  : (isTa ? 'மாதாந்திர திட்டம்' : 'MONTHLY PLAN'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTrial
                                ? (isTa ? 'இலவசம்' : 'FREE')
                                : '₹${PaymentConfig.amountLabel}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isTrial
                                ? (isTa
                                    ? 'சோதனைக்கு பின் ₹${PaymentConfig.amountLabel}/மாதம்'
                                    : 'Then ₹${PaymentConfig.amountLabel}/month after trial')
                                : (isTa
                                    ? 'மாதத்திற்கு • 1 மாத அணுகல்'
                                    : 'per month • 1 Month Access'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$daysLeft',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isTa ? 'நாட்கள் மீதம்' : 'Days Left',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: isExpired ? 0.0 : progress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${isTa ? "தொடக்கம்" : "Start"}: ${user?.subscriptionStart ?? "-"}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${isTa ? "முடிவு" : "Valid Till"}: ${user?.subscriptionEnd ?? "-"}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Plan & Account Details Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isTa ? 'கணக்கு & திட்ட விவரங்கள்' : 'PLAN & ACCOUNT DETAILS',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    letterSpacing: 0.8,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => showEditProfileSheet(context),
                  icon: const Icon(Icons.edit_outlined, size: 15, color: AppColors.primary),
                  label: Text(
                    isTa ? 'விவரம் மாற்று' : 'Edit Profile',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    icon: Icons.person_outline_rounded,
                    label: isTa ? 'வாடிக்கையாளர் பெயர்' : 'Customer Name',
                    value: (user?.hasValidName == true)
                        ? user!.name
                        : (isTa ? 'இன்னும் நிரப்பப்படவில்லை' : 'Not updated yet'),
                    valueColor: (user?.hasValidName == true)
                        ? null
                        : const Color(0xFFD97706),
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 20),
                  _buildDetailRow(
                    icon: Icons.email_outlined,
                    label: AppStrings.emailLabel(isTa),
                    value: (user?.hasValidEmail == true)
                        ? user!.email
                        : (isTa ? 'இன்னும் நிரப்பப்படவில்லை' : 'Not updated yet'),
                    valueColor: (user?.hasValidEmail == true)
                        ? null
                        : const Color(0xFFD97706),
                  ),
                  if (user?.phone != null && user!.phone!.trim().isNotEmpty) ...[
                    const Divider(color: Color(0xFFF3F0FC), height: 20),
                    _buildDetailRow(
                      icon: Icons.phone_android_rounded,
                      label: AppStrings.phoneLabel(isTa),
                      value: user.phone!.trim(),
                    ),
                  ],
                  if (user?.businessName != null &&
                      user!.businessName!.trim().isNotEmpty) ...[
                    const Divider(color: Color(0xFFF3F0FC), height: 20),
                    _buildDetailRow(
                      icon: Icons.storefront_outlined,
                      label: isTa ? 'வணிகம் / கடை பெயர்' : 'Business / Shop',
                      value: user.businessName!.trim(),
                    ),
                  ],
                  const Divider(color: Color(0xFFF3F0FC), height: 20),
                  _buildDetailRow(
                    icon: Icons.card_membership_rounded,
                    label: isTa ? 'தற்போதைய திட்டம்' : 'Current Plan',
                    value: PaymentConfig.planName,
                    valueColor: AppColors.primary,
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 20),
                  _buildDetailRow(
                    icon: Icons.calendar_month_rounded,
                    label: isTa ? 'செல்லுபடி காலம்' : 'Validity Period',
                    value:
                        '${user?.subscriptionStart ?? "-"}  →  ${user?.subscriptionEnd ?? "-"}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Latest Payment Details Section
            Text(
              isTa ? 'கடைசி கட்டண விவரம்' : 'LATEST PAYMENT DETAILS',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    icon: Icons.currency_rupee_rounded,
                    label: isTa ? 'செலுத்திய தொகை' : 'Amount Paid',
                    value: '₹$paidAmountStr',
                    valueColor: const Color(0xFF16A34A),
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 20),
                  _buildDetailRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: isTa ? 'கட்டண முறை' : 'Payment Gateway',
                    value: (user?.paymentApp != null &&
                            user!.paymentApp!.trim().isNotEmpty)
                        ? user.paymentApp!.trim()
                        : 'Razorpay',
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 20),
                  _buildDetailRow(
                    icon: Icons.receipt_long_rounded,
                    label: isTa ? 'கட்டண எண் (Payment ID)' : 'Payment ID / Ref',
                    value: paymentRef,
                    trailing: paymentRef != '-'
                        ? InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: paymentRef));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isTa
                                        ? 'Payment ID நகலெடுக்கப்பட்டது'
                                        : 'Payment ID copied',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const Divider(color: Color(0xFFF3F0FC), height: 20),
                  _buildDetailRow(
                    icon: Icons.schedule_rounded,
                    label: isTa ? 'கட்டண தேதி' : 'Payment Date',
                    value: user?.paymentDate ?? user?.subscriptionStart ?? '-',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Renew / Upgrade CTA Button
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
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
                icon: const Icon(
                  Icons.rocket_launch_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                label: Text(
                  isTa
                      ? 'திட்டத்தை புதுப்பிக்க / Upgrade (₹${PaymentConfig.amountLabel}/மாதம்)'
                      : 'Renew / Upgrade Plan (₹${PaymentConfig.amountLabel}/mo)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F0FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: valueColor ?? AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
