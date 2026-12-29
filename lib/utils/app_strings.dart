import 'package:intl/intl.dart';
import '../api/payment_config.dart';
import '../services/tamil_translator.dart';

class AppStrings {
  // Navigation
  static String navHome(bool isTa) => isTa ? 'முகப்பு' : 'Home';
  static String navExpenses(bool isTa) => isTa ? 'செலவுகள்' : 'Expenses';
  static String navIncome(bool isTa) => isTa ? 'வருமானம்' : 'Income';
  static String navCategory(bool isTa) => isTa ? 'வகைகள்' : 'Category';
  static String navIncomeCategory(bool isTa) =>
      isTa ? 'வருமான வகை' : 'Income Category';
  static String navReports(bool isTa) => isTa ? 'அறிக்கை' : 'Reports';
  static String navSubscription(bool isTa) =>
      isTa ? 'சந்தா விவரங்கள்' : 'Subscription Details';
  static String navMore(bool isTa) => isTa ? 'மேலும்' : 'More';

  // Dashboard
  static String thisMonthSpend(bool isTa) => isTa ? 'இந்த மாத செலவு' : "This month's Spend";
  static String totalTransactions(int count, bool isTa) =>
      isTa ? '$count பரிவர்த்தனைகள்' : '$count Total Transactions';
  static String todayExpense(bool isTa) => isTa ? 'இன்றைய செலவு' : "Today's Expense";
  static String today(bool isTa) => isTa ? 'இன்று' : 'Today';
  static String thisWeek(bool isTa) => isTa ? 'இந்த வாரம்' : 'This Week';
  static String sevenDays(bool isTa) => isTa ? '7 நாட்கள்' : '7 Days';
  static String voiceRecorder(bool isTa) => isTa ? 'குரல் வழி செலவு பதிவு 🎙️' : 'Voice Expense Recorder 🎙️';
  static String voiceHint(bool isTa) => isTa ? 'பேசவும்: "பெட்ரோல் 200" அல்லது "சாப்பாடு 150"' : 'Speak: "Petrol 200" or "Lunch 150"';
  static String record(bool isTa) => isTa ? 'பேசுக' : 'Record';
  static String categoryWiseExpense(bool isTa) => isTa ? 'வகை வாரியான செலவுகள்' : 'Category Wise Expense';
  static String addExpenseBtn(bool isTa) => isTa ? 'செலவு சேர்க்க' : 'Add Expense';
  static String monthly(bool isTa) => isTa ? 'மாதாந்திர' : 'Monthly';
  static String recentTransactions(bool isTa) => isTa ? 'சமீபத்திய பரிவர்த்தனைகள்' : 'Recent Transactions';
  static String seeAll(int count, bool isTa) => isTa ? 'அனைத்தும் ($count)' : 'See All ($count)';
  static String noTransactions(bool isTa) => isTa ? 'இதுவரை எந்த பரிவர்த்தனைகளும் இல்லை' : 'No transactions recorded yet';
  static String voiceBadge(bool isTa) => isTa ? 'குரல்' : 'VOICE';

  // Expense List
  static String transactionsTitle(bool isTa) => isTa ? 'செலவுப் பட்டியல்' : 'Transactions';
  static String searchHint(bool isTa) => isTa ? 'செலவுகளைத் தேடுக...' : 'Search transactions...';
  static String allFilter(bool isTa) => isTa ? 'அனைத்தும்' : 'All';
  static String totalSpent(bool isTa) => isTa ? 'மொத்த செலவு' : 'Total Spent';
  static String entriesCount(int count, bool isTa) => isTa ? '$count பதிவுகள்' : '$count entries';
  static String noExpensesFound(bool isTa) => isTa ? 'செலவுகள் எதுவும் கிடைக்கவில்லை' : 'No expenses found';
  static String deleteExpenseTitle(bool isTa) => isTa ? 'செலவை நீக்கவா?' : 'Delete Expense?';
  static String deleteExpenseConfirm(String title, double amount, bool isTa) => isTa
      ? '"${expenseTitle(title, true)}" (₹${amount.toStringAsFixed(0)}) செலவை நிச்சயமாக நீக்க விரும்புகிறீர்களா?'
      : 'Are you sure you want to delete "${expenseTitle(title, false)}" of ₹${amount.toStringAsFixed(0)}?';
  static String cancel(bool isTa) => isTa ? 'ரத்து' : 'Cancel';
  static String delete(bool isTa) => isTa ? 'நீக்கு' : 'Delete';
  static String expenseDeletedSuccess(bool isTa) => isTa ? 'செலவு வெற்றிகரமாக நீக்கப்பட்டது' : 'Expense deleted successfully';

