import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import 'register_screen.dart';
import '../main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'demo@expense.com');
  final _passwordController = TextEditingController(text: 'password123');
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  void _showPlanExpiredDialog(bool isTa) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE4E6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_clock_rounded,
                color: AppColors.danger,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '₹100 / MONTH SUBSCRIPTION PLAN',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isTa ? 'சந்தா திட்டம் முடிவடைந்தது!' : 'Subscription Plan Completed!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isTa
                  ? 'உங்களின் ₹100/மாத சந்தா திட்டம் முடிவடைந்துவிட்டது. Thanvibiz UPI மூலம் ₹100 செலுத்தி புதுப்பிக்கவும். Admin கட்டணத்தை சரிபார்த்து உறுதி செய்தவுடன் உள்நுழையலாம்.'
                  : 'Your ₹100/month subscription plan has completed. Pay ₹100 to Thanvibiz UPI below. Once Admin verifies and confirms your payment, your login will be activated.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _openThanvibizUpiPaymentModal(isTa);
                },
                icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 20),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                label: Text(
                  isTa ? '💳 Thanvibiz UPI மூலம் ₹100 செலுத்துக' : '💳 Pay ₹100 via Thanvibiz UPI',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                isTa ? 'மூடுக' : 'Close',
                style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentPendingDialog(bool isTa) {
    final auth = context.read<AuthProvider>();
    final pendingUser = auth.expiredOrPendingUser;
    final paidAmt = (pendingUser?.paymentAmount ?? 100).toStringAsFixed(0);
    final paidDate = pendingUser?.paymentDate ?? 'Just now';
    final paidUtr = pendingUser?.paymentUtr ?? '-';
    final paidApp = pendingUser?.paymentApp ?? 'UPI';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                color: Color(0xFFD97706),
                size: 36,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isTa ? 'ADMIN உறுதிப்படுத்தலுக்காக காத்திருக்கிறது' : 'WAITING FOR ADMIN CONFIRMATION',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB45309),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isTa ? 'UPI கட்டணம் சமர்ப்பிக்கப்பட்டது!' : 'UPI Payment Submitted!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F8FE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Amount Paid: ₹$paidAmt ($paidApp)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('UTR / UPI Ref: $paidUtr', style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('Payment Date: $paidDate', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isTa
                  ? 'உங்கள் கட்டண விவரங்கள் Web Admin-க்கு அனுப்பப்பட்டுள்ளது. Admin தொகை வந்ததை சரிபார்த்து Confirm செய்த பிறகே செயலியில் உள்நுழைய (Login) முடியும்.'
                  : 'Your payment details have been sent to the Web Admin Portal. Once Admin checks that the amount is received and confirms it, your app login will work.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  isTa ? 'சரி (OK)' : 'Got It',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openThanvibizUpiPaymentModal(bool isTa) async {
    final auth = context.read<AuthProvider>();
    final email = _emailController.text.trim().isNotEmpty
        ? _emailController.text.trim()
        : (auth.expiredOrPendingUser?.email ?? '');
    final upiConfig = await auth.getThanvibizUpiConfig();
    if (!mounted) return;

    final thanvibizUpiId = upiConfig['upi_id'] ?? 'thanvitechnologies7@okhdfcbank';
    final merchantName = upiConfig['merchant_name'] ?? 'Thanvi Technologies';
    final upiPhone = upiConfig['upi_phone'] ?? '8438164916';

    int selectedMonths = 1;
    String selectedUpiApp = 'Google Pay (GPay)';
    final utrController = TextEditingController();
    final senderController = TextEditingController(
      text: auth.expiredOrPendingUser?.phone ?? '',
    );
    final sheetFormKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double totalAmount = selectedMonths * 100.0;
            final String upiUri =
                'upi://pay?pa=${Uri.encodeComponent(thanvibizUpiId)}&pn=${Uri.encodeComponent(merchantName)}&am=${totalAmount.toStringAsFixed(0)}&cu=INR&tn=${Uri.encodeComponent("Thanvibiz ${selectedMonths}Mo Subscription - $email")}';
            final String qrImageUrl =
                'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${Uri.encodeComponent(upiUri)}';

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
                  child: Form(
                    key: sheetFormKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isTa
                                        ? 'Thanvibiz UPI சந்தா கட்டணம்'
                                        : 'Thanvibiz UPI Subscription Renewal',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    email,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '₹${totalAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Plan Duration Selector
                        Text(
                          isTa ? '1. சந்தா காலத்தைத் தேர்ந்தெடுக்கவும் (₹100/மாதம்)' : '1. Select Subscription Duration (₹100 / Month)',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [1, 3, 6, 12].map((m) {
                            final isSelected = selectedMonths == m;
                            return ChoiceChip(
                              label: Text('$m ${m == 1 ? "Mo" : "Mos"} • ₹${m * 100}'),
                              selected: isSelected,
                              selectedColor: AppColors.primary,
                              backgroundColor: const Color(0xFFF3F0FF),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                              onSelected: (val) {
                                if (val) setModalState(() => selectedMonths = m);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        // Thanvi Technologies Official UPI QR & UPI ID Box
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F7FF),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFDDD6FE), width: 1.2),
                          ),
                          child: Column(
                            children: [
                              Text(
                                isTa
                                    ? '2. Thanvibiz UPI-க்கு ₹${totalAmount.toStringAsFixed(0)} செலுத்தவும்'
                                    : '2. Scan QR or Pay ₹${totalAmount.toStringAsFixed(0)} via UPI',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.cardBorder),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    'assets/images/upi_qr.png',
                                    width: 210,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Image.network(
                                      qrImageUrl,
                                      width: 160,
                                      height: 160,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => const SizedBox(
                                        width: 140,
                                        height: 140,
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.qr_code_2_rounded, size: 80, color: AppColors.primary),
                                            Text('UPI QR Code', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Official UPI ID ($merchantName):',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.cardBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.account_balance_wallet_rounded, size: 16, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: SelectableText(
                                        thanvibizUpiId,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () {
                                        Clipboard.setData(ClipboardData(text: thanvibizUpiId));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('UPI ID copied to clipboard: $thanvibizUpiId'),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEDE9FE),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.copy_rounded, size: 13, color: AppColors.primary),
                                            SizedBox(width: 4),
                                            Text(
                                              'Copy UPI',
                                              style: TextStyle(
                                                fontSize: 11,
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
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Step 3: Enter Payment Reference Details for Admin Verification
                        Text(
                          isTa
                              ? '3. பணம் செலுத்திய விவரங்களை உள்ளிடவும் (Admin சரிபார்க்க)'
                              : '3. Enter Payment Details for Admin Verification',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            'Google Pay (GPay)',
                            'PhonePe',
                            'Paytm',
                            'BHIM / Other UPI',
                          ].map((app) {
                            final selected = selectedUpiApp == app;
                            return ChoiceChip(
                              label: Text(app),
                              selected: selected,
                              selectedColor: const Color(0xFF16A34A),
                              backgroundColor: const Color(0xFFF1F5F9),
                              labelStyle: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: selected ? Colors.white : AppColors.textPrimary,
                              ),
                              onSelected: (v) {
                                if (v) setModalState(() => selectedUpiApp = app);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: utrController,
                          decoration: InputDecoration(
                            labelText: isTa
                                ? 'UTR / UPI பரிவர்த்தனை எண் (12 இலக்கம்) *'
                                : 'UTR / UPI Transaction Ref No. *',
                            hintText: 'e.g. 431598234110',
                            prefixIcon: const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 20),
                            fillColor: const Color(0xFFF9F8FE),
                          ),
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? (isTa ? 'UPI பரிவர்த்தனை எண்ணை உள்ளிடவும்' : 'Please enter valid UPI Ref / UTR number')
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: senderController,
                          decoration: InputDecoration(
                            labelText: isTa
                                ? 'உங்கள் மொபைல் எண் / UPI ID *'
                                : 'Paid From Mobile No. / Sender UPI ID *',
                            hintText: 'e.g. 9876543210 or name@okaxis',
                            prefixIcon: const Icon(Icons.phone_android_rounded, color: AppColors.primary, size: 20),
                            fillColor: const Color(0xFFF9F8FE),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? (isTa ? 'மொபைல் எண் அல்லது UPI ID-ஐ உள்ளிடவும்' : 'Please enter your mobile number or UPI ID')
                              : null,
                        ),
                        const SizedBox(height: 16),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_user_rounded, color: Color(0xFFD97706), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isTa
                                      ? 'கட்டணம் செலுத்திய பின் Admin தொகை வந்ததை சரிபார்த்து Confirm செய்த பிறகே உள்நுழைய (Login) முடியும்.'
                                      : 'After submitting, Admin will verify payment receipt in Web Admin and confirm to unlock your login.',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF92400E),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (upiPhone.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  isTa
                                      ? 'GPay / PhonePe எண் ($merchantName):'
                                      : 'GPay / PhonePe Number ($merchantName):',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.cardBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.phone_android_rounded, size: 16, color: Color(0xFF16A34A)),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: SelectableText(
                                          upiPhone,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: upiPhone));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(isTa
                                                  ? 'எண் நகலெடுக்கப்பட்டது: $upiPhone'
                                                  : 'Number copied: $upiPhone'),
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDCFCE7),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.copy_rounded, size: 13, color: Color(0xFF16A34A)),
                                              SizedBox(width: 4),
                                              Text(
                                                'Copy Number',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF16A34A),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    if (!sheetFormKey.currentState!.validate()) return;
                                    setModalState(() => isSubmitting = true);
                                    final ok = await auth.submitUpiPayment(
                                      email: email,
                                      planMonths: selectedMonths,
                                      amount: totalAmount,
                                      upiApp: selectedUpiApp,
                                      utrNumber: utrController.text.trim(),
                                      senderInfo: senderController.text.trim(),
                                    );
                                    setModalState(() => isSubmitting = false);
                                    if (ok && mounted) {
                                      Navigator.pop(sheetCtx);
                                      _showPaymentPendingDialog(isTa);
                                    }
                                  },
                            icon: isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.check_circle_rounded, color: Colors.white),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            label: Text(
                              isTa
                                  ? '₹${totalAmount.toStringAsFixed(0)} செலுத்திவிட்டேன் • Admin-க்கு அனுப்புக'
                                  : 'I Have Paid ₹${totalAmount.toStringAsFixed(0)} • Submit for Admin Confirmation',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleBiometricLogin({required String type}) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final langProv = Provider.of<LanguageProvider>(context, listen: false);
    final success = await auth.authenticateWithBiometrics(
      email: _emailController.text.trim(),
    );
    if (success && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else if (mounted) {
      if (auth.isPaymentPending) {
        _showPaymentPendingDialog(langProv.isTamil);
      } else if (auth.isPlanExpired) {
        _showPlanExpiredDialog(langProv.isTamil);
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
  }

  Future<void> _handlePasswordLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final langProv = Provider.of<LanguageProvider>(context, listen: false);
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );
    if (success && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } else if (mounted) {
      if (auth.isPaymentPending) {
        _showPaymentPendingDialog(langProv.isTamil);
      } else if (auth.isPlanExpired) {
        _showPlanExpiredDialog(langProv.isTamil);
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
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;

    return Scaffold(
      body: ExpenseBackground(
        showFloatingElements: true,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Thanvibiz Expense Brand Logo
                  ThanvibizLogo(
                    size: 88,
                    showText: true,
                    isTamil: isTa,
                  ),
                  const SizedBox(height: 28),

                  // White Card Overlay matching screenshot
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: AppColors.cardBorder, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C5CE7).withOpacity(0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (auth.isPaymentPending) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 18),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.hourglass_top_rounded, color: Color(0xFFD97706), size: 22),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isTa
                                                ? 'UPI கட்டணம் சமர்ப்பிக்கப்பட்டது • Admin ஒப்புதலுக்காக காத்திருக்கிறது'
                                                : 'UPI Payment Submitted • Waiting for Admin Confirmation',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Color(0xFFB45309),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isTa
                                                ? 'தொகை: ₹${(auth.expiredOrPendingUser?.paymentAmount ?? 100).toStringAsFixed(0)} | UTR: ${auth.expiredOrPendingUser?.paymentUtr ?? "-"}\nAdmin பணம் வந்ததை சரிபார்த்து Confirm செய்த பிறகே உள்நுழைய முடியும்.'
                                                : 'Paid: ₹${(auth.expiredOrPendingUser?.paymentAmount ?? 100).toStringAsFixed(0)} | UTR: ${auth.expiredOrPendingUser?.paymentUtr ?? "-"}\nLogin will be unlocked once Admin verifies & confirms receipt in Web Admin.',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF92400E),
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ] else if (auth.isPlanExpired) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 18),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFECDD3), width: 1.2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.lock_clock_rounded, color: AppColors.danger, size: 22),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isTa
                                                ? 'சந்தா திட்டம் முடிவடைந்தது (₹100/மாதம்)'
                                                : 'Subscription Plan Expired (₹100/Mo)',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: AppColors.danger,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            isTa
                                                ? 'Thanvibiz UPI மூலம் ₹100 செலுத்தவும். Admin பணம் வந்ததை சரிபார்த்து Confirm செய்த பின் உள்நுழையலாம்.'
                                                : 'Pay ₹100 to Thanvibiz UPI below. Once Admin verifies receipt and confirms, you can log in.',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF9F1239),
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () => _openThanvibizUpiPaymentModal(isTa),
                                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18, color: Colors.white),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  label: Text(
                                    isTa
                                        ? '💳 Thanvibiz UPI மூலம் ₹100 செலுத்துக'
                                        : '💳 Pay ₹100 via Thanvibiz UPI',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        // Email input
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: AppStrings.emailLabel(isTa),
                            prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary, size: 20),
                            fillColor: const Color(0xFFF9F8FE),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? AppStrings.pleaseEnterValidEmail(isTa) : null,
                        ),
                        const SizedBox(height: 16),

                        // Password input
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: AppStrings.passwordLabel(isTa),
                            prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary, size: 20),
                            fillColor: const Color(0xFFF9F8FE),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? AppStrings.passwordMinLength(isTa) : null,
                        ),
                        const SizedBox(height: 24),

                        // MAIN LOGIN BUTTON
                        Container(
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: AppColors.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.35),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: auth.isLoading ? null : _handlePasswordLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: auth.isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(
                                    AppStrings.signInBtn(isTa),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                          ),
                        ),

                        // ==========================================
                        // BELOW LOGIN BUTTON: THUMB & FACE LOGIN PICTORIAL
                        // ==========================================
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            const Expanded(child: Divider(color: Color(0xFFE5E1F5))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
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
                            const Expanded(child: Divider(color: Color(0xFFE5E1F5))),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Thumb & Face Pictorial Buttons
                        Row(
                          children: [
                            // Thumb / Fingerprint Button
                            Expanded(
                              child: InkWell(
                                onTap: auth.isLoading ? null : () => _handleBiometricLogin(type: 'thumb'),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F0FF),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFDDD6FE), width: 1.2),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.fingerprint_rounded,
                                          color: AppColors.primary,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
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
                            const SizedBox(width: 12),

                            // Face Login Button
                            Expanded(
                              child: InkWell(
                                onTap: auth.isLoading ? null : () => _handleBiometricLogin(type: 'face'),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F3FF),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE9D5FF), width: 1.2),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.face_rounded,
                                          color: Color(0xFF9333EA),
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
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
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Register link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.dontHaveAccount(isTa),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          );
                        },
                        child: Text(
                          AppStrings.registerBtn(isTa),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
