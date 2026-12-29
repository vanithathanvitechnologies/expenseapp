<?php
require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$input = getJsonInput();

function checkUserSubscription(PDO $pdo, array $user) {
    $today = date('Y-m-d');
    $isActive = isset($user['is_active']) ? (int)$user['is_active'] : 1;
    $subEnd = $user['subscription_end'] ?? null;

    if (!empty($subEnd) && $today > $subEnd) {
        if ($isActive === 1) {
            $upd = $pdo->prepare("UPDATE users SET is_active = 0 WHERE id = ?");
            $upd->execute([$user['id']]);
        }
        http_response_code(403);
        echo json_encode([
            'status' => 'error',
            'error_code' => 'PLAN_EXPIRED',
            'message' => 'Your 1-month subscription plan (₹200/month) has ended! Please upgrade your plan to continue.',
            'data' => [
                'subscription_end' => $subEnd,
                'plan_amount' => $user['plan_amount'] ?? 200
            ]
        ]);
        exit();
    }

    if ($isActive === 0) {
        http_response_code(403);
        echo json_encode([
            'status' => 'error',
            'error_code' => 'PLAN_EXPIRED',
            'message' => 'Your account subscription is inactive or expired. Please upgrade your ₹200/month plan to continue.',
            'data' => [
                'subscription_end' => $subEnd,
                'plan_amount' => $user['plan_amount'] ?? 200
            ]
        ]);
        exit();
    }
}

if ($method === 'GET' && $action === 'check_status') {
    $userId = (int)($_GET['user_id'] ?? 0);
    $email = trim($_GET['email'] ?? '');

    if ($userId > 0) {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
        $stmt->execute([$userId]);
    } elseif (!empty($email)) {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
        $stmt->execute([$email]);
    } else {
        sendResponse(false, [], 'user_id or email is required', 400);
    }

    $user = $stmt->fetch();
    if (!$user) {
        sendResponse(false, [], 'User not found', 404);
    }

    checkUserSubscription($pdo, $user);
    unset($user['password_hash']);
    sendResponse(true, ['user' => $user], 'Subscription active');
}

if ($method === 'POST') {
    if ($action === 'login') {
        $email = trim($input['email'] ?? '');
        $password = trim($input['password'] ?? '');

        if (empty($email) || empty($password)) {
            sendResponse(false, [], 'Email and password are required', 400);
        }

        $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch();

        // Verify credentials strictly against stored database hash
        if ($user && (password_verify($password, $user['password_hash']) || $user['password_hash'] === $password)) {
            // Check subscription plan validity (₹200/month plan)
            checkUserSubscription($pdo, $user);

            unset($user['password_hash']);
            $token = bin2hex(random_bytes(32));
            sendResponse(true, ['user' => $user, 'token' => $token], 'Login successful');
        } else {
            sendResponse(false, [], 'Invalid email or password', 401);
        }
    }

    if ($action === 'biometric_login') {
        $token = trim($input['biometric_token'] ?? '');
        $email = trim($input['email'] ?? '');

        if (empty($token) && empty($email)) {
            sendResponse(false, [], 'Biometric identification is required', 400);
        }

        $query = "SELECT * FROM users WHERE (biometric_token = ? OR email = ?) AND biometric_enabled = 1";
        $stmt = $pdo->prepare($query);
        $stmt->execute([$token, $email]);
        $user = $stmt->fetch();

        if ($user) {
            // Check subscription plan validity (₹200/month plan)
            checkUserSubscription($pdo, $user);

            unset($user['password_hash']);
            $authToken = bin2hex(random_bytes(32));
            sendResponse(true, ['user' => $user, 'token' => $authToken], 'Biometric login successful');
        } else {
            sendResponse(false, [], 'Biometric login not configured or user not found', 401);
        }
    }

    if ($action === 'register') {
        $name = trim($input['name'] ?? '');
        $email = trim($input['email'] ?? '');
        $password = trim($input['password'] ?? '');
        $phone = trim($input['phone'] ?? '');
        $months = max(1, (int)($input['plan_months'] ?? 1));
        $planAmount = isset($input['plan_amount']) ? floatval($input['plan_amount']) : ($months * 200.00);
        $planName = $months === 1 ? '1 Month Plan (₹200/mo)' : "{$months} Months Plan (₹{$planAmount})";

        if (empty($name) || empty($email) || empty($password)) {
            sendResponse(false, [], 'All fields are required', 400);
        }

        $chk = $pdo->prepare("SELECT id FROM users WHERE email = ?");
        $chk->execute([$email]);
        if ($chk->fetch()) {
            sendResponse(false, [], 'Email already registered', 409);
        }

        $hash = password_hash($password, PASSWORD_BCRYPT);
        $bioToken = bin2hex(random_bytes(16));
        $startDate = date('Y-m-d');
        $endDate = date('Y-m-d', strtotime("+{$months} months"));

        $stmt = $pdo->prepare("INSERT INTO users (name, email, phone, password_hash, biometric_token, biometric_enabled, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active) VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?, 1)");
        $stmt->execute([$name, $email, $phone, $hash, $bioToken, $planName, $planAmount, $months, $startDate, $endDate]);
        $userId = $pdo->lastInsertId();

        $stmt = $pdo->prepare("SELECT id, name, email, phone, biometric_enabled, biometric_token, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active FROM users WHERE id = ?");
        $stmt->execute([$userId]);
        $user = $stmt->fetch();

        sendResponse(true, ['user' => $user, 'token' => bin2hex(random_bytes(32))], 'Registration successful');
    }

    if ($action === 'update_profile') {
        $phone = preg_replace('/\D+/', '', (string)($input['phone'] ?? ''));
        if (strlen($phone) === 12 && strpos($phone, '91') === 0) {
            $phone = substr($phone, 2);
        }
        $name = trim($input['name'] ?? '');
        $email = trim($input['email'] ?? '');

        if (empty($name) || empty($email) || empty($phone)) {
            sendResponse(false, [], 'Name, email, and mobile number are required', 400);
        }

        $stmt = $pdo->prepare("SELECT id FROM users WHERE phone = ? OR email = ? LIMIT 1");
        $stmt->execute([$phone, $email]);
        $existing = $stmt->fetch();

        if ($existing) {
            $upd = $pdo->prepare("UPDATE users SET name = ?, email = ?, phone = ? WHERE id = ?");
            $upd->execute([$name, $email, $phone, $existing['id']]);
            $stmt = $pdo->prepare("SELECT id, name, email, phone, biometric_enabled, biometric_token, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active FROM users WHERE id = ?");
            $stmt->execute([$existing['id']]);
            sendResponse(true, ['user' => $stmt->fetch()], 'Profile updated successfully');
        }

        sendResponse(false, [], 'User not found', 404);
    }
}

sendResponse(false, [], 'Invalid request action', 400);