  // Add / Edit Expense Screen
  static String addExpenseTitle(bool isTa) => isTa ? 'புதிய செலவு சேர்க்க' : 'Add Expense';
  static String editExpenseTitle(bool isTa) => isTa ? 'செலவை திருத்துக' : 'Edit Expense';
  static String expenseTitleLabel(bool isTa) => isTa ? 'செலவு தலைப்பு' : 'Expense Title';
  static String expenseTitleHint(bool isTa) => isTa ? 'எ.கா: மதிய உணவு, பெட்ரோல், மளிகை' : 'e.g. Lunch Biryani, Petrol, Groceries';
  static String amountLabel(bool isTa) => isTa ? 'தொகை' : 'Amount';
  static String categoryLabel(bool isTa) => isTa ? 'வகை' : 'Category';
  static String selectCategory(bool isTa) => isTa ? 'வகையைத் தேர்வு செய்க' : 'Select Category';
  static String paymentMethodLabel(bool isTa) => isTa ? 'செலுத்தும் முறை' : 'Payment Method';
  static String dateLabel(bool isTa) => isTa ? 'தேதி' : 'Date';
  static String notesLabel(bool isTa) => isTa ? 'குறிப்புகள் (விருப்பம்)' : 'Notes / Remarks (Optional)';
  static String notesHint(bool isTa) => isTa ? 'விவரங்களைச் சேர்க்கவும்...' : 'Add details...';
  static String saveExpenseBtn(bool isTa) => isTa ? 'செலவை சேமிக்க' : 'Save Expense';
  static String updateExpenseBtn(bool isTa) => isTa ? 'மாற்றங்களைச் சேமிக்க' : 'Update Expense';
  static String pleaseEnterTitle(bool isTa) => isTa ? 'தயவுசெய்து தலைப்பை உள்ளிடவும்' : 'Please enter a title';
  static String pleaseEnterAmount(bool isTa) => isTa ? 'தயவுசெய்து சரியான தொகையை உள்ளிடவும்' : 'Please enter a valid amount';
  static String pleaseSelectCategory(bool isTa) => isTa ? 'தயவுசெய்து ஒரு வகையைத் தேர்வு செய்க' : 'Please select a category';
  static String expenseAddedSuccess(bool isTa) => isTa ? 'செலவு வெற்றிகரமாக சேர்க்கப்பட்டது' : 'Expense added successfully';
  static String expenseUpdatedSuccess(bool isTa) => isTa ? 'செலவு வெற்றிகரமாக புதுப்பிக்கப்பட்டது' : 'Expense updated successfully';
  static String voiceFilled(String title, double amount, bool isTa) => isTa
      ? 'குரல் மூலம் நிரப்பப்பட்டது: $title (₹${amount.toStringAsFixed(0)})'
      : 'Voice filled: $title (₹${amount.toStringAsFixed(0)})';

  // Categories
  static String categoriesTitle(bool isTa) => isTa ? 'வகைகள் பட்டியல்' : 'Categories';
  static String totalCategories(int count, bool isTa) => isTa ? '$count மொத்த வகைகள்' : '$count Total Categories';
  static String addCategoryBtn(bool isTa) => isTa ? 'புதிய வகை' : 'Add Category';
  static String budgetLimit(double limit, bool isTa) => isTa ? 'வரம்பு: ₹${limit.toStringAsFixed(0)}' : 'Budget: ₹${limit.toStringAsFixed(0)}';
  static String noBudgetLimit(bool isTa) => isTa ? 'வரம்பு இல்லை' : 'No Limit';
  static String deleteCategoryTitle(bool isTa) => isTa ? 'வகையை நீக்கவா?' : 'Delete Category?';
  static String deleteCategoryConfirm(String name, bool isTa) => isTa
      ? '"$name" வகையை நிச்சயமாக நீக்க விரும்புகிறீர்களா?'
      : 'Are you sure you want to delete "$name"?';
  static String categoryDeletedSuccess(bool isTa) => isTa ? 'வகை வெற்றிகரமாக நீக்கப்பட்டது' : 'Category deleted';

