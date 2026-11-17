<?php
require_once 'db.php';

$pdo->exec("CREATE TABLE IF NOT EXISTS `incomes` (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");

$method = $_SERVER['REQUEST_METHOD'];
$userId = intval($_GET['user_id'] ?? 1);

if ($method === 'GET') {
    $startDate = trim($_GET['start_date'] ?? '');
    $endDate = trim($_GET['end_date'] ?? '');
    $sql = "SELECT * FROM incomes WHERE user_id = ?";
    $params = [$userId];

    if ($startDate !== '' && $endDate !== '') {
        $sql .= " AND income_date BETWEEN ? AND ?";
        $params[] = $startDate;
        $params[] = $endDate;
    }

    $sql .= " ORDER BY income_date DESC, id DESC";
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    sendResponse(true, $stmt->fetchAll(), 'Income records retrieved');
}

if ($method === 'POST') {
    $input = getJsonInput();
    $source = trim($input['source'] ?? '');
    $amount = floatval($input['amount'] ?? 0);
    $incomeDate = trim($input['income_date'] ?? date('Y-m-d'));
    $paymentMethod = trim($input['payment_method'] ?? 'Cash');
    $notes = trim($input['notes'] ?? '');

    if ($userId <= 0 || $source === '' || $amount <= 0) {
        sendResponse(false, [], 'Valid source and amount are required', 400);
    }

    $stmt = $pdo->prepare("INSERT INTO incomes
        (user_id, source, amount, income_date, payment_method, notes)
        VALUES (?, ?, ?, ?, ?, ?)");
    $stmt->execute([$userId, $source, $amount, $incomeDate, $paymentMethod, $notes]);
    $id = $pdo->lastInsertId();

    $stmt = $pdo->prepare("SELECT * FROM incomes WHERE id = ? AND user_id = ?");
    $stmt->execute([$id, $userId]);
    sendResponse(true, $stmt->fetch(), 'Income added successfully', 201);
}

if ($method === 'PUT') {
    $input = getJsonInput();
    $id = intval($input['id'] ?? 0);
    $source = trim($input['source'] ?? '');
    $amount = floatval($input['amount'] ?? 0);
    $incomeDate = trim($input['income_date'] ?? date('Y-m-d'));
    $paymentMethod = trim($input['payment_method'] ?? 'Cash');
    $notes = trim($input['notes'] ?? '');

    if ($id <= 0 || $userId <= 0 || $source === '' || $amount <= 0) {
        sendResponse(false, [], 'Valid id, source and amount are required', 400);
    }

    $stmt = $pdo->prepare("UPDATE incomes SET
        source = ?, amount = ?, income_date = ?, payment_method = ?, notes = ?
        WHERE id = ? AND user_id = ?");
    $stmt->execute([$source, $amount, $incomeDate, $paymentMethod, $notes, $id, $userId]);

    $stmt = $pdo->prepare("SELECT * FROM incomes WHERE id = ? AND user_id = ?");
    $stmt->execute([$id, $userId]);
    $item = $stmt->fetch();
    if (!$item) {
        sendResponse(false, [], 'Income record not found', 404);
    }
    sendResponse(true, $item, 'Income updated successfully');
}

if ($method === 'DELETE') {
    $id = intval($_GET['id'] ?? 0);
    if ($id <= 0 || $userId <= 0) {
        sendResponse(false, [], 'Valid income ID is required', 400);
    }

    $stmt = $pdo->prepare("DELETE FROM incomes WHERE id = ? AND user_id = ?");
    $stmt->execute([$id, $userId]);
    sendResponse(true, ['id' => $id], 'Income deleted successfully');
}

sendResponse(false, [], 'Method not allowed', 405);
