import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/icon_helper.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import 'add_edit_category_sheet.dart';

class CategoryListScreen extends StatelessWidget {
  final String categoryType; // 'expense' or 'income'

  const CategoryListScreen({
    super.key,
    this.categoryType = 'expense',
  });

  bool get _isIncome => categoryType == 'income';

  void _showAddEditSheet(BuildContext context, [CategoryModel? category]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditCategorySheet(
        category: category,
        categoryType: categoryType,
      ),
    );
  }

  void _confirmDelete(BuildContext context, CategoryModel cat, bool isTa) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppStrings.deleteCategoryTitle(isTa),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppStrings.deleteCategoryConfirm(
            AppStrings.categoryName(cat.name, isTa),
            isTa,
          ),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppStrings.cancel(isTa),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final catProv = context.read<CategoryProvider>();
              final success = await catProv.deleteCategory(cat.id);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.categoryDeletedSuccess(isTa)),
                    backgroundColor: AppColors.danger,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              } else if (context.mounted && catProv.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(catProv.errorMessage!),
                    backgroundColor: AppColors.danger,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: Text(AppStrings.delete(isTa)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final catProv = context.watch<CategoryProvider>();
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;

    final activeUserId = auth.currentUser?.id ?? 1;
    if (catProv.loadedUserId != activeUserId && !catProv.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context
              .read<CategoryProvider>()
              .fetchCategories(userId: activeUserId);
        }
      });
    }

    final items = _isIncome ? catProv.incomeCategories : catProv.categories;
    final screenTitle = _isIncome
        ? (isTa ? 'வருமான வகைகள்' : 'Income Categories')
        : AppStrings.categoriesTitle(isTa);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 36, isTamil: isTa),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                screenTitle,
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
        actions: [
          IconButton(
            tooltip: _isIncome
                ? (isTa ? 'வருமான வகை சேர்க்க' : 'Add Income Category')
                : (isTa ? 'வகை சேர்க்க' : 'Add Category'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFEDE9FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            onPressed: () => _showAddEditSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ExpenseBackground(
        showFloatingElements: false,
        child: catProv.isLoading && items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () async {
                  final auth = context.read<AuthProvider>();
                  await catProv.fetchCategories(
                    userId: auth.currentUser?.id ?? 1,
                  );
                },
                child: ListView.separated(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 90,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final cat = items[idx];
                    final color = IconHelper.parseColor(cat.color);

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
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
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              IconHelper.getIcon(cat.icon),
                              color: color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.categoryName(cat.name, isTa),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  cat.budgetLimit > 0
                                      ? (_isIncome
                                          ? '${isTa ? "மாத இலக்கு" : "Monthly Target"}: ₹${cat.budgetLimit.toStringAsFixed(0)} / ${isTa ? "மாதம்" : "mo"}'
                                          : '${AppStrings.budgetLimit(cat.budgetLimit, isTa)} / ${isTa ? "மாதம்" : "mo"}')
                                      : AppStrings.noBudgetLimit(isTa),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Edit Button
                          IconButton(
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            onPressed: () => _showAddEditSheet(context, cat),
                          ),
                          // Delete Button
                          IconButton(
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppColors.danger,
                            ),
                            onPressed: () => _confirmDelete(context, cat, isTa),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