  // Reports / Analytics
  static String analyticsTitle(bool isTa) => isTa ? 'செலவு பகுப்பாய்வு' : 'Analytics';
  static String periodThisWeek(bool isTa) => isTa ? 'இந்த வாரம்' : 'This Week';
  static String periodThisMonth(bool isTa) => isTa ? 'இந்த மாதம்' : 'This Month';
  static String periodLast30Days(bool isTa) => isTa ? 'கடந்த 30 நாட்கள்' : 'Last 30 Days';
  static String periodAllTime(bool isTa) => isTa ? 'முழு காலம்' : 'All Time';
  static String totalSpending(bool isTa) => isTa ? 'மொத்த செலவு' : 'Total Spending';
  static String avgPerEntry(bool isTa) => isTa ? 'சராசரி / பதிவு' : 'Average / Entry';
  static String highestCategory(bool isTa) => isTa ? 'அதிக செலவான வகை' : 'Top Category';
  static String transactionsStat(bool isTa) => isTa ? 'பரிவர்த்தனைகள்' : 'Transactions';
  static String voiceEntriesStat(bool isTa) => isTa ? 'குரல் பதிவுகள்' : 'Voice Records';
  static String itemsCount(int count, bool isTa) => isTa ? '$count உருப்படிகள்' : '$count items';
  static String spokenCount(int count, bool isTa) => isTa ? '$count பதிவுகள்' : '$count spoken';
  static String spendingFlow(bool isTa) => isTa ? 'செலவுப் போக்கு' : 'Spending Flow';
  static String expenseLegend(bool isTa) => isTa ? 'செலவு' : 'Expense';
  static String trendLegend(bool isTa) => isTa ? 'முன்னேற்றம்' : 'Trend';
  static String paymentModeBreakdown(bool isTa) => isTa ? 'செலுத்தும் முறை பகிர்வு' : 'Payment Mode Distribution';
  static String categoryDistribution(bool isTa) => isTa ? 'வகை வாரியான பகிர்வு' : 'Category Breakdown';
  static String noDataForPeriod(bool isTa) => isTa ? 'தேர்ந்தெடுக்கப்பட்ட காலத்தில் செலவுகள் இல்லை' : 'No expenses recorded in this period';

  // Settings
  static String settingsTitle(bool isTa) => isTa ? 'கணக்கு அமைப்புகள்' : 'Account Settings';
  static String activeAccount(bool isTa) => isTa ? 'செயலில் உள்ள கணக்கு' : 'Active Account';
  static String securitySection(bool isTa) => isTa ? 'பாதுகாப்பு & பயோமெட்ரிக்' : 'SECURITY & BIOMETRICS';
  static String biometricTitle(bool isTa) => isTa ? 'கைரேகை & முக அடையாளம் பூட்டு' : 'Thumb & Face ID Unlock';
  static String biometricDesc(bool isTa) => isTa ? 'பயோமெட்ரிக் மூலம் செயலியை உடனடியாக திறக்கவும்' : 'Unlock app instantly with biometrics';
  static String generalPreferences(bool isTa) => isTa ? 'பொது விருப்பத்தேர்வுகள்' : 'GENERAL PREFERENCES';
  static String defaultCurrency(bool isTa) => isTa ? 'இயல்புநிலை நாணயம்' : 'Default Currency';
  static String currencySubtitle(bool isTa) => isTa ? 'இந்திய ரூபாய் (₹)' : 'INR (₹) - Indian Rupee';
  static String languageSettingTitle(bool isTa) => isTa ? 'செயலி மொழி' : 'Language Option / மொழி';
  static String languageSettingSub(bool isTa) => isTa
      ? '🇮🇳 தமிழ் • செயலி, குரல் பதிவு & வகைகள் தமிழில்'
      : '🌐 English (Default) • Voice & Categories in English';
  static String appTheme(bool isTa) => isTa ? 'செயலி தீம்' : 'App Theme';
  static String themeSubtitle(bool isTa) => isTa ? 'நவீன ஊதா & லிலாக் தீம்' : 'Modern Lilac & Violet';
  static String logOut(bool isTa) => isTa ? 'கணக்கிலிருந்து வெளியேறு' : 'Log Out';

