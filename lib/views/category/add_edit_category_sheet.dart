import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/voice_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/icon_helper.dart';
import '../../widgets/thanvibiz_logo.dart';

class AddEditCategorySheet extends StatefulWidget {
  final CategoryModel? category;
  final String categoryType; // 'expense' or 'income'

  const AddEditCategorySheet({
    super.key,
    this.category,
    this.categoryType = 'expense',
  });

  @override
  State<AddEditCategorySheet> createState() => _AddEditCategorySheetState();
}

class _AddEditCategorySheetState extends State<AddEditCategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _budgetController;

  late String _selectedIcon;
  late Color _selectedColor;

  final VoiceService _voiceService = VoiceService();
  bool _isListening = false;
  String _voiceStatusText = '';

  bool get _isIncome =>
      (widget.category?.type ?? widget.categoryType) == 'income';

  @override
  void initState() {
    super.initState();
    final cat = widget.category;
    final isTa = Provider.of<LanguageProvider>(context, listen: false).isTamil;
    _nameController = TextEditingController(
      text: cat != null ? AppStrings.categoryName(cat.name, isTa) : '',
    );
    _budgetController = TextEditingController(
      text: cat != null && cat.budgetLimit > 0
          ? cat.budgetLimit.toStringAsFixed(0)
          : '',
    );
    _selectedIcon = cat?.icon ?? (_isIncome ? 'payments' : 'restaurant');
    _selectedColor = cat != null
        ? IconHelper.parseColor(cat.color)
        : (_isIncome
            ? const Color(0xFF10B981)
            : IconHelper.availableColors.first);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    _voiceService.stopListening();
    super.dispose();
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _voiceService.stopListening();
      setState(() {
        _isListening = false;
        _voiceStatusText = '';
      });
      return;
    }

    final langProv = context.read<LanguageProvider>();
    final isTamil = langProv.isTamil;
    final locale = isTamil
        ? await _voiceService.getTamilLocaleId()
        : await _voiceService.getEnglishLocaleId();

    setState(() {
      _isListening = true;
      _voiceStatusText = isTamil
          ? (_isIncome
              ? 'கேட்கிறது... வருமான வகையை தமிழில் பேசுங்கள் (எ.கா: சம்பளம், விற்பனை)'
              : 'கேட்கிறது... வகைப் பெயரை தமிழில் பேசுங்கள் (எ.கா: உணவு, ஜிம்)')
          : (_isIncome
              ? 'Listening... Speak income category (e.g. Salary, Business)'
              : 'Listening... Speak category in English (e.g. Food, Gym)');
    });

    try {
      await _voiceService.startListening(
        localeId: locale,
        onResult: (text) {
          if (!mounted || text.isEmpty) return;
          _applyVoiceCategory(text, isTamil ? 'ta' : 'en');
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _voiceStatusText = '';
        });
      }
    }
  }

  void _applyVoiceCategory(
    String text,
    String lang, {
    String? customIcon,
    String? customColorHex,
  }) {
    final parsed = VoiceService.parseVoiceCategory(text, lang: lang);
    setState(() {
      _nameController.text = parsed.categoryName;
      _selectedIcon = customIcon ?? parsed.icon;
      _selectedColor =
          IconHelper.parseColor(customColorHex ?? parsed.color);
      if (parsed.budgetLimit > 0) {
        _budgetController.text = parsed.budgetLimit.toStringAsFixed(0);
      }
      _isListening = false;
      _voiceStatusText = lang == 'ta'
          ? 'பேசியது: "$text" ➔ வகை: "${parsed.categoryName}" (தமிழில்)'
          : 'Spoken: "$text" ➔ Category: "${parsed.categoryName}" (English)';
    });
    _voiceService.stopListening();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final catProv = context.read<CategoryProvider>();
    final auth = context.read<AuthProvider>();
    final langProv = context.read<LanguageProvider>();
    final isTamil = langProv.isTamil;

    final budget = double.tryParse(_budgetController.text.trim()) ?? 0.0;
    final isEditing = widget.category != null;

    final categoryItem = CategoryModel(
      id: widget.category?.id ?? 0,
      userId: auth.currentUser?.id ?? 1,
      name: _nameController.text.trim(),
      icon: _selectedIcon,
      color: IconHelper.colorToHex(_selectedColor),
      type: _isIncome ? 'income' : 'expense',
      budgetLimit: budget,
    );

    bool success;
    if (isEditing) {
      success = await catProv.updateCategory(categoryItem);
    } else {
      success = await catProv.addCategory(
        categoryItem,
        userId: auth.currentUser?.id ?? 1,
      );
    }

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTamil
                ? (isEditing
                    ? 'வகை புதுப்பிக்கப்பட்டது: ${categoryItem.name}'
                    : 'வகை உருவாக்கப்பட்டது: ${categoryItem.name}')
                : (isEditing
                    ? 'Category updated: ${categoryItem.name}'
                    : 'Category created: ${categoryItem.name}'),
          ),
          backgroundColor: AppColors.success,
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
    final isEditing = widget.category != null;
    final langProv = context.watch<LanguageProvider>();
    final isTamil = langProv.isTamil;

    final sheetTitle = _isIncome
        ? (isEditing
            ? (isTamil ? 'வருமான வகையை மாற்று' : 'Edit Income Category')
            : (isTamil ? 'புதிய வருமான வகை சேர்க்க' : 'Add Income Category'))
        : (isEditing
            ? (isTamil ? 'வகையை மாற்று' : 'Edit Category')
            : (isTamil ? 'புதிய வகை சேர்க்க' : 'Add Category'));

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A6C5CE7),
            blurRadius: 30,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ThanvibizLogo.appBarBadge(
                    context,
                    size: 28,
                    isTamil: isTamil,
                    allowTapToChange: false,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sheetTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          isTamil
                              ? 'தமிழில் பேசினால் தமிழில் சேர்க்கப்படும்'
                              : 'Speak in English ➔ Added in English',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      // Language Toggle Badge
                      GestureDetector(
                        onTap: () {
                          langProv.setLanguage(isTamil ? 'en' : 'ta');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F0FF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFDDD6FE)),
                          ),
                          child: Row(
                            children: [
                              Text(isTamil ? '🇮🇳 ' : '🌐 '),
                              Text(
                                isTamil ? 'தமிழ்' : 'English',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Voice Status Banner if active or just recognized
              if (_voiceStatusText.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF5FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDDD6FE)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isListening ? Icons.mic : Icons.check_circle_outline,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _voiceStatusText,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5B21B6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Category Name with Mic Button
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: _isIncome
                      ? (isTamil
                          ? 'வருமான வகைப் பெயர் (தமிழ்)'
                          : 'Income Category Name (English)')
                      : (isTamil
                          ? 'வகைப் பெயர் (தமிழ்)'
                          : 'Category Name (English)'),
                  hintText: _isIncome
                      ? (isTamil
                          ? 'எ.கா: மாத சம்பளம், வணிகம், வாடகை'
                          : 'e.g. Monthly Salary, Business Sales, Freelance')
                      : (isTamil
                          ? 'எ.கா: உணவு & உணவகம், ஜிம், மளிகை'
                          : 'e.g. Gym & Fitness, Groceries, Rent'),
                  prefixIcon: const Icon(
                    Icons.label_outline,
                    color: AppColors.primary,
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isListening)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else
                        IconButton(
                          tooltip: isTamil
                              ? 'தமிழில் பேச தட்டவும்'
                              : 'Speak category in English',
                          icon: const Icon(
                            Icons.mic_rounded,
                            color: AppColors.primary,
                          ),
                          onPressed: _toggleVoiceInput,
                        ),
                    ],
                  ),
                  fillColor: const Color(0xFFF9F8FE),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? (isTamil
                        ? 'தயவுசெய்து வகைப் பெயரை உள்ளிடவும்'
                        : 'Please enter a category name')
                    : null,
              ),
              const SizedBox(height: 10),

              // Voice Shortcut Chips
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _isIncome
                      ? (isTamil
                          ? [
                              _buildVoiceChip(
                                'மாத சம்பளம்',
                                'மாத சம்பளம் 50000',
                                'ta',
                                icon: 'payments',
                                colorHex: '#10B981',
                              ),
                              _buildVoiceChip(
                                'வணிகம் & விற்பனை',
                                'வணிகம் & விற்பனை 30000',
                                'ta',
                                icon: 'storefront',
                                colorHex: '#6366F1',
                              ),
                              _buildVoiceChip(
                                'ஃப்ரீலான்ஸ்',
                                'ஃப்ரீலான்ஸ் 20000',
                                'ta',
                                icon: 'laptop_mac',
                                colorHex: '#06B6D4',
                              ),
                              _buildVoiceChip(
                                'வாடகை வருமானம்',
                                'வாடகை வருமானம் 15000',
                                'ta',
                                icon: 'home',
                                colorHex: '#8B5CF6',
                              ),
                              _buildVoiceChip(
                                'முதலீடு & வட்டி',
                                'முதலீடு & வட்டி 10000',
                                'ta',
                                icon: 'trending_up',
                                colorHex: '#F59E0B',
                              ),
                              _buildVoiceChip(
                                'போனஸ்',
                                'போனஸ் 5000',
                                'ta',
                                icon: 'card_giftcard',
                                colorHex: '#EC4899',
                              ),
                            ]
                          : [
                              _buildVoiceChip(
                                'Monthly Salary',
                                'Monthly Salary 50000',
                                'en',
                                icon: 'payments',
                                colorHex: '#10B981',
                              ),
                              _buildVoiceChip(
                                'Business & Sales',
                                'Business & Sales 30000',
                                'en',
                                icon: 'storefront',
                                colorHex: '#6366F1',
                              ),
                              _buildVoiceChip(
                                'Freelance & Project',
                                'Freelance & Project 20000',
                                'en',
                                icon: 'laptop_mac',
                                colorHex: '#06B6D4',
                              ),
                              _buildVoiceChip(
                                'Rental Income',
                                'Rental Income 15000',
                                'en',
                                icon: 'home',
                                colorHex: '#8B5CF6',
                              ),
                              _buildVoiceChip(
                                'Investment',
                                'Investment 10000',
                                'en',
                                icon: 'trending_up',
                                colorHex: '#F59E0B',
                              ),
                              _buildVoiceChip(
                                'Bonus & Commission',
                                'Bonus 5000',
                                'en',
                                icon: 'card_giftcard',
                                colorHex: '#EC4899',
                              ),
                            ])
                      : (isTamil
                          ? [
                              _buildVoiceChip(
                                'உணவு & உணவகம்',
                                'சாப்பாடு 5000',
                                'ta',
                              ),
                              _buildVoiceChip(
                                'ஜிம் & உடற்பயிற்சி',
                                'ஜிம் 1500',
                                'ta',
                              ),
                              _buildVoiceChip(
                                'மளிகை & தேவைகள்',
                                'மளிகை 4000',
                                'ta',
                              ),
                              _buildVoiceChip(
                                'வீட்டு வாடகை',
                                'வாடகை 8000',
                                'ta',
                              ),
                              _buildVoiceChip(
                                'கோவில் & காணிக்கை',
                                'கோவில்',
                                'ta',
                              ),
                              _buildVoiceChip(
                                'தோட்டம் & பராமரிப்பு',
                                'தோட்டம்',
                                'ta',
                              ),
                            ]
                          : [
                              _buildVoiceChip(
                                'Food & Dining',
                                'Food & Dining 5000',
                                'en',
                              ),
                              _buildVoiceChip(
                                'Gym & Fitness',
                                'Gym & Fitness 1500',
                                'en',
                              ),
                              _buildVoiceChip(
                                'Groceries',
                                'Groceries 4000',
                                'en',
                              ),
                              _buildVoiceChip(
                                'Rent & Housing',
                                'Rent 8000',
                                'en',
                              ),
                              _buildVoiceChip(
                                'Temple Donation',
                                'Temple Donation',
                                'en',
                              ),
                              _buildVoiceChip(
                                'Gardening',
                                'Gardening 500',
                                'en',
                              ),
                            ]),
                ),
              ),
              const SizedBox(height: 16),

              // Budget / Target Limit
              TextFormField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: _isIncome
                      ? (isTamil
                          ? 'மாதாந்திர வருமான இலக்கு (விருப்பம்)'
                          : 'Monthly Income Target / Goal (Optional)')
                      : (isTamil
                          ? 'மாதாந்திர பட்ஜெட் வரம்பு (விருப்பம்)'
                          : 'Monthly Budget Limit (Optional)'),
                  hintText: isTamil ? 'எ.கா: 50000' : 'e.g. 50000',
                  prefixIcon: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.primary,
                  ),
                  prefixText: '₹ ',
                  fillColor: const Color(0xFFF9F8FE),
                ),
              ),
              const SizedBox(height: 20),

              // Select Icon
              Text(
                isTamil ? 'ஐகானைத் தேர்ந்தெடுக்கவும்' : 'Choose Icon',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: IconHelper.availableIcons.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final iconKey = IconHelper.availableIcons[idx];
                    final isSelected = _selectedIcon == iconKey;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIcon = iconKey),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFEDE9FE)
                              : const Color(0xFFF9F8FE),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.cardBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Icon(
                          IconHelper.getIcon(iconKey),
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Select Color
              Text(
                isTamil ? 'தீம் நிறம்' : 'Theme Color',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: IconHelper.availableColors.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final col = IconHelper.availableColors[idx];
                    final isSelected = _selectedColor.value == col.value;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = col),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: col,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected ? Colors.black87 : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 20,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isEditing
                        ? (isTamil ? 'மாற்றங்களைச் சேமி' : 'Save Changes')
                        : (_isIncome
                            ? (isTamil
                                ? 'வருமான வகையைச் சேமி'
                                : 'Create Income Category')
                            : (isTamil
                                ? 'வகையைச் சேமி (தமிழ்)'
                                : 'Create Category (English)')),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceChip(
    String label,
    String phrase,
    String lang, {
    String? icon,
    String? colorHex,
  }) {
    return GestureDetector(
      onTap: () => _applyVoiceCategory(
        phrase,
        lang,
        customIcon: icon,
        customColorHex: colorHex,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE9D5FF)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic, size: 12, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF6D28D9),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
