# 💰 Smart Expense Tracker App (Flutter + MySQL + Voice AI + Biometrics)

A Flutter expense and income management application featuring **Thumbprint & Face ID Login**, **Real-time Voice-to-Expense input** (Tamil & English NLP), **Dashboard analytics**, **Category CRUD**, **Expense and income CRUD**, **Cash-flow reports**, and a **dedicated API folder** ready for live MySQL database connection.

---

## 📱 App Highlights & Implemented Features

1. **🔐 Biometric Authentication (Thumb & Face Login)**:
   - Built with `local_auth` supporting device fingerprint, thumb, and face biometrics.
   - Fallback password login and 1-tap demo instant login for fast testing.
   - User session persistence using `shared_preferences`.

2. **📊 Comprehensive Dashboard**:
   - **Today's Expense**: Live sum & transaction count.
   - **This Week's Expense**: Week-to-date total spending.
   - **This Month's Expense**: Wide hero card with monthly metrics.
   - **Category-wise Expense**: Interactive Donut/Pie Chart (`fl_chart`) and ranked spend progress indicators.
   - **Recent 5 Transactions**: Quick status with payment method and voice tags.

3. **🎙️ Voice Expense Input (Voice to Auto-Expense)**:
   - User speaks into the microphone (e.g., *"Petrol 200 rupees cash"*, *"Biryani lunch 350 gpay"*, or in Tamil *"சாப்பாடு 150 ரூபாய்"*).
   - Smart Natural Language Processor parses:
     - **Amount** (e.g., ₹200)
     - **Category** (Auto matches Transport, Food, Groceries, Bills, Shopping, etc.)
     - **Payment Method** (Auto detects Cash, UPI/GPay, Card)
     - **Clean Title** (Removes noise words and capitalizes)
   - Live preview card with **"Confirm & Save Expense"** button.
   - Quick one-tap sample phrases provided for instant testing on simulators or devices.

4. **✏️ Manual Expense Form**:
   - Add & Edit expense screen with Title, Amount (₹), Category dropdown with icons/colors, Date picker, Payment method chips, and Notes.

5. **📋 Expense List (Full CRUD & Filters)**:
   - Search bar (by title, notes).
   - Filter chips by category and date ranges.
   - Swipe/tap to Edit and Delete with confirmation modal.
   - `VOICE` badge highlighting entries added via speech.

6. **🏷️ Expense Category Management (CRUD)**:
   - List all categories with custom icon and color badge.
   - Add new category dialog with Icon Picker and Color Palette.
   - Edit category details and monthly budget limits.
   - Delete category with safety check against associated transactions.

7. **📈 Visual Reports & Analytics**:
   - Period selectors: *This Week*, *This Month*, *Last 30 Days*, *All Time*.
   - Expense, income, and signed net cash-flow totals for each selected period.
   - Largest expense category and highest income source, with an optional custom date range.
   - Stat cards: Total spending, Average per transaction, Transaction count, Voice input count.
   - Category distribution Pie Chart (`fl_chart`).
   - Payment method progress distribution (Cash vs UPI vs Cards).
8. **💵 Income Tracking**:
   - Record the income source, date, amount, payment method, and optional notes.
   - Review, edit, and delete income entries from the dashboard's Income section.
   - Income entries are loaded from and saved to the MySQL `incomes` table; income writes are not reported as successful when the server is unavailable.

8. **🌐 Separate API Architecture & Live Base URL Setting**:
   - Configurable in `lib/api/api_config.dart`.
   - **In-App Live URL Switcher**: You can change the live backend base URL anytime directly inside **Settings > Server Base URL** without recompiling!
   - **Smart Offline Fallback**: Keeps app 100% interactive and crash-free with local state even before your MySQL server is powered on.

---

## 🗄️ MySQL Database Setup (`database/schema.sql`)

A complete SQL dump is created at `database/schema.sql`.

### To Import to MySQL:
```bash
mysql -u root -p < database/schema.sql
```
Or import `database/schema.sql` via **phpMyAdmin** / **MySQL Workbench** / **cPanel**.

### Database Tables Created:
- `users`: User profile, credentials, and biometric token status.
- `categories`: System default categories + user custom categories (icons, hex colors, budgets).
- `expenses`: Complete expense records, payment modes, voice flag, raw audio transcript.
- `incomes`: Income source, amount, date, payment method, and optional notes.
- `voice_logs`: Logs voice submissions and NLP parsing confidence.
- `view_today_expenses`, `view_weekly_expenses`, `view_monthly_expenses`, `view_category_summary`: Pre-built analytical views for fast reporting.

---

## 🚀 Backend API (`backend_api/`)

The REST API scripts are located in `backend_api/`:
- `backend_api/db.php`: Database connection with CORS & JSON responses.
- `backend_api/auth.php`: Login, Register, Biometric auth.
- `backend_api/categories.php`: Category GET, POST, PUT, DELETE.
- `backend_api/expenses.php`: Expense GET, POST, PUT, DELETE.
- `backend_api/incomes.php`: Income GET, POST, PUT, DELETE.
- `backend_api/dashboard.php`: Computes today, week, month, category breakdown.
- `backend_api/reports.php`: Date-ranged analytics and payment breakdowns.

### To host locally via PHP:
```bash
cd backend_api
php -S 0.0.0.0:8000
```
Then inside the Flutter app Settings screen, enter:
- Android Emulator: `http://10.0.2.2:8000`
- Physical Device (on same Wi-Fi): `http://192.168.x.x:8000`
- Live Domain: `https://your-domain.com/backend_api`

---

## 📂 Project Structure

```
expenseapp/
├── database/
│   └── schema.sql                 # Complete MySQL Database Schema
├── backend_api/                   # REST API backend scripts
│   ├── db.php
│   ├── auth.php
│   ├── categories.php
│   ├── expenses.php
│   ├── dashboard.php
│   └── reports.php
└── lib/
    ├── api/                       # Dedicated API folder
    │   ├── api_config.dart        # Configurable Base URL & persistence
    │   ├── api_endpoints.dart     # URL routes
    │   └── api_service.dart       # HTTP client + Mock fallback
    ├── models/
    │   ├── user_model.dart
    │   ├── category_model.dart
    │   ├── expense_model.dart
    │   └── dashboard_summary.dart
    ├── providers/
    │   ├── auth_provider.dart
    │   ├── category_provider.dart
    │   └── expense_provider.dart
    ├── services/
    │   ├── biometric_service.dart # Thumb & Face ID auth
    │   ├── voice_service.dart     # Speech-to-text & Tamil/English NLP
    │   └── storage_service.dart   # SharedPreferences session
    ├── utils/
    │   ├── app_colors.dart
    │   ├── app_theme.dart
    │   └── icon_helper.dart
    ├── views/
    │   ├── auth/
    │   │   ├── login_screen.dart
    │   │   └── register_screen.dart
    │   ├── dashboard/
    │   │   └── dashboard_screen.dart
    │   ├── category/
    │   │   ├── category_list_screen.dart
    │   │   └── add_edit_category_sheet.dart
    │   ├── expense/
    │   │   ├── expense_list_screen.dart
    │   │   ├── add_edit_expense_screen.dart
    │   │   └── voice_expense_sheet.dart
    │   ├── reports/
    │   │   └── reports_screen.dart
    │   ├── settings/
    │   │   └── settings_screen.dart
    │   └── main_navigation_screen.dart
    └── main.dart
```
