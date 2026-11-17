/// Comprehensive Tamil & English bidirectional translator specifically
/// tailored for Expense & Employee Tracker management.
/// Guarantees that data entered in Tamil appears in clear, professional English
/// when English is selected, NEVER in raw phonetic Thanglish.
class TamilTranslator {
  /// Checks whether the string contains Tamil unicode characters (\u0B80 - \u0BFF).
  static bool hasTamil(String text) {
    return RegExp(r'[\u0B80-\u0BFF]').hasMatch(text);
  }

  /// Checks whether the string contains common Romanized Tamil (Thanglish) words.
  static bool hasThanglish(String text) {
    final lower = text.toLowerCase();
    const thanglishKeywords = [
      'theeneer', 'theneer', 'selavu', 'selavugal', 'sambalam', 'paniyaalar',
      'kooli', 'dhinakooli', 'munpanam', 'saapadu', 'saappadu', 'unavu',
      'vaadagai', 'minsaram', 'minsaaram', 'marunthu', 'maathirai', 'kaaikari',
      'kaikari', 'thuni', 'vandi', 'kattanam', 'roobai', 'roopai', 'rubai',
      'panam', 'kadai', 'veettu', 'kudichaen', 'saappittaen', 'vaanginaen',
      'vaanginen', 'koduthaen', 'koduthen', 'poattaen', 'pottaen', 'kattinen',
      'aluvalakam', 'sittrundi', 'thinpandam', 'paripooranam'
    ];
    for (final kw in thanglishKeywords) {
      if (lower.contains(kw)) return true;
    }
    return false;
  }

  /// Multi-word Tamil & Thanglish compound phrases mapped directly to clear English equivalents.
  static final Map<String, String> _phraseMap = {
    // Refreshments & Tea (Specifically handling the user's primary case!)
    'தேநீர் செலவு': 'Tea Expense',
    'தேனீர் செலவு': 'Tea Expense',
    'டீ செலவு': 'Tea Expense',
    'காபி செலவு': 'Coffee Expense',
    'காப்பி செலவு': 'Coffee Expense',
    'சிற்றுண்டி செலவு': 'Refreshments Expense',
    'புத்துணர்ச்சி செலவு': 'Refreshments Expense',
    'ரிப்ரெஷ்மென்ட் செலவு': 'Refreshments Expense',
    'தேநீர் மற்றும் சிற்றுண்டி': 'Tea & Refreshments',
    'தேனீர் மற்றும் சிற்றுண்டி': 'Tea & Refreshments',
    'டீ மற்றும் சிற்றுண்டி': 'Tea & Refreshments',
    'டீ மற்றும் ஸ்நாக்ஸ்': 'Tea & Snacks',
    'காபி மற்றும் ஸ்நாக்ஸ்': 'Coffee & Snacks',
    'காப்பி மற்றும் ஸ்நாக்ஸ்': 'Coffee & Snacks',
    'தேநீர் கடை': 'Tea Stall',
    'டீ கடை': 'Tea Stall',
    'theeneer selavu': 'Tea Expense',
    'theneer selavu': 'Tea Expense',
    'tea selavu': 'Tea Expense',
    'coffee selavu': 'Coffee Expense',
    'snacks selavu': 'Snacks Expense',

    // Employee & Workplace Tracking
    'பணியாளர் டிராக்கர்': 'Employee Tracker',
    'பணியாளர் கண்காணிப்பு': 'Employee Tracker',
    'பணியாளர் சம்பளம்': 'Employee Salary',
    'பணியாளர்கள் சம்பளம்': 'Staff Salary',
    'பணியாளர் படி': 'Staff Allowance',
    'பணியாளர் முன்பணம்': 'Staff Advance',
    'கூடுதல் பணி ஊதியம்': 'Overtime Pay',
    'கூடுதல் பணி': 'Overtime',
    'தினக்கூலி': 'Daily Wage',
    'வார கூலி': 'Weekly Wage',
    'மாத சம்பளம்': 'Monthly Salary',
    'அலுவலக செலவு': 'Office Expense',
    'அலுவலக வாடகை': 'Office Rent',
    'அலுவலக பொருட்கள்': 'Office Supplies',
    'அலுவலக உபகரணங்கள்': 'Office Equipment',
    'வணிக பயணம்': 'Business Travel',
    'வாடிக்கையாளர் சந்திப்பு': 'Client Meeting',
    'வாடிக்கையாளர் இரவு உணவு': 'Client Dinner',
    'குழு மதிய உணவு': 'Team Lunch',
    'குழுவுடன் மதிய உணவு': 'Lunch with Team',
    'குழு சிற்றுண்டி': 'Team Snacks',
    'பணியாளர் மற்றும் சம்பளம்': 'Employee & Salary',
    'பணியாளர் & சம்பளம்': 'Employee & Salary',
    'அலுவலகம் மற்றும் வணிகம்': 'Office & Business',
    'அலுவலகம் & வணிகம்': 'Office & Business',
    'வேலையாள் சம்பளம்': 'Worker Salary',
    'வேலையாட்கள் சம்பளம்': 'Staff Salary',
    'paniyaalar sambalam': 'Employee Salary',
    'staff sambalam': 'Staff Salary',
    'employee sambalam': 'Employee Salary',
    'munpanam': 'Advance',

    // Food & Dining
    'சாப்பாடு மற்றும் டீ': 'Food & Tea',
    'சாப்பாடு மற்றும் காபி': 'Food & Coffee',
    'சாப்பாடு டீ': 'Food & Tea',
    'சாப்பாடு காபி': 'Food & Coffee',
    'காலை உணவு': 'Breakfast',
    'காலை டிபன்': 'Breakfast',
    'மதிய உணவு': 'Lunch',
    'மதிய சாப்பாடு': 'Lunch',
    'இரவு உணவு': 'Dinner',
    'இரவு சாப்பாடு': 'Dinner',
    'ஹோட்டல் சாப்பாடு': 'Hotel Food',
    'ஹோட்டல் பில்': 'Hotel Bill',
    'சாப்பாடு செலவு': 'Food Expense',
    'உணவு செலவு': 'Food Expense',
    'பிரியாணி சாப்பாடு': 'Biryani',
    'உணவு மற்றும் உணவகம்': 'Food & Dining',
    'உணவு & உணவகம்': 'Food & Dining',
    'hotel saapadu': 'Hotel Food',
    'madiya saapadu': 'Lunch',
    'iravu saapadu': 'Dinner',
    'kaalai tiffin': 'Breakfast',
    'saapadu selavu': 'Food Expense',

    // Bills & Utilities
    'கரண்ட் பில்': 'Electricity Bill',
    'மின்சார பில்': 'Electricity Bill',
    'மின்சாரம் பில்': 'Electricity Bill',
    'மின்சார கட்டணம்': 'Electricity Bill',
    'மொபைல் ரீசார்ஜ்': 'Mobile Recharge',
    'போன் ரீசார்ஜ்': 'Mobile Recharge',
    'வைபை பில்': 'WiFi Bill',
    'வைஃபை பில்': 'WiFi Bill',
    'இன்டர்நெட் பில்': 'Internet Bill',
    'கேஸ் சிலிண்டர்': 'Gas Cylinder',
    'தண்ணீர் பில்': 'Water Bill',
    'வாட்டர் பில்': 'Water Bill',
    'கேபிள் டிவி': 'Cable TV Bill',
    'டிஷ் டிவி': 'Dish TV Bill',
    'பில்கள் மற்றும் மின்சாரம்': 'Bills & Utilities',
    'பில்கள் & மின்சாரம்': 'Bills & Utilities',
    'current bill': 'Electricity Bill',
    'eb bill': 'Electricity Bill',
    'mobile recharge': 'Mobile Recharge',
    'gas cylinder': 'Gas Cylinder',
    'water bill': 'Water Bill',

    // Housing & Living
    'வீட்டு வாடகை': 'House Rent',
    'ரூம் வாடகை': 'Room Rent',
    'கடை வாடகை': 'Shop Rent',
    'வீட்டு அட்வான்ஸ்': 'House Advance',
    'வீட்டு சாமான்கள்': 'Home Essentials',
    'தண்ணீர் கேன்': 'Water Can',
    'வாட்டர் கேன்': 'Water Can',
    'பால் பாக்கெட்': 'Milk Packet',
    'வீட்டு வாடகை மற்றும் குடியிருப்பு': 'Rent & Housing',
    'வீட்டு வாடகை & குடியிருப்பு': 'Rent & Housing',
    'house rent': 'House Rent',
    'room rent': 'Room Rent',
    'veettu vaadagai': 'House Rent',
    'room vaadagai': 'Room Rent',
    'water can': 'Water Can',
    'milk packet': 'Milk Packet',

    // Transport & Vehicles
    'வண்டி பெட்ரோல்': 'Vehicle Petrol',
    'பைக் பெட்ரோல்': 'Bike Petrol',
    'கார் பெட்ரோல்': 'Car Petrol',
    'பைக் சர்வீஸ்': 'Bike Service',
    'கார் சர்வீஸ்': 'Car Service',
    'வண்டி சர்வீஸ்': 'Vehicle Service',
    'வண்டி ரிப்பேர்': 'Vehicle Repair',
    'பைக் ரிப்பேர்': 'Bike Repair',
    'ஆட்டோ சார்ஜ்': 'Auto Fare',
    'ஆட்டோ கட்டணம்': 'Auto Fare',
    'பஸ் டிக்கெட்': 'Bus Ticket',
    'ரயில் டிக்கெட்': 'Train Ticket',
    'ட்ரெயின் டிக்கெட்': 'Train Ticket',
    'விமான டிக்கெட்': 'Flight Ticket',
    'சினிமா டிக்கெட்': 'Movie Ticket',
    'பட டிக்கெட்': 'Movie Ticket',
    'சுங்கச்சாவடி கட்டணம்': 'Toll Charge',
    'ஆயில் மாற்று': 'Oil Change',
    'போக்குவரத்து மற்றும் எரிபொருள்': 'Transport & Fuel',
    'போக்குவரத்து & எரிபொருள்': 'Transport & Fuel',
    'வாகன சர்வீஸ் மற்றும் பராமரிப்பு': 'Vehicle Service & Care',
    'வாகன சர்வீஸ் & பராமரிப்பு': 'Vehicle Service & Care',
    'vandi petrol': 'Vehicle Petrol',
    'bike petrol': 'Bike Petrol',
    'bike service': 'Bike Service',
    'car service': 'Car Service',
    'bus ticket': 'Bus Ticket',
    'train ticket': 'Train Ticket',
    'auto fare': 'Auto Fare',

    // Health & Medicine
    'மருத்துவ செலவு': 'Medical Expense',
    'மருத்துவமனை பில்': 'Hospital Bill',
    'டாக்டர் பீஸ்': 'Doctor Consultation',
    'மருத்துவர் கட்டணம்': 'Doctor Consultation',
    'மருந்து மாத்திரை': 'Medicines & Tablets',
    'மருந்து மாத்திரைகள்': 'Medicines & Tablets',
    'இரத்த பரிசோதனை': 'Blood Test',
    'மருத்துவம் மற்றும் சுகாதாரம்': 'Health & Medical',
    'மருத்துவம் & சுகாதாரம்': 'Health & Medical',
    'doctor fees': 'Doctor Fees',
    'medical bill': 'Medical Bill',

    // Education & Books
    'பள்ளி பீஸ்': 'School Fees',
    'பள்ளி கட்டணம்': 'School Fees',
    'ஸ்கூல் பீஸ்': 'School Fees',
    'கல்லூரி பீஸ்': 'College Fees',
    'கல்லூரி கட்டணம்': 'College Fees',
    'காலேஜ் பீஸ்': 'College Fees',
    'டியூஷன் பீஸ்': 'Tuition Fees',
    'டியூஷன் கட்டணம்': 'Tuition Fees',
    'நோட்டு புத்தகம்': 'Notebook',
    'நோட்டு புக்': 'Notebook',
    'பாட புத்தகம்': 'Textbooks',
    'கல்வி மற்றும் படிப்பு': 'Education & Study',
    'கல்வி & படிப்பு': 'Education & Study',
    'school fees': 'School Fees',
    'college fees': 'College Fees',
    'tuition fees': 'Tuition Fees',

    // Temple & Donations
    'கோவில் காணிக்கை': 'Temple Donation',
    'கோயில் காணிக்கை': 'Temple Donation',
    'பூஜை பொருட்கள்': 'Pooja Items',
    'பூஜை சாமான்': 'Pooja Items',
    'கோவில் மற்றும் காணிக்கை': 'Temple & Donation',
    'கோவில் & காணிக்கை': 'Temple & Donation',
    'temple donation': 'Temple Donation',
    'pooja items': 'Pooja Items',

    // Shopping & Personal Care
    'துணி எடுத்தேன்': 'Clothes Shopping',
    'ஆடை எடுத்தேன்': 'Clothes Shopping',
    'துணி கடை': 'Textile Shop',
    'முடி வெட்டு': 'Haircut',
    'அழகு நிலையம்': 'Beauty Parlour',
    'பியூட்டி பார்லர்': 'Beauty Parlour',
    'சுய பராமரிப்பு': 'Personal Care',
    'ஷாப்பிங் மற்றும் உடைகள்': 'Shopping & Clothes',
    'ஷாப்பிங் & உடைகள்': 'Shopping & Clothes',
    'hair cut': 'Haircut',
    'beauty parlour': 'Beauty Parlour',

    // Groceries
    'மளிகை சாமான்': 'Groceries',
    'மளிகை பொருட்கள்': 'Groceries',
    'காய்கறி கடை': 'Vegetables',
    'பழங்கள் வாங்கினேன்': 'Fruits',
    'மளிகை மற்றும் தேவைகள்': 'Groceries & Daily',
    'மளிகை & தேவைகள்': 'Groceries & Daily',
    'super market': 'Supermarket',
    'd mart': 'DMart Groceries',

    // Pets & Fitness
    'செல்லப்பிராணி உணவு': 'Pet Food',
    'நாய் உணவு': 'Dog Food',
    'பூனை உணவு': 'Cat Food',
    'ஜிம் பீஸ்': 'Gym Membership',
    'ஜிம் கட்டணம்': 'Gym Membership',
    'ஜிம் மற்றும் உடற்பயிற்சி': 'Gym & Fitness',
    'ஜிம் & உடற்பயிற்சி': 'Gym & Fitness',
    'செல்லப்பிராணி பராமரிப்பு': 'Pet Care',
    'gym fees': 'Gym Membership',

    // System / Notes
    'குரல் பதிவு மூலமாக சேர்க்கப்பட்டது': 'Added via Voice Entry',
    'குரல் பதிவு': 'Voice Entry',
    'பேசியது:': 'Spoken:',
    'புதிய வகை:': 'New Category:',
  };

