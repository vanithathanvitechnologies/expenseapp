<?php
require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$userId = intval($_GET['user_id'] ?? 1);

if ($method === 'GET') {
    $search = trim($_GET['search'] ?? '');
    $categoryId = intval($_GET['category_id'] ?? 0);
    $startDate = trim($_GET['start_date'] ?? '');
    $endDate = trim($_GET['end_date'] ?? '');

    $sql = "SELECT e.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
            FROM expenses e
            JOIN categories c ON e.category_id = c.id
            WHERE e.user_id = ?";
    $params = [$userId];

    if (!empty($search)) {
        $sql .= " AND (e.title LIKE ? OR e.notes LIKE ?)";
        $params[] = "%$search%";
        $params[] = "%$search%";
    }

    if ($categoryId > 0) {
        $sql .= " AND e.category_id = ?";
        $params[] = $categoryId;
    }

    if (!empty($startDate) && !empty($endDate)) {
        $sql .= " AND e.expense_date BETWEEN ? AND ?";
        $params[] = $startDate;
        $params[] = $endDate;
    }

    $sql .= " ORDER BY e.expense_date DESC, e.id DESC";

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $expenses = $stmt->fetchAll();

    sendResponse(true, $expenses, 'Expenses retrieved');
}

if ($method === 'POST') {
    $input = getJsonInput();
    $categoryId = intval($input['category_id'] ?? 0);
    $title = trim($input['title'] ?? '');
    $amount = floatval($input['amount'] ?? 0.00);
    $expenseDate = trim($input['expense_date'] ?? date('Y-m-d'));
    $expenseTime = trim($input['expense_time'] ?? date('H:i:s'));
    $paymentMethod = trim($input['payment_method'] ?? 'Cash');
    $notes = trim($input['notes'] ?? '');
    $isVoice = intval($input['is_voice_entry'] ?? 0);
    $voiceRaw = trim($input['voice_raw_text'] ?? '');

    if ($categoryId <= 0 || empty($title) || $amount <= 0) {
        sendResponse(false, [], 'Valid title, amount and category are required', 400);
    }

    $stmt = $pdo->prepare("INSERT INTO expenses 
        (user_id, category_id, title, amount, expense_date, expense_time, payment_method, notes, is_voice_entry, voice_raw_text) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
    $stmt->execute([
        $userId, $categoryId, $title, $amount, $expenseDate, $expenseTime, $paymentMethod, $notes, $isVoice, $voiceRaw
    ]);
    $expenseId = $pdo->lastInsertId();

    // Fetch the inserted record with category info
    $stmt = $pdo->prepare("SELECT e.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
        FROM expenses e JOIN categories c ON e.category_id = c.id WHERE e.id = ?");
    $stmt->execute([$expenseId]);
    $item = $stmt->fetch();

    sendResponse(true, $item, 'Expense added successfully', 201);
}

if ($method === 'PUT') {
    $input = getJsonInput();
    $id = intval($input['id'] ?? 0);
    $categoryId = intval($input['category_id'] ?? 0);
    $title = trim($input['title'] ?? '');
    $amount = floatval($input['amount'] ?? 0.00);
    $expenseDate = trim($input['expense_date'] ?? date('Y-m-d'));
    $paymentMethod = trim($input['payment_method'] ?? 'Cash');
    $notes = trim($input['notes'] ?? '');

    if ($id <= 0 || $categoryId <= 0 || empty($title) || $amount <= 0) {
        sendResponse(false, [], 'Valid id, title, amount and category are required', 400);
    }

    $stmt = $pdo->prepare("UPDATE expenses SET 
        category_id = ?, title = ?, amount = ?, expense_date = ?, payment_method = ?, notes = ?
        WHERE id = ? AND user_id = ?");
    $stmt->execute([$categoryId, $title, $amount, $expenseDate, $paymentMethod, $notes, $id, $userId]);

    $stmt = $pdo->prepare("SELECT e.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
        FROM expenses e JOIN categories c ON e.category_id = c.id WHERE e.id = ?");
    $stmt->execute([$id]);
    sendResponse(true, $stmt->fetch(), 'Expense updated successfully');
}

if ($method === 'DELETE') {
    $id = intval($_GET['id'] ?? 0);
    if ($id <= 0) {
        sendResponse(false, [], 'Valid expense ID is required', 400);
    }

    $stmt = $pdo->prepare("DELETE FROM expenses WHERE id = ? AND user_id = ?");
    $stmt->execute([$id, $userId]);
    sendResponse(true, ['id' => $id], 'Expense deleted successfully');
}
