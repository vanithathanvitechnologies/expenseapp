import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/category_model.dart';
import '../../models/income_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/voice_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/icon_helper.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';

/// Helper metadata for income source categories so they share the exact
/// icon + color badge design used by expense categories across all screens.
class IncomeSourceMeta {
  final String key;
  final String enLabel;
  final String taLabel;
  final IconData icon;
  final Color color;

  const IncomeSourceMeta({
    required this.key,
    required this.enLabel,
    required this.taLabel,
    required this.icon,
    required this.color,
  });

  String label(bool isTa) => isTa ? taLabel : enLabel;

  static const List<IncomeSourceMeta> presets = [
    IncomeSourceMeta(
      key: 'Salary',
      enLabel: 'Monthly Salary',
      taLabel: 'மாத சம்பளம்',
      icon: Icons.payments_rounded,
      color: Color(0xFF16A34A),
    ),
    IncomeSourceMeta(
      key: 'Business',
      enLabel: 'Business & Sales',
      taLabel: 'வணிகம் & விற்பனை',
      icon: Icons.storefront_rounded,
      color: Color(0xFF6C5CE7),
    ),
    IncomeSourceMeta(
      key: 'Freelance',
      enLabel: 'Freelance & Project',
      taLabel: 'ஃப்ரீலான்ஸ் & ப்ராஜெக்ட்',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF0284C7),
    ),
    IncomeSourceMeta(
      key: 'Investment',
      enLabel: 'Investment & Interest',
      taLabel: 'முதலீடு & வட்டி',
      icon: Icons.trending_up_rounded,
      color: Color(0xFFD97706),
    ),
    IncomeSourceMeta(
      key: 'Rental',
      enLabel: 'Rental Income',
      taLabel: 'வாடகை வருமானம்',
      icon: Icons.home_work_rounded,
      color: Color(0xFF9333EA),
    ),
    IncomeSourceMeta(
      key: 'Bonus',
      enLabel: 'Bonus & Commission',
      taLabel: 'போனஸ் & கமிஷன்',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFFEC4899),
    ),
    IncomeSourceMeta(
      key: 'Other',
      enLabel: 'Other Income',
      taLabel: 'இதர வருமானம்',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF0D9488),
    ),
  ];

  static List<IncomeSourceMeta> fromProvider(List<CategoryModel> incomeCats) {
    final result = <IncomeSourceMeta>[];
    for (final c in incomeCats) {
      final cleanName = c.name.trim();
      if (cleanName.isEmpty) continue;
      final matchedPreset = presets.where(
        (m) =>
            m.enLabel.toLowerCase() == cleanName.toLowerCase() ||
            m.taLabel.toLowerCase() == cleanName.toLowerCase() ||
            m.key.toLowerCase() == cleanName.toLowerCase(),
      );
      if (matchedPreset.isNotEmpty) {
        final preset = matchedPreset.first;
        result.add(
          IncomeSourceMeta(
            key: preset.key,
            enLabel: cleanName,
            taLabel: preset.taLabel,
            icon: IconHelper.getIcon(c.icon),
            color: IconHelper.parseColor(c.color),
          ),
        );
      } else {
        result.add(
          IncomeSourceMeta(
            key: cleanName,
            enLabel: cleanName,
            taLabel: cleanName,
            icon: IconHelper.getIcon(c.icon),
            color: IconHelper.parseColor(c.color),
          ),
        );
      }
    }
    return result;
  }

  static IncomeSourceMeta resolve(
    String source, [
    List<CategoryModel> customCats = const [],
  ]) {
    final lower = source.toLowerCase();
    for (final c in customCats) {
      if (c.name.trim().toLowerCase() == lower) {
        return IncomeSourceMeta(
          key: c.name.trim(),
          enLabel: c.name.trim(),
          taLabel: c.name.trim(),
          icon: IconHelper.getIcon(c.icon),
          color: IconHelper.parseColor(c.color),
        );
      }
    }
    if (lower.contains('salary') || lower.contains('சம்பளம்')) {
      return presets[0];
    }
    if (lower.contains('business') ||
        lower.contains('sale') ||
        lower.contains('shop') ||
        lower.contains('வணிகம்') ||
        lower.contains('விற்பனை')) {
      return presets[1];
    }
    if (lower.contains('freelance') ||
        lower.contains('client') ||
        lower.contains('project') ||
        lower.contains('ப்ராஜெக்ட்')) {
      return presets[2];
    }
    if (lower.contains('invest') ||
        lower.contains('interest') ||
        lower.contains('dividend') ||
        lower.contains('முதலீடு') ||
        lower.contains('வட்டி')) {
      return presets[3];
    }
    if (lower.contains('rent') || lower.contains('வாடகை')) {
      return presets[4];
    }
    if (lower.contains('bonus') ||
        lower.contains('gift') ||
        lower.contains('commission') ||
        lower.contains('போனஸ்')) {
      return presets[5];
    }
    return presets[6];
  }
}

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  final _searchController = TextEditingController();
  final _currencyFormat = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );
  String? _selectedSourceFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider>().currentUser?.id ?? 1;
      context.read<ExpenseProvider>().fetchIncomes(userId: userId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({IncomeModel? income, bool autoVoice = false}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IncomeFormScreen(
          income: income,
          autoStartVoice: autoVoice,
        ),
      ),
    );
  }

  void _confirmDelete(IncomeModel income, bool isTa) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isTa ? 'வருமானத்தை நீக்கவா?' : 'Delete Income?',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          isTa
              ? '"${income.source}" (₹${income.amount.toStringAsFixed(0)}) வருமானப் பதிவை நீக்க விரும்புகிறீர்களா?'
              : 'Are you sure you want to delete "${income.source}" (₹${income.amount.toStringAsFixed(0)})?',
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
              final userId = context.read<AuthProvider>().currentUser?.id ?? 1;
              final deleted = await context.read<ExpenseProvider>().deleteIncome(
                    income.id,
                    userId: userId,
                  );
              if (deleted && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isTa
                          ? 'வருமானப் பதிவு நீக்கப்பட்டது!'
                          : 'Income entry deleted successfully!',
                    ),
                    backgroundColor: AppColors.danger,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              } else if (mounted) {
                final err = context.read<ExpenseProvider>().incomeErrorMessage;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      err ??
                          (isTa
                              ? 'வருமானப் பதிவை நீக்க முடியவில்லை'
                              : 'Could not delete income entry'),
                    ),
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
    final provider = context.watch<ExpenseProvider>();
    final catProv = context.watch<CategoryProvider>();
    final isTa = context.watch<LanguageProvider>().isTamil;
    final availableMetas = IncomeSourceMeta.fromProvider(
      catProv.incomeCategories,
    );

    final query = _searchController.text.trim().toLowerCase();
    final filteredIncomes = provider.incomes.where((inc) {
      if (_selectedSourceFilter != null) {
        final meta = IncomeSourceMeta.resolve(
          inc.source,
          catProv.incomeCategories,
        );
        if (meta.key != _selectedSourceFilter) return false;
      }
      if (query.isNotEmpty) {
        final matchSource = inc.source.toLowerCase().contains(query);
        final matchNotes = (inc.notes ?? '').toLowerCase().contains(query);
        final matchMethod = inc.paymentMethod.toLowerCase().contains(query);
        if (!matchSource && !matchNotes && !matchMethod) return false;
      }
      return true;
    }).toList();

    final totalFiltered = filteredIncomes.fold<double>(
      0.0,
      (sum, income) => sum + income.amount,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 34, isTamil: isTa),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isTa ? 'வருமானப் பட்டியல்' : 'Income Transactions',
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
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFF3E8FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            tooltip: isTa ? 'குரல் பதிவு' : 'Voice Input',
            onPressed: () => _openForm(autoVoice: true),
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFEDE9FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            tooltip: isTa ? 'வருமானம் சேர்க்க' : 'Add Income Form',
            onPressed: () => _openForm(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ExpenseBackground(
        showFloatingElements: false,
        child: Column(
          children: [
            // Search Input (Matches ExpenseListScreen UI)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: isTa
                        ? 'வருமான மூலம் அல்லது குறிப்புகளைத் தேடுக...'
                        : 'Search income source or notes...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() => _searchController.clear());
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),

            // Horizontal Income Source Filter Pills (Matches ExpenseListScreen ChoiceChips)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  ChoiceChip(
                    label: Text(AppStrings.allFilter(isTa)),
                    selected: _selectedSourceFilter == null,
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: _selectedSourceFilter == null
                          ? AppColors.primary
                          : AppColors.cardBorder,
                    ),
                    labelStyle: TextStyle(
                      color: _selectedSourceFilter == null
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontWeight: _selectedSourceFilter == null
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedSourceFilter = null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ...availableMetas.map((meta) {
                    final isSelected = _selectedSourceFilter == meta.key;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(meta.label(isTa)),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.cardBorder,
                        ),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (val) {
                          setState(
                            () => _selectedSourceFilter = val ? meta.key : null,
                          );
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Summary Count & Total Income Row (Matches ExpenseListScreen)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      AppStrings.entriesCount(filteredIncomes.length, isTa),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${isTa ? "மொத்த வருமானம்" : "Total Income"}: ${_currencyFormat.format(totalFiltered)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF16A34A),
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),

            // Income Entries List (Matches ExpenseListScreen cards & actions)
            Expanded(
              child: provider.isLoading && provider.incomes.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : filteredIncomes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF3E8FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_rounded,
                                  size: 40,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isTa
                                    ? 'வருமானப் பதிவுகள் எதுவும் இல்லை'
                                    : 'No income entries found',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => _openForm(),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(
                                  isTa ? 'வருமானம் சேர்' : 'Add Income',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () async {
                            final userId =
                                context.read<AuthProvider>().currentUser?.id ??
                                    1;
                            await context
                                .read<ExpenseProvider>()
                                .fetchIncomes(userId: userId);
                          },
                          child: ListView.separated(
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top: 6,
                              bottom: 120,
                            ),
                            itemCount: filteredIncomes.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, idx) {
                              final income = filteredIncomes[idx];
                              final meta = IncomeSourceMeta.resolve(
                                income.source,
                                catProv.incomeCategories,
                              );
                              final color = meta.color;

                              return Dismissible(
                                key: Key('inc_${income.id}_$idx'),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                confirmDismiss: (_) async {
                                  _confirmDelete(income, isTa);
                                  return false;
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border:
                                        Border.all(color: AppColors.cardBorder),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.015),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          meta.icon,
                                          color: color,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              income.source,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: AppColors.textPrimary,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${meta.label(isTa)} • ${AppStrings.formatDateWithYear(income.incomeDate, isTa)} • ${AppStrings.paymentMethod(income.paymentMethod, isTa)}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            if (income.notes != null &&
                                                income.notes!.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                income.notes!,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors.textSecondary
                                                      .withOpacity(0.7),
                                                  fontStyle: FontStyle.italic,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              '+ ${_currencyFormat.format(income.amount)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: Color(0xFF16A34A),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              InkWell(
                                                onTap: () =>
                                                    _openForm(income: income),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(5),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFEDE9FE),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      6,
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.edit_outlined,
                                                    size: 14,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              InkWell(
                                                onTap: () => _confirmDelete(
                                                  income,
                                                  isTa,
                                                ),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(5),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        const Color(0xFFFEE2E2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      6,
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.delete_outline,
                                                    size: 14,
                                                    color: AppColors.danger,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class IncomeFormScreen extends StatefulWidget {
  final IncomeModel? income;
  final bool autoStartVoice;

  const IncomeFormScreen({
    super.key,
    this.income,
    this.autoStartVoice = false,
  });

  @override
  State<IncomeFormScreen> createState() => _IncomeFormScreenState();
}

class _IncomeFormScreenState extends State<IncomeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _sourceController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;

  String _selectedSourceType = IncomeSourceMeta.presets.first.key;
  late DateTime _date;
  late String _paymentMethod;
  bool _saving = false;

  final VoiceService _voiceService = VoiceService();
  bool _isListening = false;

  static const _paymentMethods = [
    'Cash',
    'UPI/GPay',
    'Credit Card',
    'Debit Card',
    'Net Banking',
  ];

  @override
  void initState() {
    super.initState();
    final income = widget.income;
    _sourceController = TextEditingController(text: income?.source ?? '');
    _amountController = TextEditingController(
      text: income == null
          ? ''
          : (income.amount % 1 == 0
              ? income.amount.toInt().toString()
              : income.amount.toString()),
    );
    _notesController = TextEditingController(text: income?.notes ?? '');
    _date = income?.incomeDate ?? DateTime.now();
    _paymentMethod = income?.paymentMethod ?? 'Cash';

    if (income != null) {
      _selectedSourceType = IncomeSourceMeta.resolve(income.source).key;
    }

    if (widget.autoStartVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _toggleVoiceInput();
      });
    }
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _voiceService.stopListening();
    super.dispose();
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _voiceService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    final isTa = context.read<LanguageProvider>().isTamil;
    final locale = isTa
        ? await _voiceService.getTamilLocaleId()
        : await _voiceService.getEnglishLocaleId();

    setState(() => _isListening = true);

    try {
      await _voiceService.startListening(
        localeId: locale,
        onResult: (text) {
          if (!mounted || text.isEmpty) return;
          _applyVoiceIncome(text, isTa);
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _applyVoiceIncome(String text, bool isTa) {
    final parsed = VoiceService.parseVoiceText(
      text,
      const [],
      lang: isTa ? 'ta' : 'en',
    );
    setState(() {
      if (parsed.amount > 0) {
        _amountController.text = parsed.amount % 1 == 0
            ? parsed.amount.toInt().toString()
            : parsed.amount.toString();
      }
      if (parsed.title.isNotEmpty) {
        _sourceController.text = parsed.title;
        _selectedSourceType = IncomeSourceMeta.resolve(parsed.title).key;
      }
      _paymentMethod = parsed.paymentMethod;
      if (_notesController.text.isEmpty) {
        _notesController.text =
            isTa ? 'குரல் பதிவு ("$text")' : 'Voice input ("$text")';
      }
      _isListening = false;
    });
    _voiceService.stopListening();
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _save() async {
    final isTa = context.read<LanguageProvider>().isTamil;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final auth = context.read<AuthProvider>();
    final provider = context.read<ExpenseProvider>();
    final item = IncomeModel(
      id: widget.income?.id ?? 0,
      userId: auth.currentUser?.id ?? 1,
      source: _sourceController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      incomeDate: _date,
      notes: _notesController.text.trim(),
      paymentMethod: _paymentMethod,
    );
    final isEditing = widget.income != null;
    final success = isEditing
        ? await provider.updateIncome(item)
        : await provider.addIncome(item);

    if (!mounted) return;
    setState(() => _saving = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? (isTa
                    ? 'வருமானப் பதிவு வெற்றிகரமாக புதுப்பிக்கப்பட்டது!'
                    : 'Income updated successfully!')
                : (isTa
                    ? 'புதிய வருமானம் வெற்றிகரமாக சேர்க்கப்பட்டது!'
                    : 'Income added successfully!'),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.incomeErrorMessage ??
                (isTa
                    ? 'வருமானத்தைச் சேமிக்க முடியவில்லை'
                    : 'Could not save income'),
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.income != null;
    final isTa = context.watch<LanguageProvider>().isTamil;
    final catProv = context.watch<CategoryProvider>();
    final availableMetas = IncomeSourceMeta.fromProvider(
      catProv.incomeCategories,
    );
    final String? validSourceType = availableMetas.isEmpty
        ? null
        : (availableMetas.any((m) => m.key == _selectedSourceType)
            ? _selectedSourceType
            : availableMetas.first.key);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 30, isTamil: isTa),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isEditing
                    ? (isTa ? 'வருமானத்தைத் திருத்து' : 'Edit Income')
                    : (isTa ? 'வருமானம் சேர்க்க' : 'Add Income'),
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
        actions: [
          IconButton(
            tooltip: isTa ? 'குரல் பதிவு' : 'Voice Input',
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _isListening
                    ? const Color(0xFFFEE2E2)
                    : const Color(0xFFEDE9FE),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isListening ? Icons.mic : Icons.mic_none_rounded,
                color: _isListening ? Colors.red : AppColors.primary,
                size: 20,
              ),
            ),
            onPressed: _toggleVoiceInput,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ExpenseBackground(
        showFloatingElements: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isListening) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF5FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isTa
                                ? 'கேட்கிறது... தமிழில் பேசுங்கள் (எ.கா: "சம்பளம் 45000", "விற்பனை 12000")'
                                : 'Listening... Speak in English (e.g. "Salary 45000", "Sales 12000")',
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
                ],

                // Top Amount Hero Card (Matches AddEditExpenseScreen 100%)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 22,
                  ),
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
                  child: Column(
                    children: [
                      Text(
                        isTa
                            ? 'வருமான தொகையை உள்ளிடவும்'
                            : 'Enter Income Amount',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountController,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          letterSpacing: -1,
                        ),
                        decoration: const InputDecoration(
                          prefixText: '₹ ',
                          prefixStyle: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16A34A),
                          ),
                          hintText: '0.00',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          fillColor: Colors.transparent,
                        ),
                        validator: (value) {
                          final amount = double.tryParse(value?.trim() ?? '');
                          if (amount == null || amount <= 0) {
                            return AppStrings.pleaseEnterAmount(isTa);
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Form Details Card (Matches AddEditExpenseScreen 100%)
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Income Source / Title Input
                      TextFormField(
                        controller: _sourceController,
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: isTa
                              ? 'வருமான விவரம் / மூலம்'
                              : 'Income Title / Source',
                          hintText: isTa
                              ? 'எ.கா: மாத சம்பளம், விற்பனை, ப்ராஜெக்ட்'
                              : 'e.g. Monthly Salary, Store Sales, Client Project',
                          prefixIcon: const Icon(
                            Icons.edit_note_rounded,
                            color: AppColors.primary,
                          ),
                          suffixIcon: IconButton(
                            tooltip: isTa
                                ? 'தமிழில் பேசவும்'
                                : 'Speak to input income',
                            icon: const Icon(
                              Icons.mic,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            onPressed: _toggleVoiceInput,
                          ),
                          fillColor: const Color(0xFFF9F8FE),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? (isTa
                                    ? 'தயவுசெய்து வருமான மூலத்தை உள்ளிடவும்'
                                    : 'Please enter an income source')
                                : null,
                      ),
                      const SizedBox(height: 18),

                      // Income Category Type Dropdown (Strictly from live DB income categories)
                      if (availableMetas.isNotEmpty) ...[
                        Text(
                          isTa ? 'வருமான வகை' : 'Income Category',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F8FE),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: validSourceType,
                              items: availableMetas.map((meta) {
                                return DropdownMenuItem<String>(
                                  value: meta.key,
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: meta.color.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          meta.icon,
                                          color: meta.color,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          meta.label(isTa),
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final meta = availableMetas
                                      .firstWhere((m) => m.key == val);
                                  setState(() {
                                    _selectedSourceType = val;
                                    if (_sourceController.text.trim().isEmpty ||
                                        availableMetas.any(
                                          (p) =>
                                              p.enLabel ==
                                                  _sourceController.text.trim() ||
                                              p.taLabel ==
                                                  _sourceController.text.trim(),
                                        )) {
                                      _sourceController.text = meta.label(isTa);
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // Date Picker Card (Matches AddEditExpenseScreen)
                      GestureDetector(
                        onTap: _chooseDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F8FE),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.dateLabel(isTa),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    AppStrings.formatFullDate(_date, isTa),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Received Via / Payment Method ChoiceChips (Matches AddEditExpenseScreen)
                      Text(
                        isTa ? 'பெறும் முறை' : 'Received Via (Payment Mode)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _paymentMethods.map((mode) {
                          final isSelected = _paymentMethod == mode;
                          return ChoiceChip(
                            label: Text(AppStrings.paymentMethod(mode, isTa)),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: const Color(0xFFF9F8FE),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.cardBorder,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 12,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _paymentMethod = mode);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Notes Input (Matches AddEditExpenseScreen)
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: AppStrings.notesLabel(isTa),
                          hintText: AppStrings.notesHint(isTa),
                          prefixIcon: const Icon(
                            Icons.notes_rounded,
                            color: AppColors.primary,
                          ),
                          fillColor: const Color(0xFFF9F8FE),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Submit Button (Matches AddEditExpenseScreen)
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isEditing
                                ? (isTa
                                    ? 'வருமானத்தைப் புதுப்பிக்கவும்'
                                    : 'Update Income')
                                : (isTa
                                    ? 'வருமானத்தைச் சேமிக்கவும்'
                                    : 'Save Income'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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
  }
}