  /// Single Tamil & Thanglish words mapped directly to clean English.
  static final Map<String, String> _wordMap = {
    // Refreshments & Drinks
    'தேநீர்': 'Tea',
    'தேனீர்': 'Tea',
    'டீ': 'Tea',
    'காபி': 'Coffee',
    'காப்பி': 'Coffee',
    'சிற்றுண்டி': 'Refreshments',
    'தின்பண்டம்': 'Snacks',
    'புத்துணர்ச்சி': 'Refreshments',
    'ரிப்ரெஷ்மென்ட்': 'Refreshments',
    'ஜூஸ்': 'Juice',
    'ஐஸ்கிரீம்': 'Ice Cream',
    'ஸ்வீட்ஸ்': 'Sweets',
    'இனிப்பு': 'Sweets',
    'பேக்கரி': 'Bakery',
    'கேக்': 'Cake',
    'ஸ்நாக்ஸ்': 'Snacks',

    // Employee & Workplace
    'பணியாளர்': 'Employee',
    'பணியாளர்கள்': 'Staff',
    'சம்பளம்': 'Salary',
    'ஊதியம்': 'Salary',
    'கூலி': 'Wages',
    'படி': 'Allowance',
    'முன்பணம்': 'Advance',
    'போனஸ்': 'Bonus',
    'வருகை': 'Attendance',
    'அலுவலகம்': 'Office',
    'வணிகம்': 'Business',
    'வாடிக்கையாளர்': 'Client',
    'திட்டம்': 'Project',
    'டிராக்கர்': 'Tracker',
    'கண்காணிப்பு': 'Tracking',
    'வேலை': 'Work',
    'வேலையாள்': 'Worker',
    'வேலையாட்கள்': 'Workers',
    'ஓவர்டைம்': 'Overtime',
    'அலவன்ஸ்': 'Allowance',
    'அட்வான்ஸ்': 'Advance',

    // Food & Dining
    'சாப்பாடு': 'Food',
    'உணவு': 'Food',
    'ஹோட்டல்': 'Hotel Food',
    'ரெஸ்டாரன்ட்': 'Restaurant',
    'உணவகம்': 'Restaurant',
    'டிபன்': 'Breakfast',
    'பிரியாணி': 'Biryani',
    'முட்டை': 'Eggs',
    'சிக்கன்': 'Chicken',
    'மட்டன்': 'Mutton',
    'மீன்': 'Fish',
    'பீட்சா': 'Pizza',
    'பர்கர்': 'Burger',
    'தோசை': 'Dosa',
    'இட்லி': 'Idli',
    'வடை': 'Vada',
    'பொங்கல்': 'Pongal',
    'பூரி': 'Poori',
    'பரோட்டா': 'Parotta',
    'சப்பாத்தி': 'Chapathi',
    'குழம்பு': 'Curry',

    // Transport & Vehicles
    'பெட்ரோல்': 'Petrol',
    'டீசல்': 'Diesel',
    'எரிபொருள்': 'Fuel',
    'ஆட்டோ': 'Auto',
    'பஸ்': 'Bus',
    'பேருந்து': 'Bus',
    'ரயில்': 'Train',
    'ட்ரெயின்': 'Train',
    'டாக்ஸி': 'Taxi',
    'கேப்': 'Cab',
    'பைக்': 'Bike',
    'வண்டி': 'Vehicle',
    'கார்': 'Car',
    'வாகனம்': 'Vehicle',
    'டோல்': 'Toll',
    'சுங்கம்': 'Toll',
    'டிக்கெட்': 'Ticket',
    'விமானம்': 'Flight',
    'பயணம்': 'Travel',
    'சுற்றுலா': 'Tour',
    'டூர்': 'Tour',

    // Groceries & Provisions
    'மளிகை': 'Groceries',
    'காய்கறி': 'Vegetables',
    'காய்கறிகள்': 'Vegetables',
    'பழங்கள்': 'Fruits',
    'பழம்': 'Fruit',
    'பால்': 'Milk',
    'தயிர்': 'Curd',
    'நெய்': 'Ghee',
    'வெண்ணெய்': 'Butter',
    'அரிசி': 'Rice',
    'பருப்பு': 'Dhal',
    'எண்ணெய்': 'Oil',
    'சர்க்கரை': 'Sugar',
    'உப்பு': 'Salt',
    'கோதுமை': 'Wheat',
    'ரவை': 'Rava',
    'சேமியா': 'Vermicelli',
    'மசாலா': 'Masala',
    'வெங்காயம்': 'Onion',
    'தக்காளி': 'Tomato',
    'உருளைக்கிழங்கு': 'Potato',
    'இஞ்சி': 'Ginger',
    'பூண்டு': 'Garlic',
    'பச்சைமிளகாய்': 'Chilli',
    'கொத்தமல்லி': 'Coriander',
    'கறிவேப்பிலை': 'Curry Leaves',

    // Shopping & Clothes
    'ஷாப்பிங்': 'Shopping',
    'துணி': 'Clothes',
    'ஆடை': 'Dress',
    'டிரஸ்': 'Dress',
    'சட்டை': 'Shirt',
    'பேண்ட்': 'Pants',
    'வேஷ்டி': 'Dhoti',
    'புடவை': 'Saree',
    'சேலை': 'Saree',
    'செருப்பு': 'Footwear',
    'காலணி': 'Footwear',
    'ஷூ': 'Shoes',
    'நகை': 'Jewelry',
    'தங்கம்': 'Gold',
    'வெள்ளி': 'Silver',
    'வாட்ச்': 'Watch',
    'கண்ணாடி': 'Spectacles',

    // Bills & Utilities
    'கரண்ட்': 'Electricity',
    'மின்சாரம்': 'Electricity',
    'ரீசார்ஜ்': 'Recharge',
    'பில்': 'Bill',
    'வைபை': 'WiFi',
    'வைஃபை': 'WiFi',
    'இன்டர்நெட்': 'Internet',
    'கேஸ்': 'Gas',
    'சிலிண்டர்': 'Cylinder',
    'தண்ணீர்': 'Water',
    'வாட்டர்': 'Water',

    // Housing & Rent
    'வாடகை': 'Rent',
    'மெயின்டெனன்ஸ்': 'Maintenance',
    'வீடு': 'House',
    'ரூம்': 'Room',
    'கடை': 'Shop',

    // Health & Medicine
    'மருந்து': 'Medicine',
    'மருந்துகள்': 'Medicines',
    'மாத்திரை': 'Tablets',
    'மாத்திரைகள்': 'Tablets',
    'டாக்டர்': 'Doctor',
    'மருத்துவர்': 'Doctor',
    'ஆஸ்பத்திரி': 'Hospital',
    'மருத்துவமனை': 'Hospital',
    'கிளினிக்': 'Clinic',
    'டெஸ்ட்': 'Medical Test',
    'ஸ்கேன்': 'Medical Scan',

    // Education
    'படிப்பு': 'Education',
    'கல்வி': 'Education',
    'புத்தகம்': 'Books',
    'புத்தகங்கள்': 'Books',
    'புக்ஸ்': 'Books',
    'நோட்டு': 'Notebook',
    'பள்ளி': 'School',
    'ஸ்கூல்': 'School',
    'கல்லூரி': 'College',
    'காலேஜ்': 'College',
    'பீஸ்': 'Fees',
    'கட்டணம்': 'Fees',
    'டியூஷன்': 'Tuition',

    // Entertainment, Fitness & Religion
    'சினிமா': 'Cinema',
    'படம்': 'Movie',
    'திரைப்படம்': 'Movie',
    'தியேட்டர்': 'Theatre',
    'விளையாட்டு': 'Games',
    'ஜிம்': 'Gym',
    'உடற்பயிற்சி': 'Fitness',
    'யோகா': 'Yoga',
    'சலூன்': 'Salon',
    'பார்லர்': 'Parlour',
    'முடிவெட்டு': 'Haircut',
    'கோவில்': 'Temple',
    'கோயில்': 'Temple',
    'காணிக்கை': 'Donation',
    'தானம்': 'Donation',
    'தர்மம்': 'Charity',
    'பூஜை': 'Pooja',
    'சர்ச்': 'Church',
    'மசூதி': 'Mosque',
    'ரிப்பேர்': 'Repair',
    'பழுது': 'Repair',
    'சர்வீஸ்': 'Service',
    'பஞ்சர்': 'Puncture',
    'செல்லப்பிராணி': 'Pet',
    'நாய்': 'Dog',
    'பூனை': 'Cat',

    // Common words
    'செலவு': 'Expense',
    'செலவுகள்': 'Expenses',
    'பணம்': 'Money',
    'மற்றும்': '&',
    'கூட': '&',

    // Thanglish mappings
    'theeneer': 'Tea',
    'theneer': 'Tea',
    'selavu': 'Expense',
    'selavugal': 'Expenses',
    'sambalam': 'Salary',
    'paniyaalar': 'Employee',
    'kooli': 'Wages',
    'saapadu': 'Food',
    'saappadu': 'Food',
    'unavu': 'Food',
    'vaadagai': 'Rent',
    'minsaram': 'Electricity',
    'minsaaram': 'Electricity',
    'marunthu': 'Medicine',
    'maathirai': 'Tablets',
    'kaaikari': 'Vegetables',
    'kaikari': 'Vegetables',
    'thuni': 'Clothes',
    'vandi': 'Vehicle',
    'kadai': 'Shop',
    'kattanam': 'Fees',
    'panam': 'Money',
    'tiffin': 'Breakfast',
    'biryani': 'Biryani',
    'petrol': 'Petrol',
    'diesel': 'Diesel',
    'auto': 'Auto',
    'bus': 'Bus',
    'train': 'Train',
    'eb': 'Electricity',
  };

