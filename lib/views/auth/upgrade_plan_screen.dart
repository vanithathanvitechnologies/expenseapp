import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../api/payment_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/razorpay_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import '../main_navigation_screen.dart';
import 'login_screen.dart';

class UpgradePlanScreen extends StatefulWidget {
  final bool isExpiredGate;
  final String? prefillEmail;

  const UpgradePlanScreen({
    super.key,
    this.isExpiredGate = false,
    this.prefillEmail,
  });

  @override
  State<UpgradePlanScreen> createState() => _UpgradePlanScreenState();
}

class _UpgradePlanScreenState extends State<UpgradePlanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _businessController = TextEditingController();
  final RazorpayCheckoutService _razorpayService = RazorpayCheckoutService();

  bool _processingPayment = false;
  bool _editingProfile = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser ?? auth.expiredOrPendingUser;

    _nameController.text =
        (user != null && user.hasValidName) ? user.name.trim() : '';
    _emailController.text = (widget.prefillEmail != null &&
            widget.prefillEmail!.trim().isNotEmpty &&
            !widget.prefillEmail!.trim().endsWith('@mobile.thanvibiz.local'))
        ? widget.prefillEmail!.trim()
        : ((user != null && user.hasValidEmail)
            ? user.email.trim()
            : (auth.rememberedEmail ?? ''));
    _phoneController.text = UserModel.normalizePhone(
      user?.phone ?? auth.rememberedPhone ?? '',
    );
    _businessController.text = user?.businessName ?? '';

    // Automatically open inline profile details form if required details aren't filled yet
    _editingProfile = !(user?.isProfileComplete ?? false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _businessController.dispose();
    _razorpayService.dispose();
    super.dispose();
  }

  String _computeNextValidityDate(AuthProvider auth) {
    final now = DateTime.now();
    DateTime base = DateTime(now.year, now.month, now.day);
    final currentUser = auth.currentUser;
    if (currentUser != null &&
        !currentUser.isSubscriptionExpired &&
        !currentUser.isTrial &&
        currentUser.subscriptionEnd != null) {
      final parsed = DateTime.tryParse(currentUser.subscriptionEnd!);
      if (parsed != null && !parsed.isBefore(base)) {
        base = DateTime(parsed.year, parsed.month, parsed.day);
      }
    }
    final totalMonths = (base.year * 12) + (base.month - 1) + 1;
    final y = totalMonths ~/ 12;
    final m = (totalMonths % 12) + 1;
    final maxDay = DateTime(y, m + 1, 0).day;
    final d = base.day > maxDay ? maxDay : base.day;
    return '$y-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
  }

  bool _validateRequiredProfile(bool isTa) {
    if (_editingProfile) {
      if (!_formKey.currentState!.validate()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isTa
                  ? 'கட்டணம் செலுத்தும் முன் தேவையான விவரங்களை (பெயர், மின்னஞ்சல், மொபைல்) பூர்த்தி செய்யவும்.'
                  : 'Please fill in your Full Name, Email & Mobile Number before paying.',
            ),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        return false;
      }
    }

    final cleanName = _nameController.text.trim();
    final cleanEmail = _emailController.text.trim();
    final cleanPhone = UserModel.normalizePhone(_phoneController.text);

    if (cleanName.length < 2 ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail) ||
        UserModel.validateIndianMobile(cleanPhone) != null) {
      setState(() => _editingProfile = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTa
                ? 'தயவுசெய்து உங்கள் பெயர், மின்னஞ்சல் & மொபைல் எண்ணை பூர்த்தி செய்து தொடரவும்.'
                : 'Please complete your Name, Email & Mobile details before proceeding to payment.',
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _startRazorpayUpgrade() async {
    if (_processingPayment) return;
    final isTa = context.read<LanguageProvider>().isTamil;

    // Step 1: Strictly verify that customer profile details are filled before Razorpay payment
    if (!_validateRequiredProfile(isTa)) return;

    final auth = context.read<AuthProvider>();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = UserModel.normalizePhone(_phoneController.text);
    final business = _businessController.text.trim();

    setState(() => _processingPayment = true);
    try {
      // Save/sync profile details before opening payment gateway
      await auth.updateProfileDetails(
        name: name,
        email: email,
        businessName: business,
      );
      if (!mounted) return;
      setState(() => _editingProfile = false);

      final keyId = await auth.resolveRazorpayKeyId();
      if (!mounted) return;

      if (keyId == null || keyId.isEmpty) {
        setState(() => _processingPayment = false);
        await _showRazorpayNotConfiguredDialog(isTa);
        return;
      }

      final orderData = await auth.createRazorpayOrder(
        email: email,
        purpose: 'upgrade',
      );
      if (!mounted) return;

      final String checkoutKey =
          (orderData?['key_id']?.toString().isNotEmpty == true)
              ? orderData!['key_id'].toString()
              : keyId;
      final String? orderId = orderData?['order_id']?.toString();

      final result = await _razorpayService.openCheckout(
        keyId: checkoutKey,
        amountPaise: PaymentConfig.monthlyPlanPaise,
        merchantName: PaymentConfig.merchantName,
        description: '${PaymentConfig.planName} Subscription',
        customerName: name,
        customerEmail: email,
        customerPhone: phone,
        orderId: orderId,
      );

      if (!mounted) return;

      if (!result.success) {
        setState(() => _processingPayment = false);
        if (!result.cancelled) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.errorMessage ??
                    (isTa
                        ? 'கட்டணம் தோல்வியடைந்தது. மீண்டும் முயற்சிக்கவும்.'
                        : 'Payment failed. Please try again.'),
              ),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
        return;
      }

      if (result.orderId != null &&
          result.orderId!.isNotEmpty &&
          result.signature != null &&
          result.signature!.isNotEmpty) {
        final verified = await auth.verifyRazorpayPayment(
          orderId: result.orderId!,
          paymentId: result.paymentId!,
          signature: result.signature!,
          email: email,
        );
        if (!mounted) return;
        if (!verified) {
          setState(() => _processingPayment = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isTa
                    ? 'கட்டண சரிபார்ப்பு தோல்வியடைந்தது. ஆதரவைத் தொடர்பு கொள்ளவும்.'
                    : 'Payment signature verification failed. Please contact support.',
              ),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
      }

      await _finalizeUpgrade(
        paymentId:
            result.paymentId ?? 'rzp_${DateTime.now().millisecondsSinceEpoch}',
        gatewayLabel: 'Razorpay',
      );
    } finally {
      if (mounted) setState(() => _processingPayment = false);
    }
  }

  Future<void> _showRazorpayNotConfiguredDialog(bool isTa) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            const Icon(Icons.key_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTa ? 'Razorpay API Key தேவை' : 'Razorpay API Key Setup',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          isTa
              ? 'உண்மையான ₹${PaymentConfig.amountLabel} Razorpay கட்டணத்தைத் தொடங்க, உங்கள் Razorpay Key ID & Secret-ஐ `lib/api/payment_config.dart` மற்றும் `backend_api/razorpay.php`-ல் உள்ளிடவும்.'
              : 'Add your Razorpay Key ID & Secret in `lib/api/payment_config.dart` and `backend_api/razorpay.php` to enable live ₹${PaymentConfig.amountLabel} payments.',
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              isTa ? 'மூடுக' : 'Close',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finalizeUpgrade({
    required String paymentId,
    required String gatewayLabel,
  }) async {
    final auth = context.read<AuthProvider>();
    final isTa = context.read<LanguageProvider>().isTamil;

    final ok = await auth.upgradePlan(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: UserModel.normalizePhone(_phoneController.text),
      businessName: _businessController.text.trim(),
      planMonths: PaymentConfig.monthlyPlanMonths,
      amount: PaymentConfig.monthlyPlanPrice,
      upiApp: gatewayLabel,
      utrNumber: paymentId,
      senderInfo: UserModel.normalizePhone(_phoneController.text),
    );

    if (!mounted) return;
    if (ok) {
      final validTill = auth.currentUser?.subscriptionEnd ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTa
                ? 'மாதாந்திர சந்தா வெற்றிகரமாக செயல்படுத்தப்பட்டது! $validTill வரை அணுகல் செயலில் உள்ளது.'
                : 'Monthly subscription activated via $gatewayLabel! Access active till $validTill.',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      if (widget.isExpiredGate || !Navigator.canPop(context)) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          (route) => false,
        );
      } else {
        Navigator.pop(context);
      }
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage!),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;
    final activeUser = auth.currentUser;
    final expiredUser = auth.expiredOrPendingUser;
    final targetUser = activeUser ?? expiredUser;
    final isTrialUser = targetUser?.isTrial ?? false;
    final amountStr = PaymentConfig.amountLabel;
    final nextValidTill = _computeNextValidityDate(auth);
    final isBusy = _processingPayment || auth.isLoading;
    final hasVerifiedPhone =
        UserModel.validateIndianMobile(_phoneController.text) == null &&
            (targetUser?.hasValidPhone ?? false);

    return Scaffold(
      appBar: widget.isExpiredGate
          ? null
          : AppBar(
              titleSpacing: 8,
              title: Row(
                children: [
                  ThanvibizLogo.appBarBadge(
                    context,
                    size: 30,
                    isTamil: isTa,
                    allowTapToChange: false,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.upgradePlanTitle(isTa),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.isExpiredGate) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ThanvibizLogo.horizontal(height: 36, isTamil: isTa),
                        GestureDetector(
                          onTap: () => langProv.setLanguage(isTa ? 'en' : 'ta'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFDDD6FE),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(isTa ? '🇮🇳 ' : '🌐 '),
                                Text(
                                  isTa ? 'தமிழ்' : 'English',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Plan / Trial Status Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: widget.isExpiredGate
                          ? const LinearGradient(
                              colors: [Color(0xFFE11D48), Color(0xFFF97316)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : AppColors.heroCardGradient,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: (widget.isExpiredGate
                                  ? AppColors.danger
                                  : AppColors.primary)
                              .withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.isExpiredGate
                                ? Icons.lock_clock_rounded
                                : Icons.workspace_premium_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isExpiredGate
                                    ? (isTrialUser
                                        ? (isTa
                                            ? '3 நாட்கள் இலவச சோதனை முடிவடைந்தது!'
                                            : '3-Day Free Trial Ended!')
                                        : (isTa
                                            ? 'மாதாந்திர திட்டம் முடிவடைந்தது!'
                                            : 'Monthly Plan Completed!'))
                                    : (isTrialUser
                                        ? (isTa
                                            ? 'மாதாந்திர சந்தாவுக்கு மாறவும்'
                                            : 'Subscribe to Monthly Plan')
                                        : (isTa
                                            ? 'மாதாந்திர திட்டத்தை புதுப்பிக்க'
                                            : 'Renew Monthly Plan')),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.isExpiredGate
                                    ? (isTa
                                        ? 'தொடர்ந்து பயன்படுத்த உங்கள் விவரங்களை சரிபார்த்து Razorpay மூலம் ₹$amountStr செலுத்தவும்.${expiredUser?.subscriptionEnd != null ? "\nமுடிந்த தேதி: ${expiredUser!.subscriptionEnd}" : ""}'
                                        : 'Verify your profile details below and subscribe via Razorpay (₹$amountStr/mo) to continue.${expiredUser?.subscriptionEnd != null ? "\nEnded on: ${expiredUser!.subscriptionEnd}" : ""}')
                                    : (isTa
                                        ? '${isTrialUser ? "இலவச சோதனை" : "தற்போதைய திட்டம்"}: ${activeUser?.subscriptionEnd ?? "-"} வரை (${activeUser?.daysRemaining ?? 0} நாட்கள் மீதம்)'
                                        : '${isTrialUser ? "Free Trial" : "Current plan"}: Valid till ${activeUser?.subscriptionEnd ?? "-"} (${activeUser?.daysRemaining ?? 0} days left)'),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Main White Subscription Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C5CE7).withValues(alpha: 0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Single Monthly Plan Summary Box
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F0FF),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 1.6,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isTa
                                              ? 'மாதாந்திர திட்டம்'
                                              : 'MONTHLY PLAN',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        isTa
                                            ? '1 மாத முழு செயலி அணுகல்'
                                            : '1 Month Full App Access',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹$amountStr',
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        isTa ? '/ மாதம்' : '/ month',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.event_available_rounded,
                                      size: 16,
                                      color: Color(0xFF16A34A),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isTa
                                            ? 'கட்டணத்திற்குப் பின் செல்லுபடி: $nextValidTill வரை'
                                            : 'Valid after payment till: $nextValidTill',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF16A34A),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // PRE-PAYMENT PROFILE DETAILS CHECK SECTION
                        if (!_editingProfile)
                          _buildVerifiedProfileSummary(isTa)
                        else
                          _buildProfileCompletionForm(isTa, hasVerifiedPhone),

                        const SizedBox(height: 16),

                        // Razorpay Supported Methods Strip
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.verified_user_rounded,
                                    size: 16,
                                    color: Color(0xFF2563EB),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isTa
                                        ? 'Razorpay பாதுகாப்பான கட்டணம்'
                                        : 'Secured by Razorpay Payment Gateway',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                alignment: WrapAlignment.center,
                                children: const [
                                  _PayBadge(label: 'UPI / GPay'),
                                  _PayBadge(label: 'PhonePe'),
                                  _PayBadge(label: 'Paytm'),
                                  _PayBadge(label: 'Cards'),
                                  _PayBadge(label: 'NetBanking'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: isBusy ? null : _startRazorpayUpgrade,
                            icon: isBusy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.rocket_launch_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            label: Text(
                              _editingProfile
                                  ? (isTa
                                      ? 'விவரம் சேமித்து ₹$amountStr செலுத்துக'
                                      : 'Save Details & Pay ₹$amountStr via Razorpay')
                                  : (isTa
                                      ? 'Razorpay மூலம் ₹$amountStr செலுத்துக'
                                      : 'Pay ₹$amountStr via Razorpay'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (widget.isExpiredGate) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          auth.clearPlanExpiredAlert();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.swap_horiz_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        label: Text(
                          isTa
                              ? 'வேறு மொபைல் எண்ணுடன் தொடரவும்'
                              : 'Use Another Mobile Number',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerifiedProfileSummary(bool isTa) {
    final cleanPhone = UserModel.normalizePhone(_phoneController.text);
    final biz = _businessController.text.trim();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF16A34A),
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isTa
                        ? 'வாடிக்கையாளர் விவரங்கள் முழுமை'
                        : 'Profile Details Verified',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => setState(() => _editingProfile = true),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  isTa ? 'மாற்று' : 'Edit',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _nameController.text.trim(),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${_emailController.text.trim()}  •  +91 $cleanPhone',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (biz.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              '🏪 $biz',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileCompletionForm(bool isTa, bool hasVerifiedPhone) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.assignment_ind_rounded,
                color: Color(0xFFD97706),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isTa
                      ? 'கட்டணம் செலுத்தும் முன் உங்கள் முழு பெயர் & மின்னஞ்சல் விவரங்களை பூர்த்தி செய்யவும்.'
                      : 'Complete your basic profile details (Full Name & Email) before proceeding to ₹${PaymentConfig.amountLabel} payment.',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF92400E),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        TextFormField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: '${AppStrings.fullNameLabel(isTa)} *',
            hintText: isTa ? 'உங்கள் முழு பெயர்' : 'e.g. Ramesh Kumar',
            prefixIcon: const Icon(
              Icons.person_outline,
              color: AppColors.primary,
              size: 20,
            ),
            fillColor: const Color(0xFFF9F8FE),
          ),
          validator: (v) => (v == null || v.trim().length < 2)
              ? AppStrings.pleaseEnterName(isTa)
              : null,
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: '${AppStrings.emailLabel(isTa)} *',
            hintText: 'you@example.com',
            prefixIcon: const Icon(
              Icons.email_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            fillColor: const Color(0xFFF9F8FE),
          ),
          validator: (v) {
            final trimmed = (v ?? '').trim();
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
              return AppStrings.pleaseEnterValidEmail(isTa);
            }
            return null;
          },
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _phoneController,
          readOnly: hasVerifiedPhone,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            counterText: '',
            labelText: '${AppStrings.phoneLabel(isTa)} *',
            hintText: '9876543210',
            prefixIcon: const Icon(
              Icons.phone_android_rounded,
              color: AppColors.primary,
              size: 20,
            ),
            suffixIcon: hasVerifiedPhone
                ? const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF16A34A),
                    size: 20,
                  )
                : null,
            fillColor: hasVerifiedPhone
                ? const Color(0xFFF1F5F9)
                : const Color(0xFFF9F8FE),
          ),
          validator: (v) => UserModel.validateIndianMobile(v, isTa: isTa),
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _businessController,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: AppStrings.businessNameLabel(isTa),
            hintText:
                isTa ? 'எ.கா: ஸ்ரீ முருகன் ஸ்டோர்' : 'e.g. Sri Murugan Store',
            prefixIcon: const Icon(
              Icons.storefront_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            fillColor: const Color(0xFFF9F8FE),
          ),
        ),
      ],
    );
  }
}

class _PayBadge extends StatelessWidget {
  final String label;
  const _PayBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
