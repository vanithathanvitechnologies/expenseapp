-- ============================================================
-- EXPENSE TRACKER DATABASE SCHEMA (MySQL 5.7+ / 8.0+)
-- Complete schema with tables, foreign keys, views, & seed data
-- ============================================================

CREATE DATABASE IF NOT EXISTS `expense_tracker` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `expense_tracker`;

-- ------------------------------------------------------------
-- Table: users
-- Stores user accounts, credentials, and biometric auth flags
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(150) NOT NULL UNIQUE,
    `phone` VARCHAR(20) NULL,
    `password_hash` VARCHAR(255) NOT NULL,
    `biometric_token` VARCHAR(255) NULL,
    `biometric_enabled` TINYINT(1) DEFAULT 0,
    `currency_symbol` VARCHAR(10) DEFAULT '₹',
    `plan_name` VARCHAR(50) DEFAULT 'Monthly Plan',
    `plan_amount` DECIMAL(10, 2) DEFAULT 100.00,
    `plan_months` INT DEFAULT 1,
    `subscription_start` DATE NULL,
    `subscription_end` DATE NULL,
    `is_active` TINYINT(1) DEFAULT 1,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Table: categories
-- Category list with icons and colors (supports user-custom & defaults)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `categories` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT NULL, -- NULL means default system category available to all
    `name` VARCHAR(100) NOT NULL,
    `icon` VARCHAR(50) NOT NULL DEFAULT 'category',
    `color` VARCHAR(20) NOT NULL DEFAULT '#2196F3',
    `type` ENUM('expense', 'income') NOT NULL DEFAULT 'expense',
    `budget_limit` DECIMAL(12, 2) DEFAULT 0.00,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    INDEX `idx_categories_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Table: expenses
-- Complete expense transactions with voice-entry tracking
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `expenses` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT NOT NULL,
    `category_id` INT NOT NULL,
    `title` VARCHAR(200) NOT NULL,
    `amount` DECIMAL(12, 2) NOT NULL,
    `expense_date` DATE NOT NULL,
    `expense_time` TIME NULL,
    `payment_method` VARCHAR(50) DEFAULT 'Cash', -- 'Cash', 'GPay/UPI', 'Card', 'Net Banking'
    `notes` TEXT NULL,
    `is_voice_entry` TINYINT(1) DEFAULT 0,
    `voice_raw_text` TEXT NULL,
    `receipt_image_url` VARCHAR(255) NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE RESTRICT,
    INDEX `idx_expenses_user_date` (`user_id`, `expense_date`),
    INDEX `idx_expenses_category` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Table: incomes
-- Income sources and dated amounts
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `incomes` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT NOT NULL,
    `source` VARCHAR(150) NOT NULL,
    `amount` DECIMAL(12, 2) NOT NULL,
    `income_date` DATE NOT NULL,
    `payment_method` VARCHAR(50) NOT NULL DEFAULT 'Cash',
    `notes` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_incomes_user_date` (`user_id`, `income_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Table: voice_logs
-- Logs voice recordings, transcripts, and NLP parsing results
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `voice_logs` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT NOT NULL,
    `raw_text` TEXT NOT NULL,
    `parsed_amount` DECIMAL(12, 2) NULL,
    `parsed_category` VARCHAR(100) NULL,
    `parsed_title` VARCHAR(200) NULL,
    `status` ENUM('success', 'failed', 'edited') DEFAULT 'success',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Pre-populated Default Categories (Seed Data)
-- ------------------------------------------------------------
INSERT INTO `categories` (`id`, `user_id`, `name`, `icon`, `color`, `type`, `budget_limit`) VALUES
(1, NULL, 'Food & Dining', 'restaurant', '#FF5722', 'expense', 10000.00),
(2, NULL, 'Transport & Fuel', 'directions_car', '#2196F3', 'expense', 5000.00),
(3, NULL, 'Groceries & Mart', 'shopping_cart', '#4CAF50', 'expense', 8000.00),
(4, NULL, 'Bills & Utilities', 'receipt_long', '#9C27B0', 'expense', 4000.00),
(5, NULL, 'Shopping & Clothes', 'shopping_bag', '#E91E63', 'expense', 6000.00),
(6, NULL, 'Health & Medical', 'medical_services', '#F44336', 'expense', 3000.00),
(7, NULL, 'Entertainment & Movies', 'movie', '#FF9800', 'expense', 3000.00),
(8, NULL, 'Education & Courses', 'school', '#00BCD4', 'expense', 5000.00),
(9, NULL, 'Others', 'more_horiz', '#607D8B', 'expense', 2000.00),
(101, NULL, 'Monthly Salary', 'payments', '#16A34A', 'income', 50000.00),
(102, NULL, 'Business & Sales', 'storefront', '#6C5CE7', 'income', 30000.00),
(103, NULL, 'Freelance & Project', 'laptop_mac', '#0284C7', 'income', 20000.00),
(104, NULL, 'Investment & Interest', 'trending_up', '#D97706', 'income', 10000.00),
(105, NULL, 'Rental Income', 'home', '#9333EA', 'income', 15000.00),
(106, NULL, 'Bonus & Commission', 'card_giftcard', '#EC4899', 'income', 10000.00),
(107, NULL, 'Other Income', 'account_balance_wallet', '#0D9488', 'income', 5000.00)
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);

-- ------------------------------------------------------------
-- Sample Demo User (Password: password123, Plan: ₹100/month)
-- ------------------------------------------------------------
INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password_hash`, `biometric_token`, `biometric_enabled`, `currency_symbol`, `plan_name`, `plan_amount`, `plan_months`, `subscription_start`, `subscription_end`, `is_active`) VALUES
(1, 'Demo User', 'demo@expense.com', '9876543210', '$2y$10$abcdefghijklmnopqrstuvwxyz1234567890abcdefghijklm', 'biometric_token_user_1', 1, '₹', 'Monthly Plan', 100.00, 1, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 1 MONTH), 1)
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);