  /// Common Tamil employee / client names mapped to clean English.
  static final Map<String, String> _nameMap = {
    'சரவணன்': 'Saravanan',
    'சுரேஷ்': 'Suresh',
    'ரமேஷ்': 'Ramesh',
    'கார்த்திக்': 'Karthik',
    'விஜய்': 'Vijay',
    'அஜித்': 'Ajith',
    'செந்தில்': 'Senthil',
    'முருகன்': 'Murugan',
    'குமார்': 'Kumar',
    'ராஜா': 'Raja',
    'அருண்': 'Arun',
    'பிரபு': 'Prabhu',
    'தினேஷ்': 'Dinesh',
    'மணி': 'Mani',
    'சிவா': 'Siva',
    'பாலு': 'Balu',
    'கணேஷ்': 'Ganesh',
    'பிரகாஷ்': 'Prakash',
    'சக்தி': 'Sakthi',
    'பாலா': 'Bala',
    'அன்பு': 'Anbu',
    'தேவா': 'Deva',
    'செல்வம்': 'Selvam',
    'முத்து': 'Muthu',
    'வேல்': 'Vel',
    'ரவி': 'Ravi',
    'பாபு': 'Babu',
    'மோகன்': 'Mohan',
    'கண்ணன்': 'Kannan',
    'ராஜேஷ்': 'Rajesh',
    'மணிகண்டன்': 'Manikandan',
    'வெங்கட்': 'Venkat',
    'விவேக்': 'Vivek',
    'அசோக்': 'Ashok',
    'சங்கர்': 'Shankar',
    'ஹரி': 'Hari',
    'ஆனந்த்': 'Anand',
    'விக்னேஷ்': 'Vignesh',
    'அரவிந்த்': 'Aravind',
    'சதீஷ்': 'Satheesh',
    'தனசேகர்': 'Dhanasekar',
    'சுப்பிரமணி': 'Subramani',
    'பாலமுருகன்': 'Balamurugan',
    'மகேஷ்': 'Mahesh',
  };

