<?php
// ============================================================
// RAZORPAY PAYMENT GATEWAY API (Single Plan: ₹200 / Month)
// Works WITHOUT GST under Razorpay Individual / Unregistered Business KYC.
//
// SETUP:
// 1. Create a Razorpay account at https://razorpay.com (select "Not Registered / Individual")
// 2. Dashboard -> Account & Settings -> API Keys -> Generate Key
// 3. Paste your Key ID and Key Secret below (or set RAZORPAY_KEY_ID / RAZORPAY_KEY_SECRET env vars)
// ============================================================

require_once 'db.php';

$RAZORPAY_KEY_ID = getenv('RAZORPAY_KEY_ID') ?: 'rzp_live_U7VsRk9E2mMGBh';
$RAZORPAY_KEY_SECRET = getenv('RAZORPAY_KEY_SECRET') ?: 'KL47L4Zaq84Ho1buTk5b1lIK';

// Single fixed monthly plan: ₹200 = 20000 paise (1 Month)
const PLAN_AMOUNT_INR = 200;
const PLAN_AMOUNT_PAISE = 20000;
const PLAN_MONTHS = 1;
const PLAN_NAME = 'Monthly Plan (₹200/mo)';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';
$input = getJsonInput();

function isRazorpayConfigured($keyId, $keySecret) {
    return !empty($keyId)
        && !empty($keySecret)
        && strpos($keyId, 'rzp_') === 0
        && strpos($keyId, 'REPLACE') === false
        && strpos($keySecret, 'REPLACE') === false;
}

// 1. GET ?action=config — Return public Razorpay Key ID & fixed ₹200 plan details
if ($method === 'GET' && $action === 'config') {
    $configured = isRazorpayConfigured($RAZORPAY_KEY_ID, $RAZORPAY_KEY_SECRET);
    sendResponse(true, [
        'configured' => $configured,
        'key_id' => $configured ? $RAZORPAY_KEY_ID : '',
        'amount' => PLAN_AMOUNT_INR,
        'amount_paise' => PLAN_AMOUNT_PAISE,
        'currency' => 'INR',
        'plan_months' => PLAN_MONTHS,
        'plan_name' => PLAN_NAME,
    ], $configured ? 'Razorpay configured' : 'Razorpay keys not configured yet');
}

// 2. POST ?action=create_order — Create a ₹200 Razorpay Order on server
if ($method === 'POST' && $action === 'create_order') {
    if (!isRazorpayConfigured($RAZORPAY_KEY_ID, $RAZORPAY_KEY_SECRET)) {
        sendResponse(false, ['configured' => false], 'Razorpay API keys are not configured on server yet.', 400);
    }

    $email = trim($input['email'] ?? '');
    $purpose = trim($input['purpose'] ?? 'monthly_plan'); // 'register' or 'upgrade'
    $receipt = 'tb_' . substr(md5($email . microtime(true)), 0, 12) . '_' . time();

    $orderPayload = json_encode([
        'amount' => PLAN_AMOUNT_PAISE,
        'currency' => 'INR',
        'receipt' => $receipt,
        'payment_capture' => 1,
        'notes' => [
            'email' => $email,
            'purpose' => $purpose,
            'plan' => PLAN_NAME,
        ],
    ]);

    $ch = curl_init('https://api.razorpay.com/v1/orders');
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, $orderPayload);
    curl_setopt($ch, CURLOPT_USERPWD, $RAZORPAY_KEY_ID . ':' . $RAZORPAY_KEY_SECRET);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
    curl_setopt($ch, CURLOPT_TIMEOUT, 15);

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlErr = curl_error($ch);
    curl_close($ch);

    if ($curlErr || $httpCode < 200 || $httpCode >= 300) {
        $errData = json_decode($response ?: '{}', true);
        $errMsg = $errData['error']['description'] ?? ($curlErr ?: 'Failed to create Razorpay order');
        sendResponse(false, [], $errMsg, 502);
    }

    $order = json_decode($response, true);
    if (empty($order['id'])) {
        sendResponse(false, [], 'Invalid Razorpay order response', 502);
    }

    sendResponse(true, [
        'order_id' => $order['id'],
        'amount' => PLAN_AMOUNT_INR,
        'amount_paise' => PLAN_AMOUNT_PAISE,
        'currency' => 'INR',
        'key_id' => $RAZORPAY_KEY_ID,
        'plan_months' => PLAN_MONTHS,
        'plan_name' => PLAN_NAME,
    ], 'Razorpay order created');
}

// 3. POST ?action=verify_payment — Cryptographically verify Razorpay payment signature
if ($method === 'POST' && $action === 'verify_payment') {
    if (!isRazorpayConfigured($RAZORPAY_KEY_ID, $RAZORPAY_KEY_SECRET)) {
        sendResponse(false, ['configured' => false], 'Razorpay API keys are not configured on server yet.', 400);
    }

    $orderId = trim($input['razorpay_order_id'] ?? '');
    $paymentId = trim($input['razorpay_payment_id'] ?? '');
    $signature = trim($input['razorpay_signature'] ?? '');
    $email = trim($input['email'] ?? '');

    if (empty($orderId) || empty($paymentId) || empty($signature)) {
        sendResponse(false, [], 'razorpay_order_id, razorpay_payment_id, and razorpay_signature are required', 400);
    }

    $expectedSignature = hash_hmac('sha256', $orderId . '|' . $paymentId, $RAZORPAY_KEY_SECRET);
    if (!hash_equals($expectedSignature, $signature)) {
        sendResponse(false, ['verified' => false], 'Payment signature verification failed', 400);
    }

    // Activate or extend existing MySQL user for 1 Month (₹200)
    $startDate = date('Y-m-d');
    $endDate = date('Y-m-d', strtotime('+1 month'));

    if (!empty($email)) {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch();
        if ($user) {
            $today = date('Y-m-d');
            $currentEnd = $user['subscription_end'] ?? $today;
            if ((int)$user['is_active'] === 1 && $currentEnd >= $today) {
                $startDate = $user['subscription_start'] ?? $today;
                $endDate = date('Y-m-d', strtotime($currentEnd . ' +1 month'));
            }
            $upd = $pdo->prepare("UPDATE users SET
                plan_name = ?, plan_amount = ?, plan_months = ?,
                subscription_start = ?, subscription_end = ?, is_active = 1
                WHERE id = ?");
            $upd->execute([PLAN_NAME, PLAN_AMOUNT_INR, PLAN_MONTHS, $startDate, $endDate, $user['id']]);
        }
    }

    sendResponse(true, [
        'verified' => true,
        'payment_id' => $paymentId,
        'order_id' => $orderId,
        'amount' => PLAN_AMOUNT_INR,
        'plan_months' => PLAN_MONTHS,
        'subscription_start' => $startDate,
        'subscription_end' => $endDate,
    ], 'Payment verified and 1-month subscription activated');
}

sendResponse(false, [], 'Invalid Razorpay action', 400);
