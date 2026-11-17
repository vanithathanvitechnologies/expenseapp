import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../models/expense_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/storage_service.dart';
import '../../services/voice_service.dart';
import '../../services/tamil_translator.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/icon_helper.dart';
import '../../widgets/thanvibiz_logo.dart';

class VoiceExpenseSheet extends StatefulWidget {
  const VoiceExpenseSheet({super.key});

  @override
  State<VoiceExpenseSheet> createState() => _VoiceExpenseSheetState();
}

class _VoiceExpenseSheetState extends State<VoiceExpenseSheet> with SingleTickerProviderStateMixin {
  final VoiceService _voiceService = VoiceService();
  String _spokenText = '';
  bool _isListening = false;
  bool _isSubmitting = false;
  ParsedVoiceExpense? _parsedResult;
  late AnimationController _animController;

  // Selected language: 'en' (English - Default) or 'ta' (Tamil)
  String _selectedLanguage = 'en';

  final List<Map<String, String>> _sampleVoicePhrases = [
    // English Phrases (Default)
    {'text': 'Employee salary 25000 bank', 'lang': 'en', 'label': 'Salary 25000 ➔ Staff'},
    {'text': 'Staff allowance 500 cash', 'lang': 'en', 'label': 'Allowance 500 ➔ Staff'},
    {'text': 'Petrol 200 rupees cash', 'lang': 'en', 'label': 'Petrol 200 ➔ Transport'},
    {'text': 'Lunch biryani 350 gpay', 'lang': 'en', 'label': 'Biryani 350 ➔ Food'},
    {'text': 'Groceries 1200 upi', 'lang': 'en', 'label': 'Groceries 1200 ➔ Daily'},
    {'text': 'Electricity bill 650 gpay', 'lang': 'en', 'label': 'Electricity 650 ➔ Bills'},
    {'text': 'Gym membership 1500', 'lang': 'en', 'label': '✨ Gym 1500 (New Cat)'},
    {'text': 'Temple donation 500 upi', 'lang': 'en', 'label': '✨ Donation 500 (New Cat)'},
    {'text': 'House rent 8000', 'lang': 'en', 'label': '✨ Rent 8000 (New Cat)'},
    {'text': 'Doctor medicine 350 cash', 'lang': 'en', 'label': 'Medicine 350 ➔ Medical'},

    // Tamil Phrases
    {'text': 'பணியாளர் சம்பளம் 25000 வங்கி', 'lang': 'ta', 'label': 'சம்பளம் 25000 ➔ பணியாளர்'},
    {'text': 'பணியாளர் படி 500 ரொக்கம்', 'lang': 'ta', 'label': 'படி 500 ➔ பணியாளர்'},
    {'text': 'சாப்பாடு மற்றும் டீ 150 ரூபாய் ஜிபே', 'lang': 'ta', 'label': 'சாப்பாடு 150 ➔ உணவு'},
    {'text': 'பெட்ரோல் ஐந்நூறு ரூபாய் ரொக்கம்', 'lang': 'ta', 'label': 'பெட்ரோல் 500 ➔ போக்குவரத்து'},
    {'text': 'ஜிம் 1500 ஜிபே', 'lang': 'ta', 'label': '✨ ஜிம் 1500 ➔ உடற்பயிற்சி'},
    {'text': 'கோவில் காணிக்கை 200', 'lang': 'ta', 'label': '✨ கோவில் 200 ➔ காணிக்கை'},
    {'text': 'வாடகை எட்டாயிரம்', 'lang': 'ta', 'label': '✨ வாடகை 8000 ➔ வீட்டு வாடகை'},
    {'text': 'மளிகை 1200 ஜிபே', 'lang': 'ta', 'label': 'மளிகை 1200 ➔ மளிகை'},
    {'text': 'மருந்து 350 ரொக்கம்', 'lang': 'ta', 'label': 'மருந்து 350 ➔ மருத்துவம்'},
    {'text': 'கரண்ட் பில் 650 ஜிபே', 'lang': 'ta', 'label': 'கரண்ட் பில் 650 ➔ பில்கள்'},
    {'text': 'புக்ஸ் 350', 'lang': 'ta', 'label': '✨ புக்ஸ் 350 ➔ படிப்பு'},
    {'text': 'தோட்டம் 400', 'lang': 'ta', 'label': '✨ தோட்டம் 400 ➔ தோட்டம்'},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _loadPreferredLanguageAndStart();
  }