  /// Multi-word English phrases mapped directly to clear Tamil equivalents.
  static final Map<String, String> _englishToTamilPhrases = {
    // Refreshments
    'tea & refreshments': 'தேநீர் & சிற்றுண்டி',
    'tea and refreshments': 'தேநீர் & சிற்றுண்டி',
    'refreshments & tea': 'தேநீர் & சிற்றுண்டி',
    'tea expense': 'தேநீர் செலவு',
    'coffee expense': 'காபி செலவு',
    'tea & snacks': 'டீ & சிற்றுண்டி',
    'tea and snacks': 'டீ & சிற்றுண்டி',
    'coffee & snacks': 'காபி & சிற்றுண்டி',
    'tea & coffee': 'டீ & காபி',
    'tea and coffee': 'டீ & காபி',
    'refreshments': 'புத்துணர்ச்சி & தேநீர்',

    // Employee & Workplace
    'employee tracker': 'பணியாளர் டிராக்கர்',
    'employee tracking': 'பணியாளர் கண்காணிப்பு',
    'employee salary': 'பணியாளர் சம்பளம்',
    'staff salary': 'பணியாளர் சம்பளம்',
    'staff allowance': 'பணியாளர் படி',
    'employee allowance': 'பணியாளர் படி',
    'staff advance': 'பணியாளர் முன்பணம்',
    'employee advance': 'பணியாளர் முன்பணம்',
    'overtime pay': 'கூடுதல் பணி ஊதியம்',
    'overtime': 'கூடுதல் பணி',
    'office expense': 'அலுவலக செலவு',
    'office expenses': 'அலுவலக செலவுகள்',
    'office rent': 'அலுவலக வாடகை',
    'office supplies': 'அலுவலக பொருட்கள்',
    'office equipment': 'அலுவலக உபகரணங்கள்',
    'business travel': 'வணிக பயணம்',
    'client meeting': 'வாடிக்கையாளர் சந்திப்பு',
    'client dinner': 'வாடிக்கையாளர் இரவு உணவு',
    'team lunch': 'குழு மதிய உணவு',
    'lunch with team': 'குழுவுடன் மதிய உணவு',
    'team snacks': 'குழு சிற்றுண்டி',
    'employee & salary': 'பணியாளர் & சம்பளம்',
    'employee and salary': 'பணியாளர் & சம்பளம்',
    'office & business': 'அலுவலகம் & வணிகம்',
    'office and business': 'அலுவலகம் & வணிகம்',

    // Food & Dining
    'food & dining': 'உணவு & உணவகம்',
    'food and dining': 'உணவு & உணவகம்',
    'lunch biryani': 'மதிய பிரியாணி',
    'biryani lunch': 'பிரியாணி மதிய உணவு',
    'hotel food': 'ஹோட்டல் சாப்பாடு',
    'hotel bill': 'ஹோட்டல் பில்',
    'food expense': 'உணவு செலவு',

    // Transport & Fuel
    'transport & fuel': 'போக்குவரத்து & எரிபொருள்',
    'transport and fuel': 'போக்குவரத்து & எரிபொருள்',
    'petrol bunk': 'பெட்ரோல் பங்கு',
    'bike fuel': 'பைக் பெட்ரோல்',
    'vehicle petrol': 'வண்டி பெட்ரோல்',
    'bike petrol': 'பைக் பெட்ரோல்',
    'car petrol': 'கார் பெட்ரோல்',
    'bike service': 'பைக் சர்வீஸ்',
    'car service': 'கார் சர்வீஸ்',
    'vehicle service': 'வாகன சர்வீஸ்',
    'bus ticket': 'பேருந்து டிக்கெட்',
    'train ticket': 'ரயில் டிக்கெட்',
    'flight ticket': 'விமான டிக்கெட்',
    'toll charge': 'சுங்கச்சாவடி கட்டணம்',
    'auto fare': 'ஆட்டோ கட்டணம்',
    'oil change': 'ஆயில் மாற்று',
    'vehicle service & care': 'வாகன சர்வீஸ் & பராமரிப்பு',
    'vehicle service and care': 'வாகன சர்வீஸ் & பராமரிப்பு',

    // Bills & Utilities
    'bills & utilities': 'பில்கள் & மின்சாரம்',
    'bills and utilities': 'பில்கள் & மின்சாரம்',
    'electricity bill': 'மின்சார பில்',
    'eb bill': 'மின்சார பில்',
    'current bill': 'மின்சார பில்',
    'mobile recharge': 'மொபைல் ரீசார்ஜ்',
    'phone recharge': 'போன் ரீசார்ஜ்',
    'wifi bill': 'வைஃபை பில்',
    'internet bill': 'இன்டர்நெட் பில்',
    'gas cylinder': 'கேஸ் சிலிண்டர்',
    'water bill': 'தண்ணீர் பில்',

    // Housing & Rent
    'rent & housing': 'வீட்டு வாடகை',
    'rent and housing': 'வீட்டு வாடகை',
    'house rent': 'வீட்டு வாடகை',
    'room rent': 'ரூம் வாடகை',
    'shop rent': 'கடை வாடகை',
    'house advance': 'வீட்டு அட்வான்ஸ்',
    'water can': 'தண்ணீர் கேன்',
    'milk packet': 'பால் பாக்கெட்',

    // Groceries
    'groceries & daily': 'மளிகை & தேவைகள்',
    'groceries and daily': 'மளிகை & தேவைகள்',
    'groceries & mart': 'மளிகை & தேவைகள்',
    'groceries and mart': 'மளிகை & தேவைகள்',
    'grocery shopping': 'மளிகை ஷாப்பிங்',
    'vegetable market': 'காய்கறி சந்தை',

    // Shopping
    'shopping & clothes': 'ஷாப்பிங் & உடைகள்',
    'shopping and clothes': 'ஷாப்பிங் & உடைகள்',
    'clothes shopping': 'ஆடை ஷாப்பிங்',
    'personal care & salon': 'சுய பராமரிப்பு',
    'personal care': 'சுய பராமரிப்பு',
    'hair cut': 'முடி வெட்டு',
    'haircut': 'முடி வெட்டு',
    'beauty parlour': 'பியூட்டி பார்லர்',

    // Health
    'health & medical': 'மருத்துவம் & சுகாதாரம்',
    'health and medical': 'மருத்துவம் & சுகாதாரம்',
    'medical expense': 'மருத்துவ செலவு',
    'medical bill': 'மருத்துவ பில்',
    'hospital bill': 'மருத்துவமனை பில்',
    'doctor consultation': 'மருத்துவர் கட்டணம்',
    'doctor fees': 'டாக்டர் கட்டணம்',
    'medicines & tablets': 'மருந்து மாத்திரைகள்',
    'medicines and tablets': 'மருந்து மாத்திரைகள்',

    // Education
    'education & study': 'கல்வி & படிப்பு',
    'education and study': 'கல்வி & படிப்பு',
    'school fees': 'பள்ளி கட்டணம்',
    'college fees': 'கல்லூரி கட்டணம்',
    'tuition fees': 'டியூஷன் கட்டணம்',
    'note book': 'நோட்டு புத்தகம்',
    'notebook': 'நோட்டு புத்தகம்',
    'text books': 'பாட புத்தகங்கள்',

    // Temple & Fitness & Pets
    'temple & donation': 'கோவில் & காணிக்கை',
    'temple and donation': 'கோவில் & காணிக்கை',
    'temple donation': 'கோவில் காணிக்கை',
    'pooja items': 'பூஜை பொருட்கள்',
    'gym & fitness': 'ஜிம் & உடற்பயிற்சி',
    'gym and fitness': 'ஜிம் & உடற்பயிற்சி',
    'gym membership': 'ஜிம் கட்டணம்',
    'gym fees': 'ஜிம் கட்டணம்',
    'pet care': 'செல்லப்பிராணி பராமரிப்பு',
    'general': 'பொதுவானவை',
    'other': 'மற்றவை',
  };

  /// Single English words mapped to Tamil equivalents.
  static final Map<String, String> _englishToTamilWords = {
    'employee': 'பணியாளர்',
    'employees': 'பணியாளர்கள்',
    'staff': 'பணியாளர்கள்',
    'salary': 'சம்பளம்',
    'wages': 'கூலி',
    'allowance': 'படி',
    'advance': 'முன்பணம்',
    'bonus': 'போனஸ்',
    'overtime': 'கூடுதல் பணி',
    'attendance': 'வருகை',
    'office': 'அலுவலகம்',
    'client': 'வாடிக்கையாளர்',
    'project': 'திட்டம்',
    'meeting': 'சந்திப்பு',
    'tracker': 'டிராக்கர்',
    'tracking': 'கண்காணிப்பு',

    'tea': 'தேநீர்',
    'coffee': 'காபி',
    'snacks': 'சிற்றுண்டி',
    'lunch': 'மதிய உணவு',
    'dinner': 'இரவு உணவு',
    'breakfast': 'காலை உணவு',
    'tiffin': 'டிபன்',
    'food': 'உணவு',
    'meal': 'உணவு',
    'meals': 'சாப்பாடு',
    'biryani': 'பிரியாணி',
    'hotel': 'ஹோட்டல்',
    'restaurant': 'உணவகம்',
    'juice': 'ஜூஸ்',
    'sweets': 'இனிப்பு',
    'refreshments': 'சிற்றுண்டி & தேநீர்',

    'petrol': 'பெட்ரோல்',
    'diesel': 'டீசல்',
    'fuel': 'எரிபொருள்',
    'auto': 'ஆட்டோ',
    'bus': 'பேருந்து',
    'train': 'ரயில்',
    'bike': 'பைக்',
    'car': 'கார்',
    'vehicle': 'வாகனம்',
    'ticket': 'டிக்கெட்',
    'toll': 'டோல்',
    'travel': 'பயணம்',
    'tour': 'சுற்றுலா',

    'groceries': 'மளிகை பொருட்கள்',
    'grocery': 'மளிகை',
    'vegetables': 'காய்கறிகள்',
    'vegetable': 'காய்கறி',
    'fruits': 'பழங்கள்',
    'milk': 'பால்',
    'rice': 'அரிசி',
    'dhal': 'பருப்பு',
    'oil': 'எண்ணெய்',

    'recharge': 'ரீசார்ஜ்',
    'electricity': 'மின்சாரம்',
    'bill': 'பில்',
    'bills': 'பில்கள்',
    'wifi': 'வைஃபை',
    'gas': 'கேஸ்',
    'water': 'தண்ணீர்',

    'rent': 'வாடகை',
    'room': 'ரூம்',
    'house': 'வீடு',
    'maintenance': 'பராமரிப்பு',

    'shopping': 'ஷாப்பிங்',
    'clothes': 'உடைகள்',
    'dress': 'ஆடை',
    'shirt': 'சட்டை',
    'pants': 'பேண்ட்',

    'medicine': 'மருந்து',
    'medicines': 'மருந்துகள்',
    'tablet': 'மாத்திரை',
    'doctor': 'மருத்துவர்',
    'hospital': 'மருத்துவமனை',
    'health': 'சுகாதாரம்',

    'education': 'கல்வி',
    'study': 'படிப்பு',
    'school': 'பள்ளி',
    'college': 'கல்லூரி',
    'fees': 'கட்டணம்',
    'books': 'புத்தகங்கள்',

    'gym': 'ஜிம்',
    'fitness': 'உடற்பயிற்சி',
    'temple': 'கோவில்',
    'donation': 'காணிக்கை',
    'service': 'சர்வீஸ்',
    'repair': 'பழுது',
    'expense': 'செலவு',
    'expenses': 'செலவுகள்',
    'cash': 'ரொக்கம்',
    'card': 'அட்டை',
    'bank': 'வங்கி',
    'upi': 'யுபிஐ',
  };

