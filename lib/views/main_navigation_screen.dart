import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/payment_config.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import 'auth/subscription_details_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'expense/expense_list_screen.dart';
import 'expense/voice_expense_sheet.dart';
import 'income/income_screen.dart';
import 'category/category_list_screen.dart';
import 'reports/reports_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    ExpenseListScreen(),
    IncomeScreen(),
    CategoryListScreen(categoryType: 'expense'),
    CategoryListScreen(categoryType: 'income'),
    ReportsScreen(),
    SubscriptionDetailsScreen(),
  ];

  void _openVoiceExpense() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const VoiceExpenseSheet(),
    );
  }

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
    final userId = context.read<AuthProvider>().currentUser?.id ?? 1;
    if (index == 2) {
      context.read<ExpenseProvider>().fetchIncomes(userId: userId);
    } else if (index == 3 || index == 4) {
      context.read<CategoryProvider>().fetchCategories(userId: userId);
    } else if (index == 5) {
      final provider = context.read<ExpenseProvider>();
      Future.wait([
        provider.fetchExpenses(userId: userId, search: '', categoryId: 0),
        provider.fetchIncomes(userId: userId),
      ]);
    }
  }

  void _openMoreMenu(bool isTa) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppStrings.navMore(isTa),
      barrierColor: const Color(0xFF1E1B4B).withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        final maxHeight = MediaQuery.of(ctx).size.height * 0.85;
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 420,
                  maxHeight: maxHeight,
                ),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  elevation: 24,
                  shadowColor: const Color(0xFF1E1B4B).withValues(alpha: 0.22),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Centered Popup Header
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 18, 16, 14),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFF1EEF9),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              AppStrings.navMore(isTa),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Material(
                                color: const Color(0xFFF3F0FC),
                                shape: const CircleBorder(),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => Navigator.pop(ctx),
                                  child: const SizedBox(
                                    width: 34,
                                    height: 34,
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: AppColors.textSecondary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Scrollable Options List (prevents overflow on any viewport)
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildMoreOptionTile(
                                ctx: ctx,
                                icon: Icons.grid_view_rounded,
                                iconColor: AppColors.primary,
                                iconBg: const Color(0xFFEDE9FE),
                                title: AppStrings.navCategory(isTa),
                                subtitle: isTa
                                    ? 'செலவு வகைகள் & பட்ஜெட்'
                                    : 'Expense categories & budgets',
                                index: 3,
                              ),
                              const SizedBox(height: 10),
                              _buildMoreOptionTile(
                                ctx: ctx,
                                icon: Icons.category_rounded,
                                iconColor: const Color(0xFF16A34A),
                                iconBg: const Color(0xFFDCFCE7),
                                title: AppStrings.navIncomeCategory(isTa),
                                subtitle: isTa
                                    ? 'வருமான வகைகள் & இலக்குகள்'
                                    : 'Income categories & targets',
                                index: 4,
                              ),
                              const SizedBox(height: 10),
                              _buildMoreOptionTile(
                                ctx: ctx,
                                icon: Icons.insights_rounded,
                                iconColor: const Color(0xFF0284C7),
                                iconBg: const Color(0xFFE0F2FE),
                                title: AppStrings.navReports(isTa),
                                subtitle: isTa
                                    ? 'செலவு & வருமான அறிக்கைகள்'
                                    : 'Spending & income analytics',
                                index: 5,
                              ),
                              const SizedBox(height: 10),
                              _buildMoreOptionTile(
                                ctx: ctx,
                                icon: Icons.workspace_premium_rounded,
                                iconColor: const Color(0xFFD97706),
                                iconBg: const Color(0xFFFEF3C7),
                                title: AppStrings.navSubscription(isTa),
                                subtitle: _subscriptionSubtitle(isTa),
                                index: 6,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  String _subscriptionSubtitle(bool isTa) {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.isTrial) {
      final days = user.daysRemaining.clamp(0, 3);
      return isTa
          ? '3 நாள் இலவச சோதனை • $days நாட்கள் மீதம் (${user.subscriptionEnd ?? "-"})'
          : '3-Day Free Trial • $days day(s) left (${user.subscriptionEnd ?? "-"})';
    }
    if (user?.subscriptionEnd != null && user!.subscriptionEnd!.isNotEmpty) {
      final days = user.daysRemaining.clamp(0, 365);
      return isTa
          ? '₹${PaymentConfig.amountLabel}/மாதம் • $days நாட்கள் மீதம் (${user.subscriptionEnd})'
          : '₹${PaymentConfig.amountLabel}/mo • $days day(s) left (${user.subscriptionEnd})';
    }
    return isTa
        ? 'மாதாந்திர திட்டம் (₹${PaymentConfig.amountLabel}/மாதம்)'
        : 'Monthly Plan (₹${PaymentConfig.amountLabel}/mo)';
  }

  Widget _buildMoreOptionTile({
    required BuildContext ctx,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    return InkWell(
      onTap: () {
        Navigator.pop(ctx);
        _selectTab(index);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF3F0FF) : const Color(0xFFF9F8FE),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.arrow_forward_ios_rounded,
              size: isSelected ? 22 : 14,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      // Signature Circular Center Button matching screenshot
      floatingActionButton: GestureDetector(
        onTap: _openVoiceExpense,
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColors.darkButton,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.darkButton.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.mic_rounded, color: Colors.white, size: 28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 8,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              // 0. Home / Dashboard
              Expanded(
                child: _buildNavItem(
                  icon: Icons.home_rounded,
                  label: AppStrings.navHome(isTa),
                  isSelected: _currentIndex == 0,
                  onTap: () => _selectTab(0),
                ),
              ),
              // 1. Expenses
              Expanded(
                child: _buildNavItem(
                  icon: Icons.receipt_long_rounded,
                  label: AppStrings.navExpenses(isTa),
                  isSelected: _currentIndex == 1,
                  onTap: () => _selectTab(1),
                ),
              ),
              const SizedBox(width: 56), // Gap for center docked button
              // 2. Income
              Expanded(
                child: _buildNavItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: AppStrings.navIncome(isTa),
                  isSelected: _currentIndex == 2,
                  onTap: () => _selectTab(2),
                ),
              ),
              // More (Category, Income Category, Reports)
              Expanded(
                child: _buildNavItem(
                  icon: Icons.more_horiz_rounded,
                  label: AppStrings.navMore(isTa),
                  isSelected: _currentIndex >= 3,
                  onTap: () => _openMoreMenu(isTa),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = isSelected ? AppColors.primary : const Color(0xFF9CA3AF);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