  Future<void> _loadPreferredLanguageAndStart() async {
    try {
      final savedLang = await StorageService.getLanguage();
      if (mounted) {
        setState(() {
          _selectedLanguage = savedLang;
        });
        _startRecording();
      }
    } catch (_) {
      if (mounted) _startRecording();
    }
  }

  Future<void> _changeLanguage(String lang) async {
    if (_selectedLanguage == lang) return;
    setState(() {
      _selectedLanguage = lang;
      _spokenText = '';
      _parsedResult = null;
    });

    try {
      await StorageService.setLanguage(lang);
      if (mounted) {
        context.read<LanguageProvider>().setLanguage(lang);
      }
    } catch (_) {}

    if (_isListening) {
      await _stopRecording();
    }
    await _startRecording();
  }

  @override
  void dispose() {
    _animController.dispose();
    _voiceService.stopListening();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final catProv = context.read<CategoryProvider>();

    String? targetLocale;
    if (_selectedLanguage == 'ta') {
      targetLocale = await _voiceService.getTamilLocaleId();
    } else {
      targetLocale = await _voiceService.getEnglishLocaleId();
    }

    setState(() {
      _isListening = true;
      _spokenText = _selectedLanguage == 'ta'
          ? 'கேட்கிறது... தமிழில் பேசுங்கள்'
          : 'Listening... Speak in English';
    });

    try {
      await _voiceService.startListening(
        localeId: targetLocale,
        onResult: (text) {
          if (!mounted) return;
          setState(() {
            _spokenText = text;
            _parsedResult = VoiceService.parseVoiceText(
              text,
              catProv.categories,
              lang: _selectedLanguage,
            );
          });
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isListening = false;
          _spokenText = _selectedLanguage == 'ta'
              ? 'மைக் தட்டவும் அல்லது கீழே உள்ள மாதிரியைத் தேர்ந்தெடுக்கவும்'
              : 'Tap mic or select an example below';
        });
      }
    }
  }

  Future<void> _stopRecording() async {
    await _voiceService.stopListening();
    setState(() {
      _isListening = false;
    });
  }

  void _applySamplePhrase(String phrase) {
    final catProv = context.read<CategoryProvider>();
    setState(() {
      _spokenText = phrase;
      _parsedResult = VoiceService.parseVoiceText(
        phrase,
        catProv.categories,
        lang: _selectedLanguage,
      );
      _isListening = false;
    });
    _voiceService.stopListening();
  }

  Future<void> _saveVoiceExpense() async {
    if (_parsedResult == null || _parsedResult!.amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedLanguage == 'ta'
                ? 'செலவு தொகையுடன் பேசுங்கள் (எ.கா: பெட்ரோல் 200)'
                : 'Please speak or select a valid expense with amount (e.g., Petrol 200)',
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final auth = context.read<AuthProvider>();
    final catProv = context.read<CategoryProvider>();
    final expProv = context.read<ExpenseProvider>();
    final userId = auth.currentUser?.id ?? 1;

    int finalCategoryId = _parsedResult!.categoryId;
    String finalCategoryName = _parsedResult!.categoryName;
    bool wasNewCategoryAdded = false;

    // 1. If this is a newly detected category, automatically create & add it in the selected language!
    if (_parsedResult!.isNewCategory) {
      final newCategory = CategoryModel(
        id: 0,
        userId: userId,
        name: _parsedResult!.categoryName,
        icon: _parsedResult!.suggestedCategoryIcon ?? 'category',
        color: _parsedResult!.suggestedCategoryColor ?? '#8B5CF6',
        type: 'expense',
        budgetLimit: 5000.0,
      );

      final createdCat = await catProv.createCategory(newCategory, userId: userId);
      if (createdCat != null) {
        finalCategoryId = createdCat.id;
        finalCategoryName = createdCat.name;
        wasNewCategoryAdded = true;
      }
    }

    // 2. Create and submit the Expense in selected language (Tamil / English)
    final expense = ExpenseModel(
      id: 0,
      userId: userId,
      categoryId: finalCategoryId,
      title: _parsedResult!.title,
      amount: _parsedResult!.amount,
      expenseDate: DateTime.now(),
      expenseTime: "${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}:00",
      paymentMethod: _parsedResult!.paymentMethod,
      notes: wasNewCategoryAdded
          ? (_selectedLanguage == 'ta'
              ? 'குரல் பதிவு மூலமாக சேர்க்கப்பட்டது (புதிய வகை: "$finalCategoryName")'
              : 'Voice entry with auto-added category "$finalCategoryName"')
          : (_selectedLanguage == 'ta'
              ? 'குரல் பதிவு (பேசியது: "$_spokenText")'
              : 'Voice entry (Spoken: "$_spokenText")'),
      isVoiceEntry: true,
      voiceRawText: _spokenText,
      categoryName: finalCategoryName,
      categoryIcon: _parsedResult!.suggestedCategoryIcon,
      categoryColor: _parsedResult!.suggestedCategoryColor,
    );

    final success = await expProv.addExpense(expense);
    setState(() {
      _isSubmitting = false;
    });

    if (success && mounted) {
      Navigator.pop(context);
      final successText = _selectedLanguage == 'ta'
          ? (wasNewCategoryAdded
              ? 'தமிழில் சேமிக்கப்பட்டது: ${_parsedResult!.title} (₹${_parsedResult!.amount.toStringAsFixed(0)}) • புதிய வகை "$finalCategoryName" சேர்க்கப்பட்டது!'
              : 'தமிழில் சேமிக்கப்பட்டது: ${_parsedResult!.title} (₹${_parsedResult!.amount.toStringAsFixed(0)})')
          : (wasNewCategoryAdded
              ? 'Saved in English: ${_parsedResult!.title} (₹${_parsedResult!.amount.toStringAsFixed(0)}) • Added new category "$finalCategoryName"!'
              : 'Saved in English: ${_parsedResult!.title} (₹${_parsedResult!.amount.toStringAsFixed(0)})');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successText),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A6C5CE7),
            blurRadius: 30,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E1F5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: ThanvibizLogo.horizontal(
                height: 30,
                isTamil: _selectedLanguage == 'ta',
                allowTapToChange: false,
              ),
            ),
            const SizedBox(height: 10),

            Text(
              _selectedLanguage == 'ta' ? 'குரல் வழி செலவு & வகை பதிவு 🎙️' : 'Voice Expense & Category Input 🎙️',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _selectedLanguage == 'ta'
                  ? 'தமிழில் பேசுங்கள். வகைகள் மற்றும் செலவுகள் தமிழில் சேர்க்கப்படும்!'
                  : 'Speak in English. Categories & expenses are added in English!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Language Switcher Selector Pill (English Default / Tamil)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F0FF),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFDDD6FE)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => _changeLanguage('en'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: _selectedLanguage == 'en' ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _selectedLanguage == 'en'
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            const Text('🌐 ', style: TextStyle(fontSize: 13)),
                            Text(
                              _selectedLanguage == 'ta' ? 'ஆங்கிலம்' : 'English (Default)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _selectedLanguage == 'en' ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _changeLanguage('ta'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: _selectedLanguage == 'ta' ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _selectedLanguage == 'ta'
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            const Text('🇮🇳 ', style: TextStyle(fontSize: 13)),
                            Text(
                              _selectedLanguage == 'ta' ? 'தமிழ்' : 'தமிழ் (Tamil)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _selectedLanguage == 'ta' ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Glowing Mic Circle Button
            GestureDetector(
              onTap: () {
                if (_isListening) {
                  _stopRecording();
                } else {
                  _startRecording();
                }
              },
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_isListening) ...[
                        Container(
                          width: 105 + (18 * _animController.value),
                          height: 105 + (18 * _animController.value),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF6C5CE7).withOpacity(0.15 * (1 - _animController.value)),
                          ),
                        ),
                        Container(
                          width: 90 + (10 * _animController.value),
                          height: 90 + (10 * _animController.value),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF7C3AED).withOpacity(0.2 * (1 - _animController.value)),
                          ),
                        ),
                      ],
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _isListening
                  ? (_selectedLanguage == 'ta' ? 'கேட்கிறது... தட்டினால் நிற்கும்' : 'Listening... Tap to stop')
                  : (_selectedLanguage == 'ta' ? 'பேச தொடங்குவதற்கு தட்டவும்' : 'Tap to start recording'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: _isListening ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),

            // Spoken Transcript Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FD),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isListening ? AppColors.primary : AppColors.cardBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedLanguage == 'ta' ? 'பேசிய வார்த்தைகள்:' : 'Spoken Transcript:',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _selectedLanguage == 'ta' ? '🇮🇳 தமிழ் முறை' : '🌐 English Mode',
                          style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _spokenText.isEmpty
                        ? (_selectedLanguage == 'ta'
                            ? '"பெட்ரோல் 500" அல்லது "சாப்பாடு 150"'
                            : '"Petrol 200" or "Lunch 350"')
                        : '"$_spokenText"',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Parsed Live Result Card
            if (_parsedResult != null && _parsedResult!.amount > 0) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8FF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFDDD6FE)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  _selectedLanguage == 'ta' ? 'தமிழ் செலவு விவரம்' : 'English Expense Output',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0E7FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _selectedLanguage == 'ta' ? '🇮🇳 தமிழ்' : '🌐 English',
                                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF4338CA)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _selectedLanguage == 'ta' ? 'சேமிக்க தயார்' : 'Ready to Submit',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFFE5E1F5), height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _parsedResult!.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_selectedLanguage == 'ta' ? 'செலுத்தும் முறை' : 'Payment'}: ${AppStrings.paymentMethod(_parsedResult!.paymentMethod, _selectedLanguage == 'ta')}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '₹${_parsedResult!.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Category Indicator (Highlight if it's a NEW CATEGORY)
                    if (_parsedResult!.isNewCategory) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF59E0B),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                IconHelper.getIcon(_parsedResult!.suggestedCategoryIcon),
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        _selectedLanguage == 'ta' ? '✨ புதிய வகை: ' : '✨ NEW CATEGORY: ',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFFB45309),
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          _parsedResult!.categoryName,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF78350F),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _selectedLanguage == 'ta'
                                        ? 'உங்களுடைய வகைகளில் தானாகவே தமிழில் சேர்க்கப்படும்!'
                                        : 'Will be automatically added in English to your categories!',
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF92400E)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.category_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(
                              '${_selectedLanguage == 'ta' ? 'வகை' : 'Category'}: ${_parsedResult!.categoryName}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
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

              // Confirm Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _saveVoiceExpense,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_rounded),
                  label: Text(
                    _isSubmitting
                        ? (_selectedLanguage == 'ta' ? 'சேமிக்கப்படுகிறது...' : 'Saving Expense...')
                        : (_selectedLanguage == 'ta'
                            ? (_parsedResult!.isNewCategory
                                ? 'உறுதி செய்து சேமி (தமிழில் புதிய வகை)'
                                : 'உறுதி செய்து சேமி (தமிழில்)')
                            : (_parsedResult!.isNewCategory
                                ? 'Confirm & Add New Category (English)'
                                : 'Confirm & Save Expense (English)')),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _parsedResult!.isNewCategory ? const Color(0xFF7C3AED) : AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ] else ...[
              // Quick Test Suggestions
              Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      _selectedLanguage == 'ta' ? 'மாதிரி வாக்கியங்கள் (தொட்டு சோதிக்கவும்):' : 'Sample Phrases (Tap to test):',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sampleVoicePhrases
                    .where((item) => item['lang'] == _selectedLanguage)
                    .map((item) {
                  final isNew = item['label']!.contains('New Cat') || item['label']!.contains('✨');
                  return ActionChip(
                    label: Text(
                      item['label']!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isNew ? FontWeight.bold : FontWeight.normal,
                        color: isNew ? const Color(0xFF7C3AED) : AppColors.textPrimary,
                      ),
                    ),
                    backgroundColor: isNew ? const Color(0xFFFAF5FF) : const Color(0xFFF5F3FF),
                    side: BorderSide(color: isNew ? const Color(0xFFD8B4FE) : const Color(0xFFE9D5FF)),
                    onPressed: () => _applySamplePhrase(item['text']!),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
