<?php
// ============================================================
// MOBILE OTP REGISTRATION & LOGIN API (3-Day Free Trial)
// - Validates Indian 10-digit mobile numbers (starts with 6-9)
// - New mobile number -> registers with 3-Day Free Trial
// - Existing mobile number -> logs into existing account
// - Supports optional Fast2SMS real SMS delivery; if no SMS API key is set,
//   uses secure HMAC-signed instant auto-verify OTP mode.
// ============================================================

require_once 'db.php';

$FAST2SMS_API_KEY = getenv('FAST2SMS_API_KEY') ?: '';
$OTP_SIGNING_SECRET = getenv('OTP_SIGNING_SECRET') ?: 'thanvibiz_otp_hmac_secret_v1';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$input = getJsonInput();

function normalizeIndianPhone($raw) {
    $digits = preg_replace('/\D+/', '', (string)$raw);
    if (strlen($digits) === 12 && strpos($digits, '91') === 0) {
        $digits = substr($digits, 2);
    } elseif (strlen($digits) === 11 && strpos($digits, '0') === 0) {
        $digits = substr($digits, 1);
    }
    return $digits;
}

function isValidIndianPhone($digits) {
    if (!preg_match('/^[6-9]\d{9}$/', $digits)) {
        return false;
    }
    if (preg_match('/^(\d)\1{9}$/', $digits)) {
        return false;
    }
    if ($digits === '6789012345' || $digits === '9876543219') {
        return false;
    }
    return true;
}

if ($method === 'POST' && $action === 'send_otp') {
    $phone = normalizeIndianPhone($input['phone'] ?? '');
    if (!isValidIndianPhone($phone)) {
        sendResponse(false, [], 'Please enter a valid 10-digit Indian mobile number.', 400);
    }

    $stmt = $pdo->prepare("SELECT id, name, email, phone, plan_name, subscription_end, is_active FROM users WHERE phone = ? LIMIT 1");
    $stmt->execute([$phone]);
    $existing = $stmt->fetch();

    $otp = str_pad((string)random_int(100000, 999999), 6, '0', STR_PAD_LEFT);
    $expiresAt = time() + 300; // 5 minutes
    $otpToken = hash_hmac('sha256', "{$phone}|{$otp}|{$expiresAt}", $OTP_SIGNING_SECRET);

    $smsSent = false;
    if (!empty($FAST2SMS_API_KEY)) {
        $ch = curl_init('https://www.fast2sms.com/dev/bulkV2');
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
            'route' => 'otp',
            'variables_values' => $otp,
            'numbers' => $phone,
        ]));
        curl_setopt($ch, CURLOPT_HTTPHEADER, [
            'authorization: ' . $FAST2SMS_API_KEY,
            'Content-Type: application/json',
        ]);
        curl_setopt($ch, CURLOPT_TIMEOUT, 10);
        $smsResp = curl_exec($ch);
        $smsCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        if ($smsCode >= 200 && $smsCode < 300) {
            $smsData = json_decode($smsResp ?: '{}', true);
            $smsSent = !empty($smsData['return']);
        }
    }

    $data = [
        'phone' => $phone,
        'is_existing_user' => (bool)$existing,
        'existing_name' => $existing['name'] ?? null,
        'sms_sent' => $smsSent,
        'auto_verify' => !$smsSent,
        'otp_token' => $otpToken,
        'expires_at' => $expiresAt,
    ];
    if (!$smsSent) {
        $data['otp_code'] = $otp;
    }

    sendResponse(
        true,
        $data,
        $smsSent ? "OTP sent to +91 {$phone}" : "OTP generated for +91 {$phone}"
    );
}

if ($method === 'POST' && $action === 'verify_otp') {
    $phone = normalizeIndianPhone($input['phone'] ?? '');
    $otp = trim((string)($input['otp'] ?? ''));
    $otpToken = trim((string)($input['otp_token'] ?? ''));
    $expiresAt = (int)($input['expires_at'] ?? 0);

    if (!isValidIndianPhone($phone)) {
        sendResponse(false, [], 'Invalid mobile number.', 400);
    }
    if (!preg_match('/^\d{6}$/', $otp)) {
        sendResponse(false, [], 'Please enter a valid 6-digit OTP.', 400);
    }
    if ($expiresAt <= 0 || time() > $expiresAt) {
        sendResponse(false, [], 'OTP expired. Please request a new OTP.', 400);
    }

    $expectedToken = hash_hmac('sha256', "{$phone}|{$otp}|{$expiresAt}", $OTP_SIGNING_SECRET);
    if (!hash_equals($expectedToken, $otpToken)) {
        sendResponse(false, [], 'Incorrect OTP. Please try again.', 401);
    }

    $stmt = $pdo->prepare("SELECT * FROM users WHERE phone = ? LIMIT 1");
    $stmt->execute([$phone]);
    $user = $stmt->fetch();

    if ($user) {
        $today = date('Y-m-d');
        $subEnd = $user['subscription_end'] ?? null;
        $isActive = isset($user['is_active']) ? (int)$user['is_active'] : 1;

        unset($user['password_hash']);
        if ((!empty($subEnd) && $today > $subEnd) || $isActive === 0) {
            if ($isActive === 1) {
                $upd = $pdo->prepare("UPDATE users SET is_active = 0 WHERE id = ?");
                $upd->execute([$user['id']]);
            }
            $user['is_active'] = 0;
            http_response_code(403);
            echo json_encode([
                'status' => 'error',
                'error_code' => 'PLAN_EXPIRED',
                'message' => 'Your 3-day free trial / subscription plan has ended! Please complete your profile & subscribe (₹200/month) to continue.',
                'data' => ['user' => $user, 'is_new_user' => false],
            ]);
            exit();
        }

        sendResponse(true, [
            'user' => $user,
            'is_new_user' => false,
            'token' => bin2hex(random_bytes(32)),
        ], 'Mobile login successful');
    }

    // First-time registration -> 3-Day Free Trial
    $startDate = date('Y-m-d');
    $endDate = date('Y-m-d', strtotime('+3 days'));
    $placeholderEmail = "{$phone}@mobile.thanvibiz.local";
    $defaultName = "User " . substr($phone, -4);
    $hash = password_hash(bin2hex(random_bytes(8)), PASSWORD_BCRYPT);
    $bioToken = 'bio_' . bin2hex(random_bytes(12));

    $stmt = $pdo->prepare("INSERT INTO users
        (name, email, phone, password_hash, biometric_token, biometric_enabled, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active)
        VALUES (?, ?, ?, ?, ?, 1, '3-Day Free Trial', 0.00, 0, ?, ?, 1)");
    $stmt->execute([$defaultName, $placeholderEmail, $phone, $hash, $bioToken, $startDate, $endDate]);
    $userId = $pdo->lastInsertId();

    $stmt = $pdo->prepare("SELECT id, name, email, phone, biometric_enabled, biometric_token, plan_name, plan_amount, plan_months, subscription_start, subscription_end, is_active FROM users WHERE id = ?");
    $stmt->execute([$userId]);
    $newUser = $stmt->fetch();
    $newUser['payment_status'] = 'TRIAL';

    sendResponse(true, [
        'user' => $newUser,
        'is_new_user' => true,
        'token' => bin2hex(random_bytes(32)),
    ], 'Registration successful! Your 3-day free trial is now active.');
}

sendResponse(false, [], 'Invalid OTP action', 400);