-- ------------------------------------------------------------
-- Sample Expenses (Realistic Data for Dashboard & Reports)
-- ------------------------------------------------------------
INSERT INTO `expenses` (`user_id`, `category_id`, `title`, `amount`, `expense_date`, `expense_time`, `payment_method`, `notes`, `is_voice_entry`, `voice_raw_text`) VALUES
(1, 1, 'Lunch with team', 350.00, CURDATE(), '13:15:00', 'GPay/UPI', 'Biryani lunch', 1, 'Lunch biryani 350 rupees GPay'),
(1, 2, 'Petrol bunk', 200.00, CURDATE(), '09:30:00', 'Cash', 'Bike fuel', 1, 'Petrol 200 rupees'),
(1, 3, 'Vegetables & Milk', 420.00, CURDATE() - INTERVAL 1 DAY, '18:45:00', 'GPay/UPI', 'Daily groceries', 0, NULL),
(1, 4, 'Mobile Recharge', 499.00, CURDATE() - INTERVAL 2 DAY, '11:00:00', 'GPay/UPI', 'Jio 84 days', 0, NULL),
(1, 1, 'Tea & Snacks', 65.00, CURDATE() - INTERVAL 3 DAY, '16:30:00', 'Cash', 'Evening tea', 1, 'Tea snacks 65 rupees'),
(1, 5, 'Cotton Shirt', 1299.00, CURDATE() - INTERVAL 4 DAY, '19:20:00', 'Card', 'Weekend shopping', 0, NULL),
(1, 6, 'Medical Pharmacy', 340.00, CURDATE() - INTERVAL 5 DAY, '20:10:00', 'Cash', 'Painkiller & vitamins', 0, NULL),
(1, 7, 'Cinema Tickets', 500.00, CURDATE() - INTERVAL 6 DAY, '18:00:00', 'GPay/UPI', 'Weekend show', 0, NULL),
(1, 2, 'Auto Fare', 150.00, CURDATE() - INTERVAL 7 DAY, '10:00:00', 'Cash', 'Station travel', 1, 'Auto 150 rupees cash'),
(1, 4, 'Electricity Bill', 1150.00, CURDATE() - INTERVAL 10 DAY, '14:00:00', 'Net Banking', 'TNEB bill', 0, NULL),
(1, 3, 'Supermarket Mart', 2450.00, CURDATE() - INTERVAL 14 DAY, '21:00:00', 'Card', 'Monthly groceries', 0, NULL);

-- ------------------------------------------------------------
-- Useful Stored Views for Dashboard & Reports
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW `view_today_expenses` AS
SELECT 
    e.user_id,
    COUNT(e.id) AS total_count,
    COALESCE(SUM(e.amount), 0.00) AS total_amount
FROM `expenses` e
WHERE e.expense_date = CURDATE()
GROUP BY e.user_id;

CREATE OR REPLACE VIEW `view_weekly_expenses` AS
SELECT 
    e.user_id,
    COUNT(e.id) AS total_count,
    COALESCE(SUM(e.amount), 0.00) AS total_amount
FROM `expenses` e
WHERE YEARWEEK(e.expense_date, 1) = YEARWEEK(CURDATE(), 1)
GROUP BY e.user_id;

CREATE OR REPLACE VIEW `view_monthly_expenses` AS
SELECT 
    e.user_id,
    COUNT(e.id) AS total_count,
    COALESCE(SUM(e.amount), 0.00) AS total_amount
FROM `expenses` e
WHERE MONTH(e.expense_date) = MONTH(CURDATE()) AND YEAR(e.expense_date) = YEAR(CURDATE())
GROUP BY e.user_id;

CREATE OR REPLACE VIEW `view_category_summary` AS
SELECT 
    e.user_id,
    c.id AS category_id,
    c.name AS category_name,
    c.icon AS category_icon,
    c.color AS category_color,
    COUNT(e.id) AS transaction_count,
    COALESCE(SUM(e.amount), 0.00) AS total_amount
FROM `expenses` e
JOIN `categories` c ON e.category_id = c.id
WHERE MONTH(e.expense_date) = MONTH(CURDATE()) AND YEAR(e.expense_date) = YEAR(CURDATE())
GROUP BY e.user_id, c.id, c.name, c.icon, c.color;