  // Auth / Login / Register
  static String appName(bool isTa) => 'Thanvibiz Expense Tracker';
  static String appTagline(bool isTa) => isTa
      ? 'பணியாளர் & வணிக செலவுகள் கண்காணிப்பு, நேரலை பகுப்பாய்வு'
      : 'Track employee & business spend, voice input & live analytics';
  static String welcomeBack(bool isTa) => isTa ? 'மீண்டும் வருக!' : 'Welcome Back!';
  static String loginSubtitle(bool isTa) => isTa ? 'உங்கள் செலவுகளைக் கண்காணிக்க உள்நுழையவும்' : 'Sign in to track your expenses';
  static String emailLabel(bool isTa) => isTa ? 'மின்னஞ்சல் முகவரி' : 'Email Address';
  static String passwordLabel(bool isTa) => isTa ? 'கடவுச்சொல்' : 'Password';
  static String signInBtn(bool isTa) => isTa ? 'உள்நுழைக' : 'Log In';
  static String quickUnlock(bool isTa) => isTa ? 'கைரேகை மூலம் உடனடியாக திறக்கவும்' : 'Quick Unlock with Biometrics';
  static String orUnlockWith(bool isTa) => isTa ? 'அல்லது இதன் மூலம் திறக்கவும்' : 'OR UNLOCK WITH';
  static String thumbLogin(bool isTa) => isTa ? 'கைரேகை உள்நுழைவு' : 'Thumb Login';
  static String faceLogin(bool isTa) => isTa ? 'முக அடையாளம்' : 'Face Login';
  static String dontHaveAccount(bool isTa) => isTa ? 'கணக்கு இல்லையா?' : "Don't have an account?";
  static String registerBtn(bool isTa) => isTa ? 'இங்கே பதிவு செய்க' : 'Register Here';
  static String createAccount(bool isTa) => isTa ? 'புதிய கணக்கு' : 'Create Account';
  static String joinSmartExpense(bool isTa) => isTa ? 'Thanvibiz Expense Tracker-ல் இணையுங்கள்' : 'Join Thanvibiz Expense Tracker';
  static String fullNameLabel(bool isTa) => isTa ? 'முழு பெயர்' : 'Full Name';
  static String phoneLabel(bool isTa) => isTa ? 'மொபைல் எண்' : 'Mobile Number';
  static String businessNameLabel(bool isTa) => isTa ? 'வணிகம் / கடை பெயர் (விருப்பம்)' : 'Business / Shop Name (Optional)';
  static String pleaseEnterName(bool isTa) => isTa ? 'உங்கள் பெயரை உள்ளிடவும்' : 'Please enter your name';
  static String pleaseEnterPhone(bool isTa) => isTa ? 'சரியான 10 இலக்க மொபைல் எண்ணை உள்ளிடவும்' : 'Please enter a valid 10-digit mobile number';
  static String pleaseEnterValidEmail(bool isTa) => isTa ? 'சரியான மின்னஞ்சலை உள்ளிடவும்' : 'Please enter a valid email';
  static String passwordMinLength(bool isTa) => isTa ? 'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்' : 'Password must be at least 6 characters';
  static String registerAndContinue(bool isTa) => isTa
      ? '₹${PaymentConfig.amountLabel} செலுத்த தொடர்க'
      : 'Continue to Pay ₹${PaymentConfig.amountLabel}';
  static String alreadyHaveAccount(bool isTa) => isTa ? 'ஏற்கனவே கணக்கு உள்ளதா?' : 'Already have an account?';
  static String loginTab(bool isTa) => isTa ? 'உள்நுழைக' : 'Log In';
  static String registerTab(bool isTa) => isTa ? 'பதிவு செய்க' : 'Register';
  static String upgradePlanTitle(bool isTa) => isTa ? 'திட்டத்தை மேம்படுத்துக' : 'Upgrade Plan';
  static String upgradeNowBtn(bool isTa) => isTa ? 'இப்போது மேம்படுத்துக' : 'Upgrade Now';
  static String freeTrialBannerTitle(bool isTa) =>
      isTa ? '3 நாட்கள் இலவச சோதனை!' : '3-Day Free Trial!';
  static String sendOtpBtn(bool isTa) =>
      isTa ? 'OTP அனுப்பி தொடர்க' : 'Get OTP & Continue';
  static String verifyOtpBtn(bool isTa) =>
      isTa ? 'OTP சரிபார்' : 'Verify OTP';
  static String editProfileTitle(bool isTa) =>
      isTa ? 'சுயவிவர விவரங்களைப் புதுப்பிக்க' : 'Update Profile Details';
  static String saveProfileBtn(bool isTa) =>
      isTa ? 'விவரங்களைச் சேமி' : 'Save Profile Details';

