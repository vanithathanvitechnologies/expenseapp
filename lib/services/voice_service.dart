import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../models/category_model.dart';
import 'tamil_translator.dart';

class ParsedVoiceExpense {
  final double amount;
  final String title;
  final int categoryId;
  final String categoryName;
  final String paymentMethod;
  final String rawText;
  final bool confidence;
  final bool isNewCategory;
  final String? suggestedCategoryIcon;
  final String? suggestedCategoryColor;

  ParsedVoiceExpense({
    required this.amount,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.paymentMethod,
    required this.rawText,
    this.confidence = true,
    this.isNewCategory = false,
    this.suggestedCategoryIcon,
    this.suggestedCategoryColor,
  });

  ParsedVoiceExpense copyWith({
    double? amount,
    String? title,
    int? categoryId,
    String? categoryName,
    String? paymentMethod,
    String? rawText,
    bool? confidence,
    bool? isNewCategory,
    String? suggestedCategoryIcon,
    String? suggestedCategoryColor,
  }) {
    return ParsedVoiceExpense(
      amount: amount ?? this.amount,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      rawText: rawText ?? this.rawText,
      confidence: confidence ?? this.confidence,
      isNewCategory: isNewCategory ?? this.isNewCategory,
      suggestedCategoryIcon: suggestedCategoryIcon ?? this.suggestedCategoryIcon,
      suggestedCategoryColor: suggestedCategoryColor ?? this.suggestedCategoryColor,
    );
  }
}

class ParsedVoiceCategory {
  final String categoryName;
  final String icon;
  final String color;
  final double budgetLimit;
  final String rawText;

  ParsedVoiceCategory({
    required this.categoryName,
    required this.icon,
    required this.color,
    this.budgetLimit = 0.0,
    required this.rawText,
  });
}

