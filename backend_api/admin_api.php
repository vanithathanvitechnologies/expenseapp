<?php
require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$input = getJsonInput();

// Auto-sync expired subscriptions in DB
$pdo->exec("UPDATE users SET is_active = 0 WHERE subscription_end IS NOT NULL AND subscription_end < CURDATE() AND is_active = 1");

if ($method === 'GET' && ($action === 'users' || $action === '')) {
    $sql = "SELECT 
                u.id, u.name, u.email, u.phone, u.biometric_enabled,
                u.plan_name, u.plan_amount, u.plan_months,
                u.subscription_start, u.subscription_end, u.is_active, u.created_at,
                DATEDIFF(u.subscription_end, CURDATE()) AS days_remaining,
                (SELECT COUNT(*) FROM expenses e WHERE e.user_id = u.id) AS expense_count,
                (SELECT COALESCE(SUM(e.amount), 0) FROM expenses e WHERE e.user_id = u.id) AS total_spent
            FROM users u
            ORDER BY u.id DESC";
    $stmt = $pdo->query($sql);
    $users = $stmt->fetchAll();

    $totalUsers = count($users);
    $activeUsers = 0;
    $expiredUsers = 0;
    $totalRevenue = 0;

    foreach ($users as &$u) {
        $days = $u['days_remaining'] !== null ? (int)$u['days_remaining'] : 30;
        $isExpired = ((int)$u['is_active'] === 0) || ($u['subscription_end'] !== null && $days < 0);
        $u['is_expired'] = $isExpired;
        $u['days_remaining'] = $days;
        $u['plan_amount'] = (float)($u['plan_amount'] ?? 100.00);
        $u['plan_months'] = (int)($u['plan_months'] ?? 1);
        $totalRevenue += $u['plan_amount'];

        if ($isExpired) {
            $expiredUsers++;
        } else {
            $activeUsers++;
        }
    }

    sendResponse(true, [
        'stats' => [
            'total_users' => $totalUsers,
            'active_users' => $activeUsers,
            'expired_users' => $expiredUsers,
            'total_revenue' => $totalRevenue,
            'plan_rate_per_month' => 100
        ],
        'users' => $users
    ], 'Users loaded successfully');
}

