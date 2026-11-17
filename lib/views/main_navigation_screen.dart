import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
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
  ];

  void _openVoiceExpense() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const VoiceExpenseSheet(),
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
                  index: 0,
                ),
              ),
              // 1. Expenses
              Expanded(
                child: _buildNavItem(
                  icon: Icons.receipt_long_rounded,
                  label: AppStrings.navExpenses(isTa),
                  index: 1,
                ),
              ),
              // 2. Income
              Expanded(
                child: _buildNavItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: AppStrings.navIncome(isTa),
                  index: 2,
                ),
              ),
              const SizedBox(width: 48), // Gap for center docked button
              // 3. Expense Categories
              Expanded(
                child: _buildNavItem(
                  icon: Icons.grid_view_rounded,
                  label: AppStrings.navCategory(isTa),
                  index: 3,
                ),
              ),
              // 4. Income Categories
              Expanded(
                child: _buildNavItem(
                  icon: Icons.category_rounded,
                  label: AppStrings.navIncomeCategory(isTa),
                  index: 4,
                ),
              ),
              // 5. Analytics / Reports
              Expanded(
                child: _buildNavItem(
                  icon: Icons.insights_rounded,
                  label: AppStrings.navReports(isTa),
                  index: 5,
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
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.primary : const Color(0xFF9CA3AF);

    return InkWell(
      onTap: () {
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
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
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
                  fontSize: 10,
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