class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;
  List<stt.LocaleName> _availableLocales = [];

  bool get isListening => _speech.isListening;
  bool get isInitialized => _isInitialized;

  Future<bool> initSpeech() async {
    if (_isInitialized) return true;
    try {
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        debugPrint('Microphone permission not granted: $status');
      }

      _isInitialized = await _speech.initialize(
        onError: (val) => debugPrint('Speech error: $val'),
        onStatus: (val) => debugPrint('Speech status: $val'),
      );

      if (_isInitialized) {
        _availableLocales = await _speech.locales();
      }
      return _isInitialized;
    } catch (e) {
      debugPrint('Speech init exception: $e');
      return false;
    }
  }

  Future<String?> getTamilLocaleId() async {
    await initSpeech();
    for (final loc in _availableLocales) {
      final id = loc.localeId.toLowerCase();
      if (id.startsWith('ta')) {
        return loc.localeId;
      }
    }
    return 'ta_IN';
  }

  Future<String?> getEnglishLocaleId() async {
    await initSpeech();
    for (final loc in _availableLocales) {
      final id = loc.localeId.toLowerCase();
      if (id.startsWith('en_in') || id.startsWith('en-in')) {
        return loc.localeId;
      }
    }
    for (final loc in _availableLocales) {
      final id = loc.localeId.toLowerCase();
      if (id.startsWith('en')) {
        return loc.localeId;
      }
    }
    return 'en_IN';
  }

  Future<void> startListening({
    required Function(String text) onResult,
    String? localeId,
  }) async {
    final available = await initSpeech();
    if (!available) {
      onResult('');
      return;
    }

    if (_speech.isListening) {
      await _speech.stop();
    }

    await _speech.listen(
      onResult: (val) {
        onResult(val.recognizedWords);
      },
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 40),
        pauseFor: const Duration(seconds: 4),
        localeId: localeId,
        partialResults: true,
        cancelOnError: false,
      ),
    );
  }

  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }

  // Extract amount from numbers or spoken Tamil / English number words
  static double extractAmount(String text) {
    if (text.isEmpty) return 0.0;

    // 1. First priority: numeric digits (e.g. 500, 250.50, 1200)
    final amountRegex = RegExp(r'(\d+(?:\.\d{1,2})?)');
    final matches = amountRegex.allMatches(text);
    if (matches.isNotEmpty) {
      double result = 0.0;
      for (final m in matches) {
        final val = double.tryParse(m.group(1) ?? '0') ?? 0.0;
        if (val > 0) {
          result = val;
        }
      }
      if (result > 0) return result;
    }

    // 2. Second priority: Tamil and Tanglish number words
    final lower = text.toLowerCase();
    final Map<String, double> tamilNumberMap = {
      // Single digits
      'ஒன்று': 1, 'ஒன்னு': 1, 'ஒரு': 1, 'one': 1,
      'இரண்டு': 2, 'ரெண்டு': 2, 'two': 2,
      'மூன்று': 3, 'மூணு': 3, 'three': 3,
      'நான்கு': 4, 'நாலு': 4, 'four': 4,
      'ஐந்து': 5, 'அஞ்சு': 5, 'five': 5,
      'ஆறு': 6, 'six': 6,
      'ஏழு': 7, 'seven': 7,
      'எட்டு': 8, 'eight': 8,
      'ஒன்பது': 9, 'nine': 9,
      // Tens
      'பத்து': 10, 'ten': 10,
      'இருபது': 20, 'இருபத்தி': 20, 'iruvathu': 20, 'irubathu': 20, 'twenty': 20,
      'முப்பது': 30, 'முப்பத்தி': 30, 'muppathu': 30, 'thirty': 30,
      'நாற்பது': 40, 'நாற்பத்தி': 40, 'narpathu': 40, 'forty': 40,
      'ஐம்பது': 50, 'அம்பது': 50, 'ஐம்பத்தி': 50, 'அம்பத்தி': 50, 'aimbathu': 50, 'ambathu': 50, 'fifty': 50,
      'அறுபது': 60, 'அறுபத்தி': 60, 'sixty': 60,
      'எழுபது': 70, 'எழுபத்தி': 70, 'seventy': 70,
      'எண்பது': 80, 'எண்பத்தி': 80, 'eighty': 80,
      'தொண்ணூறு': 90, 'தொண்ணூற்றி': 90, 'ninety': 90,
      // Hundreds
      'நூறு': 100, 'நூற்றி': 100, 'nooru': 100, 'hundred': 100,
      'இருநூறு': 200, 'இருநூற்றி': 200, 'irunooru': 200,
      'முந்நூறு': 300, 'முந்நூற்றி': 300, 'munnooru': 300,
      'நானூறு': 400, 'நானூற்றி': 400, 'nanooru': 400,
      'ஐந்நூறு': 500, 'ஐநூறு': 500, 'ஐந்நூற்றி': 500, 'ainooru': 500, 'ayinooru': 500,
      'அறுநூறு': 600, 'அறுநூற்றி': 600, 'aanooru': 600,
      'எழுநூறு': 700, 'எழுநூற்றி': 700, 'ezhanooru': 700,
      'எண்ணூறு': 800, 'எண்ணூற்றி': 800, 'ennanooru': 800,
      'தொள்ளாயிரம்': 900, 'தொள்ளாயிரத்து': 900, 'thollayiram': 900,
      // Thousands
      'ஆயிரம்': 1000, 'ஆயிரத்து': 1000, 'aayiram': 1000, 'ayiram': 1000, 'thousand': 1000,
      'இரண்டாயிரம்': 2000, 'ரெண்டாயிரம்': 2000, 'rendayiram': 2000,
      'மூவாயிரம்': 3000, 'moovayiram': 3000,
      'நாலாயிரம்': 4000, 'naalayiram': 4000,
      'ஐயாயிரம்': 5000, 'ஐந்தாயிரம்': 5000, 'anchayiram': 5000, 'aiyayiram': 5000,
      'ஆறாயிரம்': 6000,
      'ஏழாயிரம்': 7000,
      'எட்டாயிரம்': 8000,
      'ஒன்பதாயிரம்': 9000,
      'பத்தாயிரம்': 10000, 'pathayiram': 10000,
      'லட்சம்': 100000, 'லக்ஷம்': 100000, 'lakh': 100000, 'latcham': 100000,
    };

    double wordSum = 0.0;
    // Sort keys by descending length to match compound words first
    final sortedKeys = tamilNumberMap.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    String workText = lower;

    for (final key in sortedKeys) {
      if (workText.contains(key)) {
        wordSum += tamilNumberMap[key]!;
        workText = workText.replaceFirst(key, ' ');
      }
    }

    return wordSum;
  }

  // Extract payment method from speech
  static String extractPaymentMethod(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('gpay') ||
        lower.contains('google pay') ||
        lower.contains('upi') ||
        lower.contains('phonepe') ||
        lower.contains('paytm') ||
        lower.contains('கூகிள் பே') ||
        lower.contains('ஜிபே') ||
        lower.contains('போன்பே') ||
        lower.contains('யுபிஐ') ||
        lower.contains('பேடிஎம்')) {
      return 'UPI/GPay';
    } else if (lower.contains('card') ||
        lower.contains('credit') ||
        lower.contains('debit') ||
        lower.contains('கார்டு') ||
        lower.contains('கிரெடிட் கார்டு') ||
        lower.contains('டெபிட் கார்டு')) {
      return 'Credit Card';
    } else if (lower.contains('net banking') ||
        lower.contains('transfer') ||
        lower.contains('bank') ||
        lower.contains('வங்கி') ||
        lower.contains('பேங்க்') ||
        lower.contains('நெட் பேங்கிங்')) {
      return 'Net Banking';
    } else if (lower.contains('cash') ||
        lower.contains('பணம்') ||
        lower.contains('காசு') ||
        lower.contains('ரொக்கம்')) {
      return 'Cash';
    }
    return 'Cash';
  }

  /// Parses voice input specifically for Adding / Editing a Category.
  /// When lang == 'ta', returns a category name in Tamil.
  /// When lang == 'en', returns a category name in English.
  static ParsedVoiceCategory parseVoiceCategory(String speechText, {String lang = 'en'}) {
    final text = speechText.trim();
    if (text.isEmpty) {
      return ParsedVoiceCategory(
        categoryName: lang == 'ta' ? 'பொதுவானது' : 'General',
        icon: 'category',
        color: '#8B5CF6',
        budgetLimit: 0.0,
        rawText: speechText,
      );
    }

    final amount = extractAmount(text);
    // Strip budget/amount from text to find category
    final cleanCategorySpoken = text
        .replaceAll(RegExp(r'(\d+(?:\.\d{1,2})?)'), '')
        .replaceAll(RegExp(r'\b(budget|limit|amount|பட்ஜெட்|ரூபாய்|ரூவா|ரூ|கட்டணம்)\b', caseSensitive: false), '')
        .trim();

    final suggestion = TamilTranslator.suggestCategory(
      cleanCategorySpoken.isNotEmpty ? cleanCategorySpoken : text,
    );

    String chosenName;
    if (lang == 'ta') {
      chosenName = suggestion.tamilName;
      // If user spoke a specific Tamil category phrase and suggestion was general fallback, keep spoken
      if (chosenName == 'பொதுவானது' && cleanCategorySpoken.isNotEmpty && TamilTranslator.hasTamil(cleanCategorySpoken)) {
        chosenName = cleanCategorySpoken;
      }
    } else {
      chosenName = suggestion.name;
    }

    return ParsedVoiceCategory(
      categoryName: chosenName,
      icon: suggestion.icon,
      color: suggestion.color,
      budgetLimit: amount,
      rawText: speechText,
    );
  }

  /// Smart parser to extract amount, category, title, payment mode.
  /// When lang == 'en' (default): Category and Title are processed in English.
  /// When lang == 'ta': Category and Title are processed in Tamil.
  static ParsedVoiceExpense parseVoiceText(
    String speechText,
    List<CategoryModel> categories, {
    String lang = 'en',
  }) {
    final text = speechText.trim();
    if (text.isEmpty) {
      return ParsedVoiceExpense(
        amount: 0.0,
        title: lang == 'ta' ? 'புதிய செலவு' : 'New Expense',
        categoryId: categories.isNotEmpty ? categories.first.id : 1,
        categoryName: categories.isNotEmpty ? categories.first.name : (lang == 'ta' ? 'பொதுவானது' : 'General'),
        paymentMethod: 'Cash',
        rawText: speechText,
        confidence: false,
      );
    }

    final lower = text.toLowerCase();
    final extractedAmount = extractAmount(text);
    final paymentMethod = extractPaymentMethod(text);

    // 1. Existing category keywords map (Tamil + English keywords)
    final Map<String, List<String>> existingCategoryKeywords = {
      'food': ['food', 'lunch', 'dinner', 'breakfast', 'tea', 'coffee', 'snack', 'hotel', 'restaurant', 'biryani', 'pizza', 'burger', 'meals', 'சாப்பாடு', 'காபி', 'டீ', 'ஹோட்டல்', 'டிபன்', 'பிரியாணி', 'உணவு', 'சிற்றுண்டி', 'தோசை', 'இட்லி'],
      'transport': ['petrol', 'diesel', 'fuel', 'auto', 'cab', 'uber', 'ola', 'bus', 'train', 'flight', 'metro', 'toll', 'bike', 'car', 'பெட்ரோல்', 'டீசல்', 'ஆட்டோ', 'பஸ்', 'வண்டி', 'டாக்ஸி', 'பேருந்து', 'ரயில்', 'வாகனம்', 'டிக்கெட்'],
      'groceries': ['grocery', 'groceries', 'mart', 'supermarket', 'vegetable', 'vegetables', 'fruit', 'fruits', 'milk', 'provisions', 'd-mart', 'மளிகை', 'காய்கறி', 'பழங்கள்', 'பால்', 'மளிகைக்கடை', 'அரிசி', 'பருப்பு'],
      'bills': ['recharge', 'mobile', 'bill', 'electricity', 'current bill', 'wifi', 'internet', 'water', 'gas', 'cylinder', 'eb', 'கரண்ட்', 'ரீசார்ஜ்', 'பில்', 'மின்சாரம்', 'கேஸ்', 'சிலிண்டர்'],
      'shopping': ['shopping', 'dress', 'shirt', 'pant', 'shoes', 'clothes', 'amazon', 'flipkart', 'myntra', 'துணி', 'ஷாப்பிங்', 'ஆடை', 'செருப்பு', 'சட்டை', 'சேலை'],
      'health': ['medicine', 'doctor', 'hospital', 'tablet', 'pharmacy', 'clinic', 'medical', 'மருந்து', 'டாக்டர்', 'ஆஸ்பத்திரி', 'மருத்துவமனை', 'மாத்திரை'],
      'entertainment': ['movie', 'cinema', 'theatre', 'game', 'ott', 'netflix', 'hotstar', 'படம்', 'சினிமா', 'தியேட்டர்', 'விளையாட்டு'],
      'education': ['school', 'college', 'books', 'fees', 'tuition', 'course', 'படிப்பு', 'பீஸ்', 'பள்ளி', 'கல்லூரி', 'புத்தகம்', 'நோட்டு'],
      'fitness': ['gym', 'fitness', 'workout', 'yoga', 'ஜிம்', 'உடற்பயிற்சி'],
      'housing': ['rent', 'house rent', 'room rent', 'வாடகை', 'வீட்டு வாடகை'],
      'temple': ['temple', 'donation', 'church', 'mosque', 'charity', 'கோவில்', 'காணிக்கை', 'தானம்', 'பூஜை'],
      'personal': ['salon', 'haircut', 'parlour', 'beauty', 'சலூன்', 'முடி வெட்டு'],
    };

    final categorySuggestion = TamilTranslator.suggestCategory(text);

    // ==========================================
    // TAMIL MODE: Ensure Title & Category are in TAMIL
    // ==========================================
    if (lang == 'ta') {
      final desiredTamilCategory = categorySuggestion.tamilName;

      // 1. Check if user already has an existing category in Tamil matching this
      CategoryModel? matchedTamilCat;
      for (final cat in categories) {
        final catNameLower = cat.name.toLowerCase().trim();
        if (catNameLower == desiredTamilCategory.toLowerCase()) {
          matchedTamilCat = cat;
          break;
        }
        // Match primary word (e.g. 'உணவு', 'போக்குவரத்து', 'மளிகை', 'ஜிம்')
        final firstWord = desiredTamilCategory.split(' ')[0].toLowerCase();
        if (catNameLower.contains(firstWord)) {
          matchedTamilCat = cat;
          break;
        }
        // Direct spoken match in category name
        if (lower.contains(catNameLower)) {
          matchedTamilCat = cat;
          break;
        }
      }

      if (matchedTamilCat != null) {
        final tamilTitle = _constructCleanTitle(text, extractedAmount, matchedTamilCat.name, lang: 'ta');
        return ParsedVoiceExpense(
          amount: extractedAmount,
          title: tamilTitle,
          categoryId: matchedTamilCat.id,
          categoryName: matchedTamilCat.name,
          paymentMethod: paymentMethod,
          rawText: speechText,
          confidence: extractedAmount > 0,
          isNewCategory: false,
        );
      }

      // No existing Tamil category found -> create as a NEW CATEGORY in Tamil!
      final tamilTitle = _constructCleanTitle(text, extractedAmount, desiredTamilCategory, lang: 'ta');
      return ParsedVoiceExpense(
        amount: extractedAmount,
        title: tamilTitle,
        categoryId: 0,
        categoryName: desiredTamilCategory,
        paymentMethod: paymentMethod,
        rawText: speechText,
        confidence: extractedAmount > 0,
        isNewCategory: true,
        suggestedCategoryIcon: categorySuggestion.icon,
        suggestedCategoryColor: categorySuggestion.color,
      );
    }

    // ==========================================
    // ENGLISH MODE (Default): Title & Category in ENGLISH
    // ==========================================
    CategoryModel? matchedExistingCategory;
    for (final cat in categories) {
      final catNameLower = cat.name.toLowerCase();
      if (lower.contains(catNameLower)) {
        matchedExistingCategory = cat;
        break;
      }
      for (final entry in existingCategoryKeywords.entries) {
        if (catNameLower.contains(entry.key)) {
          for (final kw in entry.value) {
            if (lower.contains(kw)) {
              matchedExistingCategory = cat;
              break;
            }
          }
        }
        if (matchedExistingCategory != null) break;
      }
      if (matchedExistingCategory != null) break;
    }

    if (matchedExistingCategory != null) {
      String englishTitle = _constructCleanTitle(text, extractedAmount, matchedExistingCategory.name, lang: 'en');
      return ParsedVoiceExpense(
        amount: extractedAmount,
        title: englishTitle,
        categoryId: matchedExistingCategory.id,
        categoryName: matchedExistingCategory.name,
        paymentMethod: paymentMethod,
        rawText: speechText,
        confidence: extractedAmount > 0,
        isNewCategory: false,
      );
    }

    // Check if user has category matching suggested English name
    final alreadyHas = categories.firstWhere(
      (c) => c.name.toLowerCase().contains(categorySuggestion.name.toLowerCase().split(' ')[0]),
      orElse: () => CategoryModel(id: -1, name: ''),
    );

    if (alreadyHas.id != -1) {
      String englishTitle = _constructCleanTitle(text, extractedAmount, alreadyHas.name, lang: 'en');
      return ParsedVoiceExpense(
        amount: extractedAmount,
        title: englishTitle,
        categoryId: alreadyHas.id,
        categoryName: alreadyHas.name,
        paymentMethod: paymentMethod,
        rawText: speechText,
        confidence: extractedAmount > 0,
        isNewCategory: false,
      );
    }

    // Flag as a BRAND NEW CATEGORY to be automatically added in ENGLISH
    String englishTitle = _constructCleanTitle(text, extractedAmount, categorySuggestion.name, lang: 'en');

    return ParsedVoiceExpense(
      amount: extractedAmount,
      title: englishTitle,
      categoryId: 0,
      categoryName: categorySuggestion.name,
      paymentMethod: paymentMethod,
      rawText: speechText,
      confidence: extractedAmount > 0,
      isNewCategory: true,
      suggestedCategoryIcon: categorySuggestion.icon,
      suggestedCategoryColor: categorySuggestion.color,
    );
  }

  /// Cleans the spoken text by removing filler words, numbers, payment modes.
  /// If lang == 'ta', preserves clean Tamil text.
  /// If lang == 'en', translates/formats in English.
  static String _constructCleanTitle(
    String text,
    double amount,
    String defaultName, {
    required String lang,
  }) {
    // 1. Remove numbers, amounts, currencies, payment keywords, and filler verbs
    String cleaned = text
        .replaceAll(
          RegExp(
            r'(rupees|rupee|rs|inr|ரூபாய்|ரூவா|ரூ|ரூபாய்கள்|paid|spent|spend|by|for|via|with|at|cash|gpay|upi|card|google pay|phonepe|paytm|செலவு|செலுத்தினேன்|கொடுத்தேன்|வாங்குனேன்|வாங்கினேன்|வாங்கியது|பணம்|காசு|ரொக்கம்|கார்டு)',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'(\d+(?:\.\d{1,2})?)'), ' ');

    // Remove all spoken number words (Tamil, Tanglish & English)
    final numWords = [
      'ஒன்று', 'ஒன்னு', 'ஒரு', 'இரண்டு', 'ரெண்டு', 'மூன்று', 'மூணு', 'நான்கு', 'நாலு',
      'ஐந்து', 'அஞ்சு', 'ஆறு', 'ஏழு', 'எட்டு', 'ஒன்பது', 'பத்து', 'இருபது', 'இருபத்தி',
      'முப்பது', 'முப்பத்தி', 'நாற்பது', 'நாற்பத்தி', 'ஐம்பது', 'அம்பது', 'ஐம்பத்தி', 'அம்பத்தி',
      'அறுபது', 'அறுபத்தி', 'எழுபது', 'எழுபத்தி', 'எண்பது', 'எண்பத்தி', 'தொண்ணூறு', 'தொண்ணூற்றி',
      'நூறு', 'நூற்றி', 'இருநூறு', 'இருநூற்றி', 'முந்நூறு', 'முந்நூற்றி', 'நானூறு', 'நானூற்றி',
      'ஐந்நூறு', 'ஐநூறு', 'ஐந்நூற்றி', 'அறுநூறு', 'அறுநூற்றி', 'எழுநூறு', 'எழுநூற்றி',
      'எண்ணூறு', 'எண்ணூற்றி', 'தொள்ளாயிரம்', 'தொள்ளாயிரத்து', 'ஆயிரம்', 'ஆயிரத்து',
      'இரண்டாயிரம்', 'ரெண்டாயிரம்', 'மூவாயிரம்', 'நாலாயிரம்', 'ஐயாயிரம்', 'ஐந்தாயிரம்',
      'ஆறாயிரம்', 'ஏழாயிரம்', 'எட்டாயிரம்', 'ஒன்பதாயிரம்', 'பத்தாயிரம்', 'லட்சம்', 'லக்ஷம்',
      'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten',
      'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety',
      'hundred', 'thousand', 'lakh', 'nooru', 'ainooru', 'aayiram', 'rendayiram', 'ayiram',
    ];

    // Sort descending by length so longer compounds are removed first
    numWords.sort((a, b) => b.length.compareTo(a.length));
    for (final nw in numWords) {
      cleaned = cleaned.replaceAll(RegExp(RegExp.escape(nw), caseSensitive: false), ' ');
    }

    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    // 2. Format depending on language
    if (lang == 'ta') {
      if (cleaned.isNotEmpty) {
        return cleaned;
      }
      return defaultName.isNotEmpty ? defaultName : 'செலவு';
    }

    // English mode
    if (cleaned.isNotEmpty) {
      final translated = TamilTranslator.translate(cleaned);
      if (translated.isNotEmpty) {
        return translated;
      }
    }

    if (defaultName.isNotEmpty) {
      return TamilTranslator.translate(defaultName);
    }

    return 'Voice Expense';
  }
}