  /// Common Tamil filler verbs, numbers, and action words to clean out so they
  /// never turn into awkward Thanglish words (e.g. 'poattaen', 'vaanginaen').
  static final List<String> _verbsAndFillersToStrip = [
    'போட்டேன்', 'போட்டது', 'போட்டோம்', 'போடப்பட்டது', 'போட்டாங்க',
    'வாங்கினேன்', 'வாங்குனேன்', 'வாங்கிட்டேன்', 'வாங்கியது', 'வாங்கியவை', 'வாங்கினது',
    'கொடுத்தேன்', 'கொடுத்தது', 'கொடுத்தோம்', 'கொடுத்தாச்சு', 'கொடுக்கப்பட்டது',
    'செலுத்தினேன்', 'செலுத்தியது', 'செலுத்தப்பட்டது', 'செலுத்தியவை',
    'கட்டினேன்', 'கட்டியது', 'கட்டுனேன்', 'கட்டியாச்சு',
    'சாப்பிட்டேன்', 'சாப்பிட்டோம்', 'சாப்ட்டேன்', 'சாப்பிட்டது',
    'குடித்தேன்', 'குடிச்சேன்', 'குடித்தது',
    'பண்ணினேன்', 'செய்தேன்', 'பண்ணினது', 'செஞ்சேன்', 'பண்ணியது',
    'எடுத்தேன்', 'எடுத்தது', 'எடுத்தோம்',
    'செலவாச்சு', 'செலவானது',
    'இன்னைக்கு', 'நேத்து', 'இன்று', 'நேற்று',
    'ரூபாய்', 'ரூபாய்கள்', 'ரூவா', 'ரூ',
    'க்காக', 'க்கு', 'ற்கு', 'உக்கு',
    'poattaen', 'pottaen', 'vaanginaen', 'vaanginen', 'koduthaen', 'koduthen',
    'kattinaen', 'kattinen', 'saappittaen', 'kudichaen', 'eduthaen',
    'roobai', 'roopai', 'rubai', 'rs', 'inr'
  ];

  /// Pre-splits common unspaced Tamil compound words so they can be matched
  /// accurately against dictionary words.
  static String _splitTamilCompounds(String text) {
    String res = text;
    final compoundReplacements = {
      'டீசெலவு': 'டீ செலவு',
      'தேநீர்செலவு': 'தேநீர் செலவு',
      'தேனீர்செலவு': 'தேநீர் செலவு',
      'காபிசெலவு': 'காபி செலவு',
      'காப்பிசெலவு': 'காபி செலவு',
      'சாப்பாட்டுசெலவு': 'சாப்பாடு செலவு',
      'சாப்பாட்டுச்செலவு': 'சாப்பாடு செலவு',
      'பெட்ரோல்செலவு': 'பெட்ரோல் செலவு',
      'வண்டிசெலவு': 'வண்டி செலவு',
      'பயணச்செலவு': 'பயணம் செலவு',
      'பயணசெலவு': 'பயணம் செலவு',
      'வாடகைசெலவு': 'வாடகை செலவு',
      'அலுவலகச்செலவு': 'அலுவலக செலவு',
      'மருத்துவச்செலவு': 'மருத்துவம் செலவு',
      'மருத்துவசெலவு': 'மருத்துவம் செலவு',
      'கரண்ட்பில்': 'கரண்ட் பில்',
      'வாட்டர்பில்': 'வாட்டர் பில்',
      'கேஸ்பில்': 'கேஸ் பில்',
      'பள்ளிபீஸ்': 'பள்ளி பீஸ்',
      'கல்லூரிபீஸ்': 'கல்லூரி பீஸ்',
      'டியூஷன்பீஸ்': 'டியூஷன் பீஸ்',
      'பைக்ரிப்பேர்': 'பைக் ரிப்பேர்',
      'கார்ரிப்பேர்': 'கார் ரிப்பேர்',
      'வண்டிரிப்பேர்': 'வண்டி ரிப்பேர்',
      'ஆட்டோசார்ஜ்': 'ஆட்டோ சார்ஜ்',
      'ஆட்டோகட்டணம்': 'ஆட்டோ கட்டணம்',
      'வீட்டுவாடகை': 'வீட்டு வாடகை',
      'ரூம்வாடகை': 'ரூம் வாடகை',
      'கடைவாடகை': 'கடை வாடகை',
      'மளிகைசாமான்': 'மளிகை சாமான்',
      'மளிகைபொருட்கள்': 'மளிகை பொருட்கள்',
      'பால்பாக்கெட்': 'பால் பாக்கெட்',
      'பணியாளர்சம்பளம்': 'பணியாளர் சம்பளம்',
    };

    for (final entry in compoundReplacements.entries) {
      res = res.replaceAll(entry.key, entry.value);
    }
    return res;
  }

  /// Translates a given Tamil or Thanglish speech string into a clean English title/description.
  /// Guarantees that the output is in TRUE English, NEVER phonetic Thanglish.
  static String translate(String text) {
    if (text.trim().isEmpty) return '';

    String work = text.trim();

    // 1. Pre-process: split unspaced compound words
    work = _splitTamilCompounds(work);

    // 2. Strip filler verbs, currency terms, and actions so they do not pollute output
    for (final verb in _verbsAndFillersToStrip) {
      work = work.replaceAll(RegExp(r'\b' + RegExp.escape(verb) + r'\b', caseSensitive: false), ' ');
      // Also match without word boundary for Tamil script
      work = work.replaceAll(verb, ' ');
    }

    // 3. Match whole compound phrases first (sorted descending by length)
    final sortedPhrases = _phraseMap.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final phrase in sortedPhrases) {
      final pattern = RegExp(RegExp.escape(phrase), caseSensitive: false);
      if (pattern.hasMatch(work)) {
        work = work.replaceAll(pattern, ' ${_phraseMap[phrase]!} ');
      }
    }

