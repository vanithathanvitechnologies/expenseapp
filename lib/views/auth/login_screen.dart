import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../api/payment_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/storage_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import '../main_navigation_screen.dart';
import 'upgrade_plan_screen.dart';

/// Unified single Mobile Number authentication screen.
/// - New mobile number -> Auto-registers with 3-Day Free Trial + auto-verifies OTP
/// - Existing mobile number -> Auto-verifies OTP & logs into existing account
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _emailFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _useEmailLogin = false;
  bool _obscurePassword = true;
  bool _otpSent = false;
  bool _isExistingUser = false;
  bool _autoVerifying = false;
  bool _smsSent = false;
  String? _otpToken;
  int? _expiresAt;
  String? _expectedLocalOtp;

  int _resendSeconds = 0;
  Timer? _resendTimer;
  Timer? _autoVerifyTimer;

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final savedPhone = await StorageService.getRememberPhone();
    final savedEmail = await StorageService.getRememberEmail();
    if (!mounted) return;
    if (savedPhone != null && savedPhone.trim().isNotEmpty) {
      _phoneController.text = UserModel.normalizePhone(savedPhone);
    }
    if (savedEmail != null && savedEmail.trim().isNotEmpty) {
      _emailController.text = savedEmail.trim();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _autoVerifyTimer?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _openUpgradeScreen() {
    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim().isNotEmpty
        ? _emailController.text.trim()
        : auth.expiredOrPendingUser?.email;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => UpgradePlanScreen(
          isExpiredGate: true,
          prefillEmail: email,
        ),
      ),
      (route) => false,
    );
  }

  Future<void> _sendOtp() async {
    if (!_phoneFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final cleanPhone = UserModel.normalizePhone(_phoneController.text);

    final res = await auth.sendMobileOtp(cleanPhone);
    if (!mounted) return;

    if (!res.success || res.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final data = res.data!;
    final autoVerify = data['auto_verify'] == true;
    final otpCode = data['otp_code']?.toString();

    setState(() {
      _otpSent = true;
      _isExistingUser = data['is_existing_user'] == true;
      _smsSent = data['sms_sent'] == true;
      _otpToken = data['otp_token']?.toString();
      _expiresAt = int.tryParse(data['expires_at']?.toString() ?? '');
      _expectedLocalOtp = otpCode;
      _otpController.clear();
      _autoVerifying = autoVerify && otpCode != null && otpCode.length == 6;
    });
    _startResendCooldown();

    if (autoVerify && otpCode != null && otpCode.length == 6) {
      _autoVerifyTimer?.cancel();
      _autoVerifyTimer = Timer(const Duration(milliseconds: 850), () {
        if (!mounted || !_otpSent) return;
        _otpController.text = otpCode;
        _verifyOtp(otpCode);
      });
    }
  }

  Future<void> _verifyOtp([String? manualOtp]) async {
    final otp = (manualOtp ?? _otpController.text).trim();
    final isTa = context.read<LanguageProvider>().isTamil;
    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTa
                ? 'தயவுசெய்து 6 இலக்க OTP எண்ணை உள்ளிடவும்'
                : 'Please enter a valid 6-digit OTP',
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final cleanPhone = UserModel.normalizePhone(_phoneController.text);

    final outcome = await auth.verifyMobileOtpAndEnter(
      phone: cleanPhone,
      otp: otp,
      otpToken: _otpToken,
      expiresAt: _expiresAt,
      expectedLocalOtp: _expectedLocalOtp,
    );

    if (!mounted) return;
    setState(() => _autoVerifying = false);

    if (outcome == 'NEW_TRIAL_USER' || outcome == 'EXISTING_USER') {
      final validTill = auth.currentUser?.subscriptionEnd ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome == 'NEW_TRIAL_USER'
                ? (isTa
                    ? 'புதிய கணக்கு பதிவு செய்யப்பட்டது! 3 நாள் இலவச சோதனை ($validTill வரை) தொடங்கியது.'
                    : 'Registered! Your 3-day free trial is active till $validTill.')
                : (isTa ? 'மீண்டும் வருக! உள்நுழைவு வெற்றி.' : 'Welcome back!'),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } else if (outcome == 'PLAN_EXPIRED') {
      _openUpgradeScreen();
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

  Future<void> _handlePasswordLogin() async {
    if (!_emailFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );
    if (!mounted) return;
    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } else if (auth.isPlanExpired) {
      _openUpgradeScreen();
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

  Future<void> _handleBiometricLogin() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.authenticateWithBiometrics(
      email: _emailController.text.trim().isNotEmpty
          ? _emailController.text.trim()
          : null,
    );
    if (!mounted) return;
    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } else if (auth.isPlanExpired) {
      _openUpgradeScreen();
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
    final cleanPhone = UserModel.normalizePhone(_phoneController.text);
    final isPhoneValid = UserModel.validateIndianMobile(cleanPhone) == null;
    final isBusy = auth.isLoading || _autoVerifying;

    return Scaffold(
      body: ExpenseBackground(
        showFloatingElements: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Language Switcher
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => langProv.setLanguage(isTa ? 'en' : 'ta'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFDDD6FE)),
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
                    const SizedBox(height: 10),

                    // Brand Logo
                    Center(
                      child: ThanvibizLogo(
                        size: 80,
                        showText: true,
                        isTamil: isTa,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 3-Day Free Trial Highlight Banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFECFDF5), Color(0xFFD1FAE5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF6EE7B7),
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.card_giftcard_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.freeTrialBannerTitle(isTa),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF065F46),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isTa
                                      ? 'புதிய எண்ணிற்கு 3 நாள் இலவசம் • பின்னர் ₹${PaymentConfig.amountLabel}/மாதம்'
                                      : 'New users get 3 days FREE • Then ₹${PaymentConfig.amountLabel}/month',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF047857),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Unified Auth Card
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.cardBorder,
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C5CE7).withValues(alpha: 0.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!_useEmailLogin) ...[
                            if (!_otpSent)
                              _buildMobileEntryForm(isTa, isPhoneValid, isBusy)
                            else
                              _buildOtpVerifyForm(isTa, cleanPhone, isBusy),
                          ] else ...[
                            _buildEmailLoginForm(isTa, isBusy),
                          ],

                          // Biometric Quick Unlock (for returning users)
                          if (auth.hasPreviouslyUsedApp) ...[
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(color: Color(0xFFE5E1F5)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Text(
                                    AppStrings.orUnlockWith(isTa),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textMuted,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(color: Color(0xFFE5E1F5)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: isBusy ? null : _handleBiometricLogin,
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F0FF),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFDDD6FE),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.fingerprint_rounded,
                                            color: AppColors.primary,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              AppStrings.thumbLogin(isTa),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: InkWell(
                                    onTap: isBusy ? null : _handleBiometricLogin,
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F3FF),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFE9D5FF),
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.face_rounded,
                                            color: Color(0xFF9333EA),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              AppStrings.faceLogin(isTa),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF9333EA),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          // Subtle legacy Email/Password fallback
                          const SizedBox(height: 10),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                _autoVerifyTimer?.cancel();
                                setState(() {
                                  _useEmailLogin = !_useEmailLogin;
                                  _otpSent = false;
                                  _autoVerifying = false;
                                });
                              },
                              child: Text(
                                _useEmailLogin
                                    ? (isTa
                                        ? 'மொபைல் எண் OTP மூலம் தொடரவும்'
                                        : 'Continue with Mobile Number & OTP')
                                    : (isTa
                                        ? 'மின்னஞ்சல் & கடவுச்சொல் மூலம் உள்நுழைக'
                                        : 'Log in with Email & Password instead'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Subtle info note
                    Text(
                      isTa
                          ? 'உங்கள் பெயர் & மின்னஞ்சல் விவரங்களை ஆப் உள்ளே சென்ற பிறகு எப்போது வேண்டுமானாலும் சேர்க்கலாம்.'
                          : 'You can add or update your name & email details anytime inside the app.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileEntryForm(bool isTa, bool isPhoneValid, bool isBusy) {
    return Form(
      key: _phoneFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isTa
                ? 'மொபைல் எண்ணுடன் தொடரவும்'
                : 'Continue with Mobile Number',
            style: const TextStyle(
              fontSize: 18.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isTa
                ? 'புதிய எண் என்றால் தானாக பதிவு ஆகி 3 நாள் இலவச சோதனை தொடங்கும். ஏற்கனவே பதிவு செய்த எண் என்றால் நேரடியாக உள்நுழையும்.'
                : 'New mobile number automatically registers with a 3-day free trial. Existing number logs straight in.',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),

          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
            decoration: InputDecoration(
              counterText: '',
              labelText: '${AppStrings.phoneLabel(isTa)} *',
              hintText: '9876543210',
              prefixIcon: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Color(0xFFE5E1F5), width: 1.2),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🇮🇳 ', style: TextStyle(fontSize: 16)),
                    Text(
                      '+91',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              suffixIcon: isPhoneValid
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF16A34A),
                    )
                  : null,
              fillColor: const Color(0xFFF9F8FE),
            ),
            validator: (v) => UserModel.validateIndianMobile(v, isTa: isTa),
          ),
          const SizedBox(height: 20),

          Container(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: isBusy ? null : _sendOtp,
              icon: isBusy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              label: Text(
                isTa ? 'OTP உடன் தொடரவும்' : 'Continue with OTP',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpVerifyForm(bool isTa, String cleanPhone, bool isBusy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Detected Account Mode Badge (New Registration vs Existing Login)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _isExistingUser
                ? const Color(0xFFEDE9FE)
                : const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isExistingUser
                  ? const Color(0xFFC4B5FD)
                  : const Color(0xFFA7F3D0),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _isExistingUser
                    ? Icons.verified_user_rounded
                    : Icons.person_add_alt_1_rounded,
                size: 16,
                color: _isExistingUser
                    ? AppColors.primary
                    : const Color(0xFF059669),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isExistingUser
                      ? (isTa
                          ? 'ஏற்கனவே உள்ள கணக்கு • உள்நுழைகிறது'
                          : 'Existing account found • Logging you in')
                      : (isTa
                          ? 'புதிய எண் • 3 நாள் இலவச சோதனையுடன் பதிவு'
                          : 'New number • Registering with 3-day free trial'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _isExistingUser
                        ? AppColors.primaryDark
                        : const Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTa ? 'OTP சரிபார்ப்பு' : 'Verify OTP',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '+91 $cleanPhone',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: isBusy
                  ? null
                  : () {
                      _autoVerifyTimer?.cancel();
                      setState(() {
                        _otpSent = false;
                        _autoVerifying = false;
                        _otpController.clear();
                      });
                    },
              child: Text(
                isTa ? 'எண் மாற்று' : 'Change',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          maxLength: 6,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 10,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            counterText: '',
            labelText: isTa ? '6 இலக்க OTP' : '6-Digit OTP',
            hintText: '• • • • • •',
            fillColor: const Color(0xFFF9F8FE),
          ),
          onChanged: (val) {
            if (val.length == 6 && !isBusy) {
              _verifyOtp(val);
            }
          },
        ),
        const SizedBox(height: 10),

        if (_autoVerifying)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isTa
                    ? 'OTP தானாக சரிபார்க்கப்படுகிறது...'
                    : 'Auto-verifying OTP...',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          )
        else if (_smsSent)
          Text(
            isTa
                ? 'SMS மூலம் அனுப்பப்பட்ட 6 இலக்க OTP-ஐ உள்ளிடவும்.'
                : 'Enter the 6-digit SMS OTP sent to +91 $cleanPhone.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
        const SizedBox(height: 16),

        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: isBusy ? null : () => _verifyOtp(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    AppStrings.verifyOtpBtn(isTa),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),

        Center(
          child: TextButton(
            onPressed: (_resendSeconds > 0 || isBusy) ? null : _sendOtp,
            child: Text(
              _resendSeconds > 0
                  ? (isTa
                      ? '$_resendSeconds விநாடிகளில் மீண்டும் அனுப்பலாம்'
                      : 'Resend OTP in ${_resendSeconds}s')
                  : (isTa ? 'OTP மீண்டும் அனுப்புக' : 'Resend OTP'),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: _resendSeconds > 0
                    ? AppColors.textMuted
                    : AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailLoginForm(bool isTa, bool isBusy) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: AppStrings.emailLabel(isTa),
              hintText: 'you@example.com',
              prefixIcon: const Icon(
                Icons.email_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              fillColor: const Color(0xFFF9F8FE),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? AppStrings.pleaseEnterValidEmail(isTa)
                : null,
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: AppStrings.passwordLabel(isTa),
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              fillColor: const Color(0xFFF9F8FE),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty)
                ? AppStrings.passwordMinLength(isTa)
                : null,
          ),
          const SizedBox(height: 18),

          Container(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: AppColors.primaryGradient,
            ),
            child: ElevatedButton(
              onPressed: isBusy ? null : _handlePasswordLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isBusy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      AppStrings.signInBtn(isTa),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
