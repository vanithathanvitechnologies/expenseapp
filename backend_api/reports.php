<?php
require_once 'db.php';

$userId = intval($_GET['user_id'] ?? 1);
$period = $_GET['period'] ?? 'monthly'; // 'weekly', 'monthly', 'yearly'
$startDate = $_GET['start_date'] ?? date('Y-m-01');
$endDate = $_GET['end_date'] ?? date('Y-m-d');

// 1. Total in Range
$stmt = $pdo->prepare("SELECT COALESCE(SUM(amount), 0) as total, COUNT(id) as count, AVG(amount) as average FROM expenses WHERE user_id = ? AND expense_date BETWEEN ? AND ?");
$stmt->execute([$userId, $startDate, $endDate]);
$summary = $stmt->fetch();

// 2. Daily/Monthly Trend Data for Chart
$trendStmt = $pdo->prepare("SELECT expense_date, SUM(amount) as daily_total, COUNT(id) as count 
    FROM expenses 
    WHERE user_id = ? AND expense_date BETWEEN ? AND ?
    GROUP BY expense_date 
    ORDER BY expense_date ASC");
$trendStmt->execute([$userId, $startDate, $endDate]);
$trends = $trendStmt->fetchAll();

// 3. Category Breakdown in Range
$catStmt = $pdo->prepare("SELECT c.id, c.name, c.icon, c.color, SUM(e.amount) as total, COUNT(e.id) as count
    FROM expenses e
    JOIN categories c ON e.category_id = c.id
    WHERE e.user_id = ? AND e.expense_date BETWEEN ? AND ?
    GROUP BY c.id, c.name, c.icon, c.color
    ORDER BY total DESC");
$catStmt->execute([$userId, $startDate, $endDate]);
$categoryBreakdown = $catStmt->fetchAll();

// 4. Payment Method Distribution
$payStmt = $pdo->prepare("SELECT payment_method, SUM(amount) as total, COUNT(id) as count 
    FROM expenses 
    WHERE user_id = ? AND expense_date BETWEEN ? AND ?
    GROUP BY payment_method");
$payStmt->execute([$userId, $startDate, $endDate]);
$paymentBreakdown = $payStmt->fetchAll();

sendResponse(true, [
    'summary' => [
        'total_amount' => floatval($summary['total']),
        'total_transactions' => intval($summary['count']),
        'average_expense' => round(floatval($summary['average']), 2),
        'start_date' => $startDate,
        'end_date' => $endDate
    ],
    'trends' => $trends,
    'categories' => $categoryBreakdown,
    'payment_methods' => $paymentBreakdown
], 'Reports data retrieved');