    // 4. Match single Tamil & Thanglish words (sorted descending by length)
    final sortedWords = _wordMap.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final word in sortedWords) {
      final pattern = RegExp(RegExp.escape(word), caseSensitive: false);
      if (pattern.hasMatch(work)) {
        work = work.replaceAll(pattern, ' ${_wordMap[word]!} ');
      }
    }

    // 5. Match common Tamil names (e.g. Saravanan, Suresh, Karthik)
    final sortedNames = _nameMap.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final name in sortedNames) {
      if (work.contains(name)) {
        work = work.replaceAll(name, ' ${_nameMap[name]!} ');
      }
    }

    // 6. Semantic Sub-Word / Root Fallback:
    // If ANY word still contains Tamil characters, convert by its semantic root
    // instead of phonetically transliterating into Thanglish!
    if (hasTamil(work)) {
      final tokens = work.split(RegExp(r'\s+'));
      final translatedTokens = <String>[];

      for (final tok in tokens) {
        if (!hasTamil(tok)) {
          translatedTokens.add(tok);
          continue;
        }

        // Detect root meaning
        final semantic = _semanticRootTranslate(tok);
        if (semantic.isNotEmpty) {
          translatedTokens.add(semantic);
        }
      }
      work = translatedTokens.join(' ');
    }

    // 7. Clean up multiple spaces, punctuation, isolated dashes/symbols
    work = work
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[&,\s\-]+|[&,\s\-]+$'), '')
        .trim();

    if (work.isEmpty) return 'Expense';

    // 8. Capitalize nicely in Title Case
    return work.split(' ').map((w) {
      if (w.isEmpty) return '';
      if (w.toLowerCase() == '&' || w.toLowerCase() == 'and') return '&';
      return w[0].toUpperCase() + (w.length > 1 ? w.substring(1) : '');
    }).join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Identifies the semantic root of an unknown or derived Tamil word
  /// and returns a clean English noun, NEVER raw Thanglish letters.
  static String _semanticRootTranslate(String word) {
    final lower = word.toLowerCase();

    // Tea & Refreshments
    if (lower.contains('தேநீ') || lower.contains('தேனீ') || lower.contains('டீ') ||
        lower.contains('காபி') || lower.contains('காப்பி') || lower.contains('சிற்றுண்டி') ||
        lower.contains('புத்துணர்ச்சி') || lower.contains('தின்பண்டம்')) {
      return 'Tea & Refreshments';
    }

    // Food & Dining
    if (lower.contains('சாப்ப') || lower.contains('உண') || lower.contains('ஹோட்ட') ||
        lower.contains('டிப') || lower.contains('பிரியா') || lower.contains('தோசை') ||
        lower.contains('இட்லி') || lower.contains('வடை') || lower.contains('பூரி')) {
      return 'Food';
    }

    // Employee & Salary
    if (lower.contains('சம்பள') || lower.contains('பணியா') || lower.contains('வேலை') ||
        lower.contains('கூலி') || lower.contains('முன்பண') || lower.contains('படி') ||
        lower.contains('ஊதிய')) {
      return 'Salary';
    }

    // Transport & Fuel
    if (lower.contains('பெட்ரோ') || lower.contains('டீச') || lower.contains('வண்டி') ||
        lower.contains('பைக்') || lower.contains('கார்') || lower.contains('ஆட்டோ') ||
        lower.contains('பஸ்') || lower.contains('ரயில்') || lower.contains('வாகன') ||
        lower.contains('எரிபொரு') || lower.contains('டிக்கெ')) {
      return 'Transport';
    }

    // Groceries
    if (lower.contains('மளிக') || lower.contains('காய்க') || lower.contains('பழ') ||
        lower.contains('அரிசி') || lower.contains('பால்') || lower.contains('பருப்') ||
        lower.contains('எண்ணெ')) {
      return 'Groceries';
    }

    // Bills & Utilities
    if (lower.contains('பில்') || lower.contains('மின்') || lower.contains('கரண்') ||
        lower.contains('ரீசார்') || lower.contains('கேஸ்') || lower.contains('வைபை') ||
        lower.contains('தண்ணீ')) {
      return 'Bill';
    }

    // Housing & Rent
    if (lower.contains('வாடக') || lower.contains('வீடு') || lower.contains('ரூம்') ||
        lower.contains('அட்வான்')) {
      return 'Rent';
    }

    // Health
    if (lower.contains('மருந்') || lower.contains('மருத்துவ') || lower.contains('டாக்ட') ||
        lower.contains('மாத்திர') || lower.contains('ஆஸ்பத்திரி') || lower.contains('கிளினி')) {
      return 'Medicine';
    }

    // Shopping
    if (lower.contains('துணி') || lower.contains('ஆடை') || lower.contains('சட்டை') ||
        lower.contains('சேலை') || lower.contains('ஷாப்பிங்') || lower.contains('செருப்')) {
      return 'Clothes';
    }

    // Education
    if (lower.contains('பள்ளி') || lower.contains('கல்லூரி') || lower.contains('படிப்') ||
        lower.contains('கல்வி') || lower.contains('புத்தக') || lower.contains('பீஸ்')) {
      return 'Education';
    }

    // Entertainment
    if (lower.contains('சினிமா') || lower.contains('பட') || lower.contains('திரை') ||
        lower.contains('தியேட்ட') || lower.contains('விளையாட்')) {
      return 'Entertainment';
    }

    // Fitness
    if (lower.contains('ஜிம்') || lower.contains('உடற்பயி') || lower.contains('யோகா')) {
      return 'Fitness';
    }

    // Temple
    if (lower.contains('கோவி') || lower.contains('காணிக்') || lower.contains('பூஜை') ||
        lower.contains('தான') || lower.contains('தர்ம')) {
      return 'Donation';
    }

    // Maintenance
    if (lower.contains('சர்வீ') || lower.contains('ரிப்பே') || lower.contains('பழுது')) {
      return 'Service';
    }

    // Generic
    if (lower.contains('செலவ')) {
      return 'Expense';
    }

    return '';
  }

  /// Translates Tamil or Thanglish text to clean English.
  static String translateToEnglish(String text) {
    if (text.trim().isEmpty) return '';
    if (!hasTamil(text) && !hasThanglish(text)) return text;
    return translate(text);
  }

  /// Translates English text to Tamil.
  static String translateToTamil(String text) {
    if (text.trim().isEmpty) return '';
    if (hasTamil(text)) return text; // Already in Tamil

    String work = text.trim();

    // 1. Check whole compound phrase matches first (case-insensitive)
    final sortedPhrases = _englishToTamilPhrases.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final phrase in sortedPhrases) {
      final pattern = RegExp(r'\b' + RegExp.escape(phrase) + r'\b', caseSensitive: false);
      if (pattern.hasMatch(work)) {
        work = work.replaceAll(pattern, _englishToTamilPhrases[phrase]!);
      }
    }

    // 2. Check individual word matches
    final sortedWords = _englishToTamilWords.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final word in sortedWords) {
      final pattern = RegExp(r'\b' + RegExp.escape(word) + r'\b', caseSensitive: false);
      if (pattern.hasMatch(work)) {
        work = work.replaceAll(pattern, _englishToTamilWords[word]!);
      }
    }

    return work.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Bidirectional Category Name Translator.
  /// Guarantees that when English is active, any Tamil or Thanglish category
  /// name is displayed in proper, beautiful English.
  static String translateCategoryName(String name, bool isTa) {
    if (name.trim().isEmpty) return isTa ? 'பொதுவானவை' : 'General';
    final lower = name.toLowerCase().trim();

    if (isTa) {
      // English -> Tamil
      if (hasTamil(name)) return name;

      if (lower.contains('tea') || lower.contains('refresh') || lower.contains('coffee') || lower.contains('snack')) {
        return 'தேநீர் & சிற்றுண்டி';
      }
      if (lower.contains('employee') || lower.contains('staff') || lower.contains('salary') || lower.contains('wage')) {
        return 'பணியாளர் & சம்பளம்';
      }
      if (lower.contains('food') || lower.contains('dining') || lower.contains('restaurant') || lower.contains('hotel')) {
        return 'உணவு & உணவகம்';
      }
      if (lower.contains('transport') || lower.contains('fuel') || lower.contains('petrol') || lower.contains('auto') || lower.contains('bike')) {
        return 'போக்குவரத்து & எரிபொருள்';
      }
      if (lower.contains('grocer') || lower.contains('mart') || lower.contains('daily') || lower.contains('provision') || lower.contains('vegetable')) {
        return 'மளிகை & தேவைகள்';
      }
      if (lower.contains('bill') || lower.contains('utilit') || lower.contains('electric') || lower.contains('recharge')) {
        return 'பில்கள் & மின்சாரம்';
      }
      if (lower.contains('shop') || lower.contains('cloth') || lower.contains('dress')) {
        return 'ஷாப்பிங் & உடைகள்';
      }
      if (lower.contains('health') || lower.contains('medic') || lower.contains('doctor') || lower.contains('hospital')) {
        return 'மருத்துவம் & சுகாதாரம்';
      }
      if (lower.contains('entertain') || lower.contains('movie') || lower.contains('cinema')) {
        return 'பொழுதுபோக்கு & சினிமா';
      }
      if (lower.contains('educat') || lower.contains('study') || lower.contains('school') || lower.contains('college')) {
        return 'கல்வி & படிப்பு';
      }
      if (lower.contains('gym') || lower.contains('fitness') || lower.contains('workout')) {
        return 'ஜிம் & உடற்பயிற்சி';
      }
      if (lower.contains('rent') || lower.contains('hous') || lower.contains('room')) {
        return 'வீட்டு வாடகை';
      }
      if (lower.contains('temple') || lower.contains('donat') || lower.contains('pooja')) {
        return 'கோவில் & காணிக்கை';
      }
      if (lower.contains('personal') || lower.contains('salon') || lower.contains('haircut')) {
        return 'சுய பராமரிப்பு';
      }
      if (lower.contains('vehicle') || lower.contains('repair') || lower.contains('service')) {
        return 'வாகன சர்வீஸ் & பராமரிப்பு';
      }
      if (lower.contains('pet')) {
        return 'செல்லப்பிராணி பராமரிப்பு';
      }
      if (lower.contains('office') || lower.contains('business')) {
        return 'அலுவலகம் & வணிகம்';
      }
      if (lower.contains('other') || lower.contains('general')) {
        return 'பொதுவானவை';
      }
      return translateToTamil(name);
    } else {
      // Tamil / Thanglish -> English (Guarantees NO Thanglish!)
      if (!hasTamil(name) && !hasThanglish(name)) return name;

      // 1. Refreshments / Tea
      if (name.contains('தேநீர்') || name.contains('தேனீர்') || name.contains('டீ') ||
          name.contains('காபி') || name.contains('காப்பி') || name.contains('சிற்றுண்டி') ||
          name.contains('தின்பண்டம்') || name.contains('புத்துணர்ச்சி') ||
          lower.contains('theeneer') || lower.contains('theneer') || lower.contains('refreshment')) {
        return 'Tea & Refreshments';
      }

      // 2. Employee & Salary
      if (name.contains('பணியாளர்') || name.contains('சம்பளம்') || name.contains('ஊதியம்') ||
          name.contains('கூலி') || name.contains('முன்பணம்') || name.contains('வேலை') ||
          name.contains('படி') || lower.contains('sambalam') || lower.contains('paniyaalar') ||
          lower.contains('kooli') || lower.contains('munpanam')) {
        return 'Employee & Salary';
      }

      // 3. Food & Dining
      if (name.contains('உணவு') || name.contains('உணவகம்') || name.contains('சாப்பாடு') ||
          name.contains('ஹோட்டல்') || name.contains('ரெஸ்டாரன்ட்') || name.contains('டிபன்') ||
          name.contains('பிரியாணி') || lower.contains('saapadu') || lower.contains('saappadu') ||
          lower.contains('unavu')) {
        return 'Food & Dining';
      }

      // 4. Transport & Fuel
      if (name.contains('போக்குவரத்து') || name.contains('எரிபொருள்') || name.contains('பெட்ரோல்') ||
          name.contains('டீசல்') || name.contains('வண்டி') || name.contains('வாகனம்') ||
          name.contains('ஆட்டோ') || name.contains('பஸ்') || name.contains('ரயில்') ||
          name.contains('டிக்கெட்') || lower.contains('vandi') || lower.contains('petrol')) {
        return 'Transport & Fuel';
      }

      // 5. Groceries & Daily
      if (name.contains('மளிகை') || name.contains('தேவைகள்') || name.contains('காய்கறி') ||
          name.contains('பழம்') || name.contains('பால்') || name.contains('அரிசி') ||
          name.contains('கடை') || lower.contains('maligai') || lower.contains('kaaikari') ||
          lower.contains('kaikari')) {
        return 'Groceries & Daily';
      }

      // 6. Bills & Utilities
      if (name.contains('பில்') || name.contains('மின்சாரம்') || name.contains('கரண்ட்') ||
          name.contains('ரீசார்ஜ்') || name.contains('கேஸ்') || name.contains('வைபை') ||
          name.contains('இன்டர்நெட்') || name.contains('தண்ணீர்') || lower.contains('minsaram') ||
          lower.contains('minsaaram')) {
        return 'Bills & Utilities';
      }

      // 7. Shopping & Clothes
      if (name.contains('ஷாப்பிங்') || name.contains('உடை') || name.contains('துணி') ||
          name.contains('ஆடை') || name.contains('சட்டை') || name.contains('சேலை') ||
          name.contains('நகை') || lower.contains('thuni')) {
        return 'Shopping & Clothes';
      }

      // 8. Health & Medical
      if (name.contains('மருத்துவம்') || name.contains('சுகாதாரம்') || name.contains('மருந்து') ||
          name.contains('மாத்திரை') || name.contains('மருத்துவர்') || name.contains('டாக்டர்') ||
          name.contains('மருத்துவமனை') || name.contains('ஆஸ்பத்திரி') || lower.contains('marunthu')) {
        return 'Health & Medical';
      }

      // 9. Entertainment
      if (name.contains('பொழுதுபோக்கு') || name.contains('சினிமா') || name.contains('திரைப்படம்') ||
          name.contains('படம்') || name.contains('தியேட்டர்')) {
        return 'Entertainment & Leisure';
      }

      // 10. Education
      if (name.contains('கல்வி') || name.contains('படிப்பு') || name.contains('பள்ளி') ||
          name.contains('கல்லூரி') || name.contains('டியூஷன்') || name.contains('புத்தகம்') ||
          name.contains('பீஸ்')) {
        return 'Education & Study';
      }

      // 11. Gym & Fitness
      if (name.contains('ஜிம்') || name.contains('உடற்பயிற்சி') || name.contains('யோகா')) {
        return 'Gym & Fitness';
      }

      // 12. Rent & Housing
      if (name.contains('வாடகை') || name.contains('வீடு') || name.contains('ரூம்') ||
          name.contains('அட்வான்ஸ்') || name.contains('பராமரிப்பு') || lower.contains('vaadagai')) {
        return 'Rent & Housing';
      }

      // 13. Temple & Donation
      if (name.contains('கோவில்') || name.contains('கோயில்') || name.contains('காணிக்கை') ||
          name.contains('தானம்') || name.contains('பூஜை')) {
        return 'Temple & Donation';
      }

      // 14. Personal Care
      if (name.contains('சுய பராமரிப்பு') || name.contains('சலூன்') || name.contains('பார்லர்') ||
          name.contains('முடி வெட்டு')) {
        return 'Personal Care & Salon';
      }

      // 15. Vehicle Service
      if (name.contains('வாகனம்') || name.contains('சர்வீஸ்') || name.contains('பழுது') ||
          name.contains('ரிப்பேர்')) {
        return 'Vehicle Service & Care';
      }

      // 16. Pet Care
      if (name.contains('செல்லப்பிராணி') || name.contains('நாய்') || name.contains('பூனை')) {
        return 'Pet Care';
      }

      // 17. Office & Business
      if (name.contains('அலுவலகம்') || name.contains('வணிகம்')) {
        return 'Office & Business';
      }

      // 18. General
      if (name.contains('பொது') || name.contains('மற்றவை')) {
        return 'General';
      }

      // Custom category: translate through our clean English dictionary
      final clean = translateToEnglish(name);
      if (hasTamil(clean) || hasThanglish(clean) || clean.trim().isEmpty) {
        return 'Other Expense';
      }
      return clean;
    }
  }

  /// Bidirectional expense title translator.
  /// Translates Tamil/Thanglish titles into professional English, e.g.:
  /// 'தேநீர் செலவு 500' -> 'Tea Expense 500'
  /// 'சரவணன் சம்பளம்' -> 'Saravanan Salary'
  static String translateExpenseTitle(String title, bool isTa) {
    if (title.trim().isEmpty) return isTa ? 'புதிய செலவு' : 'New Expense';
    if (isTa) {
      return translateToTamil(title);
    } else {
      return translateToEnglish(title);
    }
  }

  /// Bidirectional expense notes translator.
  static String translateNotes(String notes, bool isTa) {
    if (notes.trim().isEmpty) return '';
    if (isTa) {
      return translateToTamil(notes);
    } else {
      return translateToEnglish(notes);
    }
  }

  /// Bidirectional payment method translator.
  static String translatePaymentMethod(String method, bool isTa) {
    if (method.trim().isEmpty) return isTa ? 'ரொக்கம்' : 'Cash';
    final lower = method.toLowerCase();
    if (isTa) {
      if (lower.contains('cash')) return 'ரொக்கம்';
      if (lower.contains('upi') || lower.contains('gpay') || lower.contains('phonepe') || lower.contains('paytm')) return 'யுபிஐ / ஜிபே';
      if (lower.contains('card') || lower.contains('credit') || lower.contains('debit')) return 'அட்டை (கார்டு)';
      if (lower.contains('net') || lower.contains('bank')) return 'வங்கி பரிமாற்றம்';
      return translateToTamil(method);
    } else {
      if (lower.contains('ரொக்கம்')) return 'Cash';
      if (lower.contains('யுபிஐ') || lower.contains('ஜிபே') || lower.contains('போன்பே')) return 'UPI';
      if (lower.contains('அட்டை') || lower.contains('கார்டு')) return 'Card';
      if (lower.contains('வங்கி')) return 'Bank Transfer';
      return translateToEnglish(method);
    }
  }

  /// Suggests a standardized English category name, matching icon, and color
  /// from any spoken Tamil, Thanglish, or English category input.
  static CategorySuggestion suggestCategory(String spokenCategory) {
    final lower = spokenCategory.toLowerCase().trim();

    // 1. Refreshments & Tea (Explicit priority for the user!)
    if (_matches(lower, [
      'தேநீர்', 'தேனீர்', 'டீ', 'காபி', 'காப்பி', 'சிற்றுண்டி', 'தின்பண்டம்',
      'புத்துணர்ச்சி', 'ரிப்ரெஷ்மென்ட்', 'சுவை', 'theeneer', 'theneer',
      'tea', 'coffee', 'snacks', 'refreshment'
    ])) {
      return CategorySuggestion(
        name: 'Tea & Refreshments',
        tamilName: 'தேநீர் & சிற்றுண்டி',
        icon: 'local_cafe',
        color: '#D97706', // Amber / Coffee
      );
    }

    // 2. Employee & Staff Tracking
    if (_matches(lower, [
      'பணியாளர்', 'சம்பளம்', 'ஊதியம்', 'கூலி', 'முன்பணம்', 'வேலை', 'வேலையாள்',
      'வேலையாட்கள்', 'படி', 'தினக்கூலி', 'ஓவர்டைம்', 'அட்வான்ஸ்', 'அலுவலகம்',
      'employee', 'staff', 'salary', 'wages', 'allowance', 'overtime',
      'attendance', 'bonus', 'advance', 'sambalam', 'paniyaalar', 'kooli'
    ])) {
      return CategorySuggestion(
        name: 'Employee & Salary',
        tamilName: 'பணியாளர் & சம்பளம்',
        icon: 'badge',
        color: '#6366F1', // Indigo
      );
    }

    // 3. Food & Dining
    if (_matches(lower, [
      'சாப்பாடு', 'உணவு', 'ஹோட்டல்', 'டிபன்', 'பிரியாணி', 'ரெஸ்டாரன்ட்', 'உணவகம்',
      'தோசை', 'இட்லி', 'food', 'lunch', 'dinner', 'breakfast', 'restaurant',
      'meal', 'cafe', 'saapadu', 'unavu'
    ])) {
      return CategorySuggestion(
        name: 'Food & Dining',
        tamilName: 'உணவு & உணவகம்',
        icon: 'restaurant',
        color: '#EF4444', // Red
      );
    }

    // 4. Transport & Travel
    if (_matches(lower, [
      'பெட்ரோல்', 'டீசல்', 'ஆட்டோ', 'பஸ்', 'ரயில்', 'வண்டி', 'டாக்ஸி', 'கேப்',
      'மெட்ரோ', 'டோல்', 'டிக்கெட்', 'வாகனம்', 'petrol', 'diesel', 'fuel',
      'auto', 'bus', 'train', 'flight', 'cab', 'bike', 'car', 'transport',
      'travel', 'vandi'
    ])) {
      return CategorySuggestion(
        name: 'Transport & Fuel',
        tamilName: 'போக்குவரத்து & எரிபொருள்',
        icon: 'directions_car',
        color: '#F97316', // Orange
      );
    }

    // 5. Groceries & Provisions
    if (_matches(lower, [
      'மளிகை', 'காய்கறி', 'பழங்கள்', 'பால்', 'சூப்பர்மார்க்கெட்', 'அரிசி',
      'மளிகைக்கடை', 'grocery', 'groceries', 'vegetable', 'vegetables', 'fruits',
      'milk', 'supermarket', 'mart', 'provisions', 'maligai', 'kaaikari'
    ])) {
      return CategorySuggestion(
        name: 'Groceries & Daily',
        tamilName: 'மளிகை & தேவைகள்',
        icon: 'shopping_cart',
        color: '#10B981', // Emerald Green
      );
    }

    // 6. Bills & Utilities
    if (_matches(lower, [
      'கரண்ட்', 'மின்சாரம்', 'ரீசார்ஜ்', 'வைபை', 'வைஃபை', 'கேஸ்', 'சிலிண்டர்',
      'தண்ணீர் பில்', 'பில்', 'bill', 'bills', 'electricity', 'current bill',
      'recharge', 'wifi', 'internet', 'gas', 'cylinder', 'water bill', 'minsaram'
    ])) {
      return CategorySuggestion(
        name: 'Bills & Utilities',
        tamilName: 'பில்கள் & மின்சாரம்',
        icon: 'receipt_long',
        color: '#3B82F6', // Blue
      );
    }

    // 7. Shopping & Clothes
    if (_matches(lower, [
      'துணி', 'ஆடை', 'டிரஸ்', 'சட்டை', 'பேண்ட்', 'புடவை', 'செருப்பு', 'ஷாப்பிங்',
      'நகை', 'தங்கம்', 'shopping', 'dress', 'clothes', 'shirt', 'pants',
      'shoes', 'footwear', 'saree', 'gold', 'jewelry', 'thuni'
    ])) {
      return CategorySuggestion(
        name: 'Shopping & Clothes',
        tamilName: 'ஷாப்பிங் & உடைகள்',
        icon: 'shopping_bag',
        color: '#EC4899', // Pink
      );
    }

    // 8. Health & Medical
    if (_matches(lower, [
      'மருந்து', 'மாத்திரை', 'டாக்டர்', 'ஆஸ்பத்திரி', 'மருத்துவமனை', 'கிளினிக்',
      'மெடிக்கல்', 'பரிசோதனை', 'medicine', 'doctor', 'hospital', 'medical',
      'clinic', 'tablet', 'health', 'pharmacy', 'marunthu'
    ])) {
      return CategorySuggestion(
        name: 'Health & Medical',
        tamilName: 'மருத்துவம் & சுகாதாரம்',
        icon: 'medical_services',
        color: '#EF4444', // Red
      );
    }

    // 9. Entertainment & Leisure
    if (_matches(lower, [
      'சினிமா', 'படம்', 'தியேட்டர்', 'விளையாட்டு', 'சுற்றுலா', 'டூர்', 'movie',
      'cinema', 'theatre', 'games', 'entertainment', 'netflix', 'ott', 'tour'
    ])) {
      return CategorySuggestion(
        name: 'Entertainment',
        tamilName: 'பொழுதுபோக்கு & சினிமா',
        icon: 'movie',
        color: '#8B5CF6', // Purple
      );
    }

    // 10. Education & Books
    if (_matches(lower, [
      'படிப்பு', 'கல்வி', 'புத்தகம்', 'புக்ஸ்', 'நோட்டு', 'பள்ளி', 'கல்லூரி',
      'பீஸ்', 'டியூஷன்', 'education', 'school', 'college', 'books', 'fees',
      'tuition', 'study'
    ])) {
      return CategorySuggestion(
        name: 'Education & Study',
        tamilName: 'கல்வி & படிப்பு',
        icon: 'school',
        color: '#6366F1', // Indigo
      );
    }

    // 11. Gym & Fitness
    if (_matches(lower, [
      'ஜிம்', 'உடற்பயிற்சி', 'யோகா', 'பேட்மிண்டன்', 'gym', 'fitness', 'workout',
      'yoga', 'exercise'
    ])) {
      return CategorySuggestion(
        name: 'Gym & Fitness',
        tamilName: 'ஜிம் & உடற்பயிற்சி',
        icon: 'fitness_center',
        color: '#EC4899', // Pink
      );
    }

    // 12. Rent & Housing
    if (_matches(lower, [
      'வாடகை', 'வீட்டு வாடகை', 'ரூம் வாடகை', 'அட்வான்ஸ்', 'மெயின்டெனன்ஸ்',
      'rent', 'housing', 'house rent', 'flat rent', 'room rent', 'maintenance',
      'vaadagai'
    ])) {
      return CategorySuggestion(
        name: 'Rent & Housing',
        tamilName: 'வீட்டு வாடகை',
        icon: 'home',
        color: '#10B981', // Emerald
      );
    }

    // 13. Temple & Donation
    if (_matches(lower, [
      'கோவில்', 'கோயில்', 'காணிக்கை', 'தானம்', 'தர்மம்', 'பூஜை', 'சர்ச்',
      'மசூதி', 'temple', 'donation', 'charity', 'church', 'mosque', 'pooja',
      'offering'
    ])) {
      return CategorySuggestion(
        name: 'Temple & Donation',
        tamilName: 'கோவில் & காணிக்கை',
        icon: 'volunteer_activism',
        color: '#F59E0B', // Amber
      );
    }

    // 14. Personal Care & Salon
    if (_matches(lower, [
      'சலூன்', 'முடி வெட்டு', 'பார்லர்', 'பியூட்டி', 'ஸ்பா', 'salon', 'haircut',
      'parlour', 'beauty', 'spa', 'grooming'
    ])) {
      return CategorySuggestion(
        name: 'Personal Care & Salon',
        tamilName: 'சுய பராமரிப்பு',
        icon: 'face',
        color: '#8B5CF6', // Purple
      );
    }

    // 15. Vehicle Service & Maintenance
    if (_matches(lower, [
      'சர்வீஸ்', 'ரிப்பேர்', 'பஞ்சர்', 'மெக்கானிக்', 'வாட்டர்வாஷ்', 'service',
      'repair', 'mechanic', 'puncture', 'wash'
    ])) {
      return CategorySuggestion(
        name: 'Vehicle Service & Care',
        tamilName: 'வாகன சர்வீஸ் & பராமரிப்பு',
        icon: 'build',
        color: '#64748B', // Slate
      );
    }

    // 16. Pet Care
    if (_matches(lower, ['செல்லப்பிராணி', 'நாய்', 'பூனை', 'pet', 'dog', 'cat', 'vet'])) {
      return CategorySuggestion(
        name: 'Pet Care',
        tamilName: 'செல்லப்பிராணி',
        icon: 'pets',
        color: '#06B6D4', // Cyan
      );
    }

    // Fallback: translate the candidate text to clean English
    final cleanEnglish = translateToEnglish(spokenCategory);
    final cleanTamil = hasTamil(spokenCategory)
        ? spokenCategory.trim()
        : translateToTamil(spokenCategory);

    return CategorySuggestion(
      name: cleanEnglish.isNotEmpty ? cleanEnglish : 'General Expense',
      tamilName: cleanTamil.isNotEmpty ? cleanTamil : 'பொதுவானது',
      icon: 'category',
      color: '#8B5CF6',
    );
  }

  static bool _matches(String text, List<String> keywords) {
    for (final kw in keywords) {
      if (text.contains(kw)) return true;
    }
    return false;
  }
}

class CategorySuggestion {
  final String name;
  final String tamilName;
  final String icon;
  final String color;

  CategorySuggestion({
    required this.name,
    String? tamilName,
    required this.icon,
    required this.color,
  }) : tamilName = tamilName ?? name;

  String localizedName(String lang) => lang == 'ta' ? tamilName : name;
}
