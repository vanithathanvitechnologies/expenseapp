import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/category_model.dart';
import '../../models/expense_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/voice_service.dart';
import '../../services/tamil_translator.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/icon_helper.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final ExpenseModel? expense;
  final List<CategoryModel> categories;
  final int? initialCategoryId;

  const AddEditExpenseScreen({
    super.key,
    this.expense,
    required this.categories,
    this.initialCategoryId,
  });

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;

  int? _selectedCategoryId;
  late DateTime _selectedDate;
  String _selectedPayment = 'Cash';

  final VoiceService _voiceService = VoiceService();
  bool _isListening = false;

  final List<String> _paymentMethods = [
    'Cash',
    'UPI/GPay',
    'Credit Card',
    'Debit Card',
    'Net Banking',
  ];

  @override
  void initState() {
    super.initState();
    final exp = widget.expense;
    final isTa = Provider.of<LanguageProvider>(context, listen: false).isTamil;
    _titleController = TextEditingController(
      text: exp != null ? AppStrings.expenseTitle(exp.title, isTa) : '',
    );
    _amountController = TextEditingController(
      text: exp != null ? (exp.amount % 1 == 0 ? exp.amount.toInt().toString() : exp.amount.toString()) : '',
    );
    _notesController = TextEditingController(
      text: exp?.notes != null ? AppStrings.expenseNotes(exp!.notes!, isTa) : '',
    );

    final catList = Provider.of<CategoryProvider>(context, listen: false).categories;
    final availableCats = catList.isNotEmpty ? catList : widget.categories;
    _selectedCategoryId = exp?.categoryId ??
        widget.initialCategoryId ??
        (availableCats.isNotEmpty ? availableCats.first.id : null);
    _selectedDate = exp?.expenseDate ?? DateTime.now();
    _selectedPayment = exp?.paymentMethod ?? 'Cash';
  }

  @override
  void dispose() {
    _titleController.dispose();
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

    final langProv = context.read<LanguageProvider>();
    final isTa = langProv.isTamil;
    final locale = isTa
        ? await _voiceService.getTamilLocaleId()
        : await _voiceService.getEnglishLocaleId();

    setState(() => _isListening = true);

    try {
      await _voiceService.startListening(
        localeId: locale,
        onResult: (text) {
          if (!mounted || text.isEmpty) return;
          _applyVoiceExpense(text, isTa ? 'ta' : 'en');
        },
      );
    } catch (_) {
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _applyVoiceExpense(String text, String lang) {
    final parsed = VoiceService.parseVoiceText(text, widget.categories, lang: lang);
    final isTa = lang == 'ta';

    setState(() {
      if (parsed.amount > 0) {
        _amountController.text = parsed.amount % 1 == 0
            ? parsed.amount.toInt().toString()
            : parsed.amount.toString();
      }
      _titleController.text = parsed.title;
      _selectedPayment = parsed.paymentMethod;

      // Find matching category ID
      if (parsed.categoryId > 0) {
        _selectedCategoryId = parsed.categoryId;
      } else {
        final match = widget.categories.firstWhere(
          (c) => c.name.toLowerCase().contains(parsed.categoryName.toLowerCase().split(' ')[0]),
          orElse: () => widget.categories.isNotEmpty ? widget.categories.first : CategoryModel(id: 1, name: 'General'),
        );
        _selectedCategoryId = match.id;
      }

      if (_notesController.text.isEmpty) {
        _notesController.text = isTa ? 'குரல் பதிவு ("$text")' : 'Voice input ("$text")';
      }
      _isListening = false;
    });

    _voiceService.stopListening();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.voiceFilled(parsed.title, parsed.amount, isTa)),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveExpense() async {
    final langProv = context.read<LanguageProvider>();
    final catProv = context.read<CategoryProvider>();
    final availableCategories = catProv.categories.isNotEmpty ? catProv.categories : widget.categories;
    final isTa = langProv.isTamil;

    if (!_formKey.currentState!.validate()) return;
    final resolvedCategoryId = availableCategories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : (availableCategories.isNotEmpty ? availableCategories.first.id : _selectedCategoryId);
    if (resolvedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.pleaseSelectCategory(isTa))),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final expProv = context.read<ExpenseProvider>();

    final double amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final isEditing = widget.expense != null;

    final expenseItem = ExpenseModel(
      id: widget.expense?.id ?? 0,
      userId: auth.currentUser?.id ?? 1,
      categoryId: resolvedCategoryId,
      title: _titleController.text.trim(),
      amount: amount,
      expenseDate: _selectedDate,
      expenseTime: DateFormat('HH:mm:ss').format(DateTime.now()),
      paymentMethod: _selectedPayment,
      notes: _notesController.text.trim(),
      isVoiceEntry: widget.expense?.isVoiceEntry ?? false,
      voiceRawText: widget.expense?.voiceRawText,
    );

    bool success;
    if (isEditing) {
      success = await expProv.updateExpense(expenseItem);
    } else {
      success = await expProv.addExpense(expenseItem, categories: availableCategories);
    }

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? AppStrings.expenseUpdatedSuccess(isTa) : AppStrings.expenseAddedSuccess(isTa)),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            expProv.errorMessage ??
                (isTa
                    ? 'செலவை சேமிக்க முடியவில்லை. இணைய இணைப்பை சரிபார்க்கவும்.'
                    : 'Could not save expense. Please check your internet connection.'),
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    final langProv = context.watch<LanguageProvider>();
    final catProv = context.watch<CategoryProvider>();
    final availableCategories = catProv.categories.isNotEmpty ? catProv.categories : widget.categories;
    final validSelectedCategoryId = availableCategories.any((c) => c.id == _selectedCategoryId)
        ? _selectedCategoryId
        : (availableCategories.isNotEmpty ? availableCategories.first.id : null);
    final isTa = langProv.isTamil;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 30, isTamil: isTa),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isEditing ? AppStrings.editExpenseTitle(isTa) : AppStrings.addExpenseTitle(isTa),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19, color: AppColors.textPrimary),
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
                color: _isListening ? const Color(0xFFFEE2E2) : const Color(0xFFEDE9FE),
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
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isTa
                                ? 'கேட்கிறது... தமிழில் பேசுங்கள் (எ.கா: "சாப்பாடு 150", "பெட்ரோல் 500")'
                                : 'Listening... Speak in English (e.g. "Petrol 200", "Lunch 350")',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Top Amount Hero Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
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
                        isTa ? 'செலவு தொகையை உள்ளிடவும்' : 'Enter Amount',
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
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                          letterSpacing: -1,
                        ),
                        decoration: const InputDecoration(
                          prefixText: '₹ ',
                          prefixStyle: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: AppColors.primary),
                          hintText: '0.00',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          fillColor: Colors.transparent,
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return AppStrings.pleaseEnterAmount(isTa);
                          if (double.tryParse(v) == null || double.parse(v) <= 0) return AppStrings.pleaseEnterAmount(isTa);
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Form Details Card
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
                      // Title Input
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: AppStrings.expenseTitleLabel(isTa),
                          hintText: AppStrings.expenseTitleHint(isTa),
                          prefixIcon: const Icon(Icons.edit_note_rounded, color: AppColors.primary),
                          suffixIcon: IconButton(
                            tooltip: isTa ? 'தமிழில் பேசவும்' : 'Speak to input title',
                            icon: const Icon(Icons.mic, color: AppColors.primary, size: 20),
                            onPressed: _toggleVoiceInput,
                          ),
                          fillColor: const Color(0xFFF9F8FE),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? AppStrings.pleaseEnterTitle(isTa) : null,
                      ),
                      const SizedBox(height: 18),

                      // Category Dropdown
                      Text(
                        AppStrings.categoryLabel(isTa),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9F8FE),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: validSelectedCategoryId,
                            items: availableCategories.map((cat) {
                              final color = IconHelper.parseColor(cat.color);
                              return DropdownMenuItem<int>(
                                value: cat.id,
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: color.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(IconHelper.getIcon(cat.icon), color: color, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        AppStrings.categoryName(cat.name, isTa),
                                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedCategoryId = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Date Picker
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F8FE),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 20, color: AppColors.primary),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(AppStrings.dateLabel(isTa), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                  Text(
                                    AppStrings.formatFullDate(_selectedDate, isTa),
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Payment Method
                      Text(
                        AppStrings.paymentMethodLabel(isTa),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _paymentMethods.map((mode) {
                          final isSelected = _selectedPayment == mode;
                          return ChoiceChip(
                            label: Text(AppStrings.paymentMethod(mode, isTa)),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: const Color(0xFFF9F8FE),
                            side: BorderSide(color: isSelected ? AppColors.primary : AppColors.cardBorder),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _selectedPayment = mode);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Notes Input
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: AppStrings.notesLabel(isTa),
                          hintText: AppStrings.notesHint(isTa),
                          prefixIcon: const Icon(Icons.notes_rounded, color: AppColors.primary),
                          fillColor: const Color(0xFFF9F8FE),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saveExpense,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isEditing ? AppStrings.updateExpenseBtn(isTa) : AppStrings.saveExpenseBtn(isTa),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
