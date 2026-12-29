<?php
// ============================================================
// Database Connection Configuration (MySQL PDO)
// ============================================================
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$db_host = 'localhost';
$db_name = 'expense_tracker';
$db_user = 'root';
$db_pass = '';

try {
    $pdo = new PDO("mysql:host={$db_host};dbname={$db_name};charset=utf8mb4", $db_user, $db_pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
    ensureSubscriptionSchema($pdo);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Database connection failed: ' . $e->getMessage()
    ]);
    exit();
}

function ensureSubscriptionSchema(PDO $pdo) {
    try {
        $cols = $pdo->query("SHOW COLUMNS FROM `users` LIKE 'subscription_end'")->fetchAll();
        if (empty($cols)) {
            $pdo->exec("ALTER TABLE `users`
                ADD COLUMN `plan_name` VARCHAR(50) DEFAULT '1 Month Plan (₹200/mo)',
                ADD COLUMN `plan_amount` DECIMAL(10, 2) DEFAULT 200.00,
                ADD COLUMN `plan_months` INT DEFAULT 1,
                ADD COLUMN `subscription_start` DATE NULL,
                ADD COLUMN `subscription_end` DATE NULL,
                ADD COLUMN `is_active` TINYINT(1) DEFAULT 1");
            $pdo->exec("UPDATE `users` SET
                `subscription_start` = CURDATE(),
                `subscription_end` = DATE_ADD(CURDATE(), INTERVAL 1 MONTH),
                `plan_amount` = 200.00,
                `plan_months` = 1,
                `is_active` = 1
                WHERE `subscription_end` IS NULL");
        }
    } catch (Exception $e) {
        // Ignore if table not created yet or permission restricted
    }
}

function sendResponse($status, $data = [], $message = '', $code = 200) {
    http_response_code($code);
    echo json_encode([
        'status' => $status ? 'success' : 'error',
        'message' => $message,
        'data' => $data
    ]);
    exit();
}

function getJsonInput() {
    return json_decode(file_get_contents('php://input'), true) ?? [];
}
