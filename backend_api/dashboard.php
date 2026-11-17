<?php
require_once 'db.php';

$userId = intval($_GET['user_id'] ?? 1);

// 1. Today's Expense
$stmt = $pdo->prepare("SELECT COALESCE(SUM(amount), 0) as total, COUNT(id) as count FROM expenses WHERE user_id = ? AND expense_date = CURDATE()");
$stmt->execute([$userId]);
$today = $stmt->fetch();

// 2. This Week's Expense (Monday to Sunday)
$stmt = $pdo->prepare("SELECT COALESCE(SUM(amount), 0) as total, COUNT(id) as count FROM expenses WHERE user_id = ? AND YEARWEEK(expense_date, 1) = YEARWEEK(CURDATE(), 1)");
$stmt->execute([$userId]);
$week = $stmt->fetch();

// 3. This Month's Expense
$stmt = $pdo->prepare("SELECT COALESCE(SUM(amount), 0) as total, COUNT(id) as count FROM expenses WHERE user_id = ? AND MONTH(expense_date) = MONTH(CURDATE()) AND YEAR(expense_date) = YEAR(CURDATE())");
$stmt->execute([$userId]);
$month = $stmt->fetch();

// 4. Category-wise Breakdown (This month)
$stmt = $pdo->prepare("SELECT c.id, c.name, c.icon, c.color, COALESCE(SUM(e.amount), 0) as total, COUNT(e.id) as count
    FROM expenses e
    JOIN categories c ON e.category_id = c.id
    WHERE e.user_id = ? AND MONTH(e.expense_date) = MONTH(CURDATE()) AND YEAR(e.expense_date) = YEAR(CURDATE())
    GROUP BY c.id, c.name, c.icon, c.color
    ORDER BY total DESC");
$stmt->execute([$userId]);
$categoryWise = $stmt->fetchAll();

// 5. Recent 5 Transactions
$stmt = $pdo->prepare("SELECT e.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
    FROM expenses e
    JOIN categories c ON e.category_id = c.id
    WHERE e.user_id = ?
    ORDER BY e.expense_date DESC, e.id DESC
    LIMIT 5");
$stmt->execute([$userId]);
$recent = $stmt->fetchAll();

sendResponse(true, [
    'today_expense' => floatval($today['total']),
    'today_count' => intval($today['count']),
    'weekly_expense' => floatval($week['total']),
    'weekly_count' => intval($week['count']),
    'monthly_expense' => floatval($month['total']),
    'monthly_count' => intval($month['count']),
    'category_wise' => $categoryWise,
    'recent_expenses' => $recent
], 'Dashboard summary retrieved');
