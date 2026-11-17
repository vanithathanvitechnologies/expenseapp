import 'package:flutter_test/flutter_test.dart';
import 'package:expenseapp/models/category_model.dart';
import 'package:expenseapp/services/tamil_translator.dart';
import 'package:expenseapp/services/voice_service.dart';

void main() {
  group('TamilTranslator Tests', () {
    test('hasTamil detects Tamil unicode', () {
      expect(TamilTranslator.hasTamil('சாப்பாடு'), isTrue);
      expect(TamilTranslator.hasTamil('Food'), isFalse);
      expect(TamilTranslator.hasTamil('Petrol 200'), isFalse);
      expect(TamilTranslator.hasTamil('பெட்ரோல் 200'), isTrue);
    });

    test('translate converts Tamil phrases and words to English', () {
      expect(TamilTranslator.translate('சாப்பாடு மற்றும் டீ'), equals('Food & Tea'));
      expect(TamilTranslator.translate('பெட்ரோல்'), equals('Petrol'));
      expect(TamilTranslator.translate('மளிகை'), equals('Groceries'));
      expect(TamilTranslator.translate('வாடகை'), equals('Rent'));
      expect(TamilTranslator.translate('வீட்டு வாடகை'), equals('House Rent'));
      expect(TamilTranslator.translate('கோவில் காணிக்கை'), equals('Temple Donation'));
      expect(TamilTranslator.translate('கரண்ட் பில்'), equals('Electricity Bill'));
      expect(TamilTranslator.translate('மருந்து'), equals('Medicine'));
      expect(TamilTranslator.translate('தோட்டம்'), equals('Gardening & Plants'));
    });

    test('suggestCategory returns English & Tamil names with icon and color', () {
      final gymCat = TamilTranslator.suggestCategory('ஜிம்');
      expect(gymCat.name, equals('Gym & Fitness'));
      expect(gymCat.tamilName, equals('ஜிம் & உடற்பயிற்சி'));
      expect(gymCat.icon, equals('fitness_center'));

      final foodCat = TamilTranslator.suggestCategory('சாப்பாடு');
      expect(foodCat.name, equals('Food & Dining'));
      expect(foodCat.tamilName, equals('உணவு & உணவகம்'));

      final transportCat = TamilTranslator.suggestCategory('பெட்ரோல்');
      expect(transportCat.name, equals('Transport & Fuel'));
      expect(transportCat.tamilName, equals('போக்குவரத்து & எரிபொருள்'));

      final groceryCat = TamilTranslator.suggestCategory('மளிகை');
      expect(groceryCat.name, equals('Groceries & Daily'));
      expect(groceryCat.tamilName, equals('மளிகை & தேவைகள்'));

      final rentCat = TamilTranslator.suggestCategory('வாடகை');
      expect(rentCat.name, equals('Rent & Housing'));
      expect(rentCat.tamilName, equals('வீட்டு வாடகை'));

      final donationCat = TamilTranslator.suggestCategory('கோவில் காணிக்கை');
      expect(donationCat.name, equals('Temple & Donation'));
      expect(donationCat.tamilName, equals('கோவில் & காணிக்கை'));
    });
  });

  group('VoiceService Tests - English Mode (Default)', () {
    final List<CategoryModel> categories = [
      CategoryModel(id: 1, name: 'Food & Dining', icon: 'restaurant', color: '#EF4444'),
      CategoryModel(id: 2, name: 'Transport & Fuel', icon: 'directions_car', color: '#F97316'),
      CategoryModel(id: 3, name: 'Groceries & Daily', icon: 'shopping_cart', color: '#10B981'),
      CategoryModel(id: 4, name: 'Bills & Utilities', icon: 'receipt_long', color: '#3B82F6'),
    ];

    test('English Petrol speech parses to English title and English category', () {
      final res = VoiceService.parseVoiceText('Petrol 200 rupees cash', categories, lang: 'en');
      expect(res.amount, equals(200.0));
      expect(res.title, equals('Petrol'));
      expect(res.categoryName, equals('Transport & Fuel'));
      expect(res.paymentMethod, equals('Cash'));
      expect(TamilTranslator.hasTamil(res.title), isFalse);
      expect(TamilTranslator.hasTamil(res.categoryName), isFalse);
    });

    test('English Lunch speech parses to English title and English category', () {
      final res = VoiceService.parseVoiceText('Lunch biryani 350 gpay', categories, lang: 'en');
      expect(res.amount, equals(350.0));
      expect(res.title, equals('Lunch Biryani'));
      expect(res.categoryName, equals('Food & Dining'));
      expect(res.paymentMethod, equals('UPI/GPay'));
    });

    test('English new category (Gym) creates English Category and English Title', () {
      final res = VoiceService.parseVoiceText('Gym membership 1500', categories, lang: 'en');
      expect(res.amount, equals(1500.0));
      expect(res.isNewCategory, isTrue);
      expect(res.categoryName, equals('Gym & Fitness'));
      expect(res.title, equals('Gym Membership'));
    });

    test('parseVoiceCategory in English mode returns English category name', () {
      final parsed = VoiceService.parseVoiceCategory('Gym 1500', lang: 'en');
      expect(parsed.categoryName, equals('Gym & Fitness'));
      expect(parsed.budgetLimit, equals(1500.0));
      expect(parsed.icon, equals('fitness_center'));
      expect(TamilTranslator.hasTamil(parsed.categoryName), isFalse);
    });
  });

  group('VoiceService Tests - Tamil Mode (Tamil Speech ➔ Tamil Category & Expense)', () {
    final List<CategoryModel> categories = [
      CategoryModel(id: 1, name: 'உணவு & உணவகம்', icon: 'restaurant', color: '#EF4444'),
      CategoryModel(id: 2, name: 'போக்குவரத்து & எரிபொருள்', icon: 'directions_car', color: '#F97316'),
    ];

    test('Tamil Food speech is added with Tamil title and Tamil category', () {
      final res = VoiceService.parseVoiceText('சாப்பாடு மற்றும் டீ 150 ரூபாய் gpay', categories, lang: 'ta');
      expect(res.amount, equals(150.0));
      expect(res.title, equals('சாப்பாடு மற்றும் டீ'));
      expect(res.categoryName, equals('உணவு & உணவகம்'));
      expect(res.paymentMethod, equals('UPI/GPay'));
      expect(TamilTranslator.hasTamil(res.title), isTrue);
      expect(TamilTranslator.hasTamil(res.categoryName), isTrue);
    });

    test('Tamil Petrol speech is added with Tamil title and Tamil category', () {
      final res = VoiceService.parseVoiceText('பெட்ரோல் ஐந்நூறு ரூபாய் cash', categories, lang: 'ta');
      expect(res.amount, equals(500.0));
      expect(res.title, equals('பெட்ரோல்'));
      expect(res.categoryName, equals('போக்குவரத்து & எரிபொருள்'));
      expect(res.paymentMethod, equals('Cash'));
      expect(TamilTranslator.hasTamil(res.title), isTrue);
      expect(TamilTranslator.hasTamil(res.categoryName), isTrue);
    });

    test('Tamil new category (Gym) creates Tamil Category and Tamil Title', () {
      final res = VoiceService.parseVoiceText('ஜிம் 1500 gpay', categories, lang: 'ta');
      expect(res.amount, equals(1500.0));
      expect(res.isNewCategory, isTrue);
      expect(res.categoryName, equals('ஜிம் & உடற்பயிற்சி'));
      expect(res.title, equals('ஜிம்'));
      expect(res.paymentMethod, equals('UPI/GPay'));
      expect(TamilTranslator.hasTamil(res.title), isTrue);
      expect(TamilTranslator.hasTamil(res.categoryName), isTrue);
    });

    test('Tamil new category (House Rent) creates Tamil Category and Tamil Title', () {
      final res = VoiceService.parseVoiceText('வாடகை எட்டாயிரம்', categories, lang: 'ta');
      expect(res.amount, equals(8000.0));
      expect(res.isNewCategory, isTrue);
      expect(res.categoryName, equals('வீட்டு வாடகை'));
      expect(res.title, equals('வாடகை'));
      expect(TamilTranslator.hasTamil(res.title), isTrue);
      expect(TamilTranslator.hasTamil(res.categoryName), isTrue);
    });

    test('Tamil new category (Temple Donation) creates Tamil Category and Title', () {
      final res = VoiceService.parseVoiceText('கோவில் காணிக்கை 200', categories, lang: 'ta');
      expect(res.amount, equals(200.0));
      expect(res.isNewCategory, isTrue);
      expect(res.categoryName, equals('கோவில் & காணிக்கை'));
      expect(res.title, equals('கோவில் காணிக்கை'));
      expect(TamilTranslator.hasTamil(res.title), isTrue);
      expect(TamilTranslator.hasTamil(res.categoryName), isTrue);
    });

    test('parseVoiceCategory in Tamil mode returns Tamil category name', () {
      final parsed = VoiceService.parseVoiceCategory('மளிகை 4000', lang: 'ta');
      expect(parsed.categoryName, equals('மளிகை & தேவைகள்'));
      expect(parsed.budgetLimit, equals(4000.0));
      expect(parsed.icon, equals('shopping_cart'));
      expect(TamilTranslator.hasTamil(parsed.categoryName), isTrue);

      final gym = VoiceService.parseVoiceCategory('ஜிம் 1500', lang: 'ta');
      expect(gym.categoryName, equals('ஜிம் & உடற்பயிற்சி'));
      expect(gym.budgetLimit, equals(1500.0));
      expect(gym.icon, equals('fitness_center'));
      expect(TamilTranslator.hasTamil(gym.categoryName), isTrue);
    });
  });
}