if ($method === 'POST') {
    // 1. Add User with ₹100/month Subscription Plan
    if ($action === 'add_user') {
        $name = trim($input['name'] ?? '');
        $email = trim($input['email'] ?? '');
        $phone = trim($input['phone'] ?? '');
        $password = trim($input['password'] ?? '');
        $months = max(1, (int)($input['plan_months'] ?? 1));
        $planAmount = $months * 100.00;
        $planName = $months === 1 ? 'Monthly Plan (₹100/mo)' : "{$months} Months Plan (₹{$planAmount})";

        $startDate = !empty($input['subscription_start']) ? $input['subscription_start'] : date('Y-m-d');
        $endDate = !empty($input['subscription_end'])
            ? $input['subscription_end']
            : date('Y-m-d', strtotime($startDate . " +{$months} months"));

        if (empty($name) || empty($email) || empty($password)) {
            sendResponse(false, [], 'Name, Email, and Password are required', 400);
        }

        $chk = $pdo->prepare("SELECT id FROM users WHERE email = ?");
        $chk->execute([$email]);
        if ($chk->fetch()) {
            sendResponse(false, [], 'A user with this email already exists', 409);
        }

        $hash = password_hash($password, PASSWORD_BCRYPT);
        $bioToken = 'bio_' . bin2hex(random_bytes(12));

        $stmt = $pdo->prepare("INSERT INTO users 
            (name, email, phone, password_hash, biometric_token, biometric_enabled, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active) 
            VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?, 1)");
        $stmt->execute([$name, $email, $phone, $hash, $bioToken, $planName, $planAmount, $months, $startDate, $endDate]);

        $newId = $pdo->lastInsertId();
        $stmt = $pdo->prepare("SELECT id, name, email, phone, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active FROM users WHERE id = ?");
        $stmt->execute([$newId]);

        sendResponse(true, $stmt->fetch(), "User created with ₹{$planAmount} ({$months} Month) subscription plan");
    }

    // 2. Reactivate / Renew User Subscription Plan (₹100/month)
    if ($action === 'reactivate') {
        $userId = (int)($input['user_id'] ?? 0);
        $months = max(1, (int)($input['plan_months'] ?? 1));
        $planAmount = $months * 100.00;
        $planName = $months === 1 ? 'Monthly Plan (₹100/mo)' : "{$months} Months Plan (₹{$planAmount})";

        if ($userId <= 0) {
            sendResponse(false, [], 'Valid user_id is required', 400);
        }

        $stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
        $stmt->execute([$userId]);
        $user = $stmt->fetch();
        if (!$user) {
            sendResponse(false, [], 'User not found', 404);
        }

        $today = date('Y-m-d');
        $currentEnd = $user['subscription_end'] ?? $today;

        // If already active and not expired, extend from current end date; if expired, start fresh from today
        if ((int)$user['is_active'] === 1 && $currentEnd >= $today) {
            $startDate = $user['subscription_start'] ?? $today;
            $endDate = date('Y-m-d', strtotime($currentEnd . " +{$months} months"));
        } else {
            $startDate = $today;
            $endDate = date('Y-m-d', strtotime($today . " +{$months} months"));
        }

        $upd = $pdo->prepare("UPDATE users SET 
            plan_name = ?, plan_amount = ?, plan_months = ?,
            subscription_start = ?, subscription_end = ?, is_active = 1
            WHERE id = ?");
        $upd->execute([$planName, $planAmount, $months, $startDate, $endDate, $userId]);

        $stmt = $pdo->prepare("SELECT id, name, email, phone, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active FROM users WHERE id = ?");
        $stmt->execute([$userId]);

        sendResponse(true, $stmt->fetch(), "User subscription reactivated for {$months} month(s) (₹{$planAmount}) until {$endDate}");
    }

    // 3. Expire / Deactivate User Plan (Block Login)
    if ($action === 'expire_now') {
        $userId = (int)($input['user_id'] ?? 0);
        if ($userId <= 0) {
            sendResponse(false, [], 'Valid user_id is required', 400);
        }

        $yesterday = date('Y-m-d', strtotime('-1 day'));
        $upd = $pdo->prepare("UPDATE users SET subscription_end = ?, is_active = 0 WHERE id = ?");
        $upd->execute([$yesterday, $userId]);

        sendResponse(true, ['user_id' => $userId, 'subscription_end' => $yesterday, 'is_active' => 0], 'User plan marked as expired. Login is now blocked until Admin reactivates.');
    }

    // 4. Update User Details & Custom Plan Dates
    if ($action === 'update_user') {
        $userId = (int)($input['user_id'] ?? 0);
        $name = trim($input['name'] ?? '');
        $email = trim($input['email'] ?? '');
        $phone = trim($input['phone'] ?? '');
        $password = trim($input['password'] ?? '');
        $subStart = $input['subscription_start'] ?? date('Y-m-d');
        $subEnd = $input['subscription_end'] ?? date('Y-m-d', strtotime('+1 month'));
        $isActive = isset($input['is_active']) ? (int)$input['is_active'] : 1;

        if ($userId <= 0 || empty($name) || empty($email)) {
            sendResponse(false, [], 'User ID, Name, and Email are required', 400);
        }

        if (!empty($password)) {
            $hash = password_hash($password, PASSWORD_BCRYPT);
            $upd = $pdo->prepare("UPDATE users SET name = ?, email = ?, phone = ?, password_hash = ?, subscription_start = ?, subscription_end = ?, is_active = ? WHERE id = ?");
            $upd->execute([$name, $email, $phone, $hash, $subStart, $subEnd, $isActive, $userId]);
        } else {
            $upd = $pdo->prepare("UPDATE users SET name = ?, email = ?, phone = ?, subscription_start = ?, subscription_end = ?, is_active = ? WHERE id = ?");
            $upd->execute([$name, $email, $phone, $subStart, $subEnd, $isActive, $userId]);
        }

        sendResponse(true, [], 'User updated successfully');
    }

    // 5. Delete User
    if ($action === 'delete_user') {
        $userId = (int)($input['user_id'] ?? 0);
        if ($userId <= 0) {
            sendResponse(false, [], 'Valid user_id is required', 400);
        }

        $del = $pdo->prepare("DELETE FROM users WHERE id = ?");
        $del->execute([$userId]);
        sendResponse(true, ['user_id' => $userId], 'User deleted successfully');
    }
}

sendResponse(false, [], 'Invalid admin API action', 400);