  // User Name Display
  static String displayUserName(String? name, bool isTa) {
    if (name == null || name.trim().isEmpty) {
      return isTa ? 'பயனர்' : 'User';
    }
    return name;
  }

  // Localized Standard Category Names (Bidirectional: Tamil <-> English)
  static String categoryName(String name, bool isTa) {
    return TamilTranslator.translateCategoryName(name, isTa);
  }

  // Localized Expense Titles (Bidirectional: Tamil <-> English)
  static String expenseTitle(String title, bool isTa) {
    return TamilTranslator.translateExpenseTitle(title, isTa);
  }

  // Localized Expense Notes (Bidirectional: Tamil <-> English)
  static String expenseNotes(String notes, bool isTa) {
    return TamilTranslator.translateNotes(notes, isTa);
  }

  // Localized Payment Method (Bidirectional: Tamil <-> English)
  static String paymentMethod(String method, bool isTa) {
    return TamilTranslator.translatePaymentMethod(method, isTa);
  }

  // Localized Dates in Tamil
  static const List<String> _taDaysShort = ['திங்', 'செவ்', 'புதன்', 'வியா', 'வெள்', 'சனி', 'ஞாயி'];
  static const List<String> _taMonthsShort = [
    'ஜன', 'பிப்', 'மார்ச்', 'ஏப்', 'மே', 'ஜூன்',
    'ஜூலை', 'ஆக', 'செப்', 'அக்', 'நவ', 'டிச'
  ];
  static const List<String> _taMonthsFull = [
    'ஜனவரி', 'பிப்ரவரி', 'மார்ச்', 'ஏப்ரல்', 'மே', 'ஜூன்',
    'ஜூலை', 'ஆகஸ்ட்', 'செப்டம்பர்', 'அக்டோபர்', 'நவம்பர்', 'டிசம்பர்'
  ];

  /// Formats e.g. "Thu, 29 Oct" -> "வியா, 29 அக்"
  static String formatDayMonth(DateTime date, bool isTa) {
    if (!isTa) return DateFormat('EEE, d MMM').format(date);
    final day = _taDaysShort[(date.weekday - 1).clamp(0, 6)];
    final mon = _taMonthsShort[(date.month - 1).clamp(0, 11)];
    return '$day, ${date.day} $mon';
  }

  /// Formats e.g. "29 Oct" -> "29 அக்"
  static String formatShortDate(DateTime date, bool isTa) {
    if (!isTa) return DateFormat('d MMM').format(date);
    final mon = _taMonthsShort[(date.month - 1).clamp(0, 11)];
    return '${date.day} $mon';
  }

  /// Formats e.g. "29 Oct 2026" -> "29 அக் 2026"
  static String formatDateWithYear(DateTime date, bool isTa) {
    if (!isTa) return DateFormat('d MMM yyyy').format(date);
    final mon = _taMonthsShort[(date.month - 1).clamp(0, 11)];
    return '${date.day} $mon ${date.year}';
  }

  /// Formats e.g. "29 October 2026" -> "29 அக்டோபர் 2026"
  static String formatFullDate(DateTime date, bool isTa) {
    if (!isTa) return DateFormat('d MMMM yyyy').format(date);
    final mon = _taMonthsFull[(date.month - 1).clamp(0, 11)];
    return '${date.day} $mon ${date.year}';
  }
}
