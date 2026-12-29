<?php
// ============================================================
// Website Enquiry Mail Handler
// From: info@thanvitechnologies.com -> To: hr@thanvitechnologies.com
// Sends only the submitted form details (no extra metadata/branding)
// ============================================================

header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        'status' => 'error',
        'message' => 'Method not allowed. Use POST.'
    ]);
    exit();
}

$FROM_EMAIL = 'info@thanvitechnologies.com';
$FROM_NAME  = 'Thanvi Technologies';
$TO_EMAIL   = 'hr@thanvitechnologies.com';

// cPanel SMTP Settings for info@thanvitechnologies.com
// Replace YOUR_EMAIL_PASSWORD below with the mailbox password for info@thanvitechnologies.com
// (Check cPanel -> Email Accounts -> info@thanvitechnologies.com -> Connect Devices if host/port differs)
$SMTP_HOST   = getenv('SMTP_HOST') ?: 'mail.thanvitechnologies.com';
$SMTP_PORT   = (int)(getenv('SMTP_PORT') ?: 465);
$SMTP_SECURE = strtolower(getenv('SMTP_SECURE') ?: 'ssl'); // 'ssl' (465) or 'tls' (587)
$SMTP_USER   = getenv('SMTP_USER') ?: $FROM_EMAIL;
$SMTP_PASS   = getenv('SMTP_PASS') ?: 'YOUR_EMAIL_PASSWORD';

// Read JSON or form-encoded payload
$rawBody = file_get_contents('php://input');
$data = json_decode($rawBody ?: '', true);
if (!is_array($data)) {
    $data = $_POST;
}

// Honeypot check (bots fill hidden _honey field)
if (!empty(trim((string)($data['_honey'] ?? '')))) {
    echo json_encode([
        'status' => 'success',
        'message' => 'Enquiry received.'
    ]);
    exit();
}

function cleanHeaderLine($value, $maxLen = 180) {
    $clean = trim((string)$value);
    $clean = preg_replace('/[\r\n]+/', ' ', $clean);
    if (function_exists('mb_substr')) {
        return mb_substr($clean, 0, $maxLen, 'UTF-8');
    }
    return substr($clean, 0, $maxLen);
}

$name        = cleanHeaderLine($data['name'] ?? '', 120);
$phone       = cleanHeaderLine($data['phone'] ?? '', 30);
$email       = cleanHeaderLine($data['email'] ?? '', 160);
$company     = cleanHeaderLine($data['company'] ?? '', 160);
$enquiryType = cleanHeaderLine($data['enquiry_type'] ?? 'General Enquiry', 120);
$message     = trim((string)($data['message'] ?? ''));

if (strlen($message) > 5000) {
    $message = function_exists('mb_substr')
        ? mb_substr($message, 0, 5000, 'UTF-8')
        : substr($message, 0, 5000);
}

// Validate required fields
$phoneDigits = preg_replace('/\D+/', '', $phone);
if (strlen($name) < 2) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Please enter your full name.']);
    exit();
}
if (strlen($phoneDigits) < 7 || strlen($phoneDigits) > 15) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Please enter a valid mobile number.']);
    exit();
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Please enter a valid email address.']);
    exit();
}
if (strlen($message) < 5) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Please enter your enquiry message.']);
    exit();
}

$subjectRaw        = "New Enquiry - {$name}";
$encodedSubject    = '=?UTF-8?B?' . base64_encode($subjectRaw) . '?=';
$encodedSenderName = '=?UTF-8?B?' . base64_encode($name) . '?=';
$fromHeader        = $FROM_NAME . ' <' . $FROM_EMAIL . '>';
$replyToHeader     = $encodedSenderName . ' <' . $email . '>';

$hName    = htmlspecialchars($name, ENT_QUOTES, 'UTF-8');
$hPhone   = htmlspecialchars($phone, ENT_QUOTES, 'UTF-8');
$hEmail   = htmlspecialchars($email, ENT_QUOTES, 'UTF-8');
$hType    = htmlspecialchars($enquiryType, ENT_QUOTES, 'UTF-8');
$hMessage = nl2br(htmlspecialchars($message, ENT_QUOTES, 'UTF-8'));

$companyRow = '';
if ($company !== '') {
    $hCompany = htmlspecialchars($company, ENT_QUOTES, 'UTF-8');
    $companyRow = "<tr><td style=\"padding:8px 12px; font-weight:700; border:1px solid #E5E7EB; width:160px; background:#F9FAFB;\">Company / Shop</td><td style=\"padding:8px 12px; border:1px solid #E5E7EB;\">{$hCompany}</td></tr>";
}

// Clean minimal body containing ONLY the submitted form details
$htmlBody = <<<HTML
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8" /></head>
<body style="margin:0; padding:16px; font-family:Arial, Helvetica, sans-serif; color:#111827; font-size:14px;">
  <table role="presentation" cellspacing="0" cellpadding="0" style="width:100%; max-width:560px; border-collapse:collapse;">
    <tr>
      <td style="padding:8px 12px; font-weight:700; border:1px solid #E5E7EB; width:160px; background:#F9FAFB;">Full Name</td>
      <td style="padding:8px 12px; border:1px solid #E5E7EB;">{$hName}</td>
    </tr>
    <tr>
      <td style="padding:8px 12px; font-weight:700; border:1px solid #E5E7EB; width:160px; background:#F9FAFB;">Mobile Number</td>
      <td style="padding:8px 12px; border:1px solid #E5E7EB;">{$hPhone}</td>
    </tr>
    <tr>
      <td style="padding:8px 12px; font-weight:700; border:1px solid #E5E7EB; width:160px; background:#F9FAFB;">Email Address</td>
      <td style="padding:8px 12px; border:1px solid #E5E7EB;">{$hEmail}</td>
    </tr>
    {$companyRow}
    <tr>
      <td style="padding:8px 12px; font-weight:700; border:1px solid #E5E7EB; width:160px; background:#F9FAFB;">Enquiry Type</td>
      <td style="padding:8px 12px; border:1px solid #E5E7EB;">{$hType}</td>
    </tr>
    <tr>
      <td style="padding:8px 12px; font-weight:700; border:1px solid #E5E7EB; width:160px; background:#F9FAFB; vertical-align:top;">Message</td>
      <td style="padding:8px 12px; border:1px solid #E5E7EB; line-height:1.55;">{$hMessage}</td>
    </tr>
  </table>
</body>
</html>
HTML;

function smtpReadResponse($fp) {
    $response = '';
    while (($line = fgets($fp, 515)) !== false) {
        $response .= $line;
        if (isset($line[3]) && $line[3] === ' ') {
            break;
        }
    }
    return $response;
}

function smtpCommand($fp, $cmd, $expectedCode) {
    if ($cmd !== null) {
        fwrite($fp, $cmd . "\r\n");
    }
    $resp = smtpReadResponse($fp);
    return strpos($resp, (string)$expectedCode) === 0;
}

function sendViaSmtp($host, $port, $secure, $user, $pass, $fromHeader, $fromEmail, $to, $replyToHeader, $encodedSubject, $htmlBody, &$errorOut = '') {
    $remote = ($secure === 'ssl' ? 'ssl://' : 'tcp://') . $host . ':' . $port;
    $context = stream_context_create([
        'ssl' => [
            'verify_peer' => true,
            'verify_peer_name' => true,
            'allow_self_signed' => false,
        ]
    ]);
    $fp = @stream_socket_client($remote, $errno, $errstr, 12, STREAM_CLIENT_CONNECT, $context);
    if (!$fp) {
        $errorOut = "SMTP connection failed ({$errno}: {$errstr})";
        return false;
    }
    stream_set_timeout($fp, 12);

    $ehloHost = preg_replace('/[^a-zA-Z0-9.-]/', '', (string)($_SERVER['HTTP_HOST'] ?? 'localhost')) ?: 'localhost';

    if (!smtpCommand($fp, null, 220) || !smtpCommand($fp, 'EHLO ' . $ehloHost, 250)) {
        $errorOut = 'SMTP greeting/EHLO failed.';
        @fclose($fp);
        return false;
    }

    if ($secure === 'tls') {
        $cryptoMethod = STREAM_CRYPTO_METHOD_TLSv1_2_CLIENT;
        if (defined('STREAM_CRYPTO_METHOD_TLSv1_3_CLIENT')) {
            $cryptoMethod |= STREAM_CRYPTO_METHOD_TLSv1_3_CLIENT;
        }
        if (!smtpCommand($fp, 'STARTTLS', 220)
            || !@stream_socket_enable_crypto($fp, true, $cryptoMethod)
            || !smtpCommand($fp, 'EHLO ' . $ehloHost, 250)) {
            $errorOut = 'SMTP STARTTLS negotiation failed.';
            @fclose($fp);
            return false;
        }
    }

    if (!smtpCommand($fp, 'AUTH LOGIN', 334)
        || !smtpCommand($fp, base64_encode($user), 334)
        || !smtpCommand($fp, base64_encode($pass), 235)) {
        $errorOut = 'SMTP authentication failed. Check email and password.';
        @fwrite($fp, "QUIT\r\n");
        @fclose($fp);
        return false;
    }

    if (!smtpCommand($fp, 'MAIL FROM:<' . $fromEmail . '>', 250)
        || !smtpCommand($fp, 'RCPT TO:<' . $to . '>', 250)
        || !smtpCommand($fp, 'DATA', 354)) {
        $errorOut = 'SMTP sender/recipient rejected by server.';
        @fwrite($fp, "QUIT\r\n");
        @fclose($fp);
        return false;
    }

    $fromDomain = substr(strrchr($fromEmail, '@') ?: '@thanvitechnologies.com', 1);
    $messageId = '<' . bin2hex(random_bytes(12)) . '@' . $fromDomain . '>';

    $rawHeaders = implode("\r\n", [
        'Date: ' . date('r'),
        'Message-ID: ' . $messageId,
        'From: ' . $fromHeader,
        'To: <' . $to . '>',
        'Reply-To: ' . $replyToHeader,
        'Subject: ' . $encodedSubject,
        'MIME-Version: 1.0',
        'Content-Type: text/html; charset=UTF-8',
        'Content-Transfer-Encoding: base64',
    ]);
    $encodedBody = rtrim(chunk_split(base64_encode($htmlBody)), "\r\n");
    $payload = $rawHeaders . "\r\n\r\n" . $encodedBody . "\r\n.";
    $ok = smtpCommand($fp, $payload, 250);
    if (!$ok) {
        $errorOut = 'SMTP message data was rejected by server.';
    }

    @fwrite($fp, "QUIT\r\n");
    @fclose($fp);
    return $ok;
}

$sent = false;
$smtpError = '';
$useSmtp = !empty($SMTP_HOST)
    && !empty($SMTP_USER)
    && !empty($SMTP_PASS)
    && $SMTP_PASS !== 'YOUR_EMAIL_PASSWORD';

if ($useSmtp) {
    $sent = sendViaSmtp(
        $SMTP_HOST,
        $SMTP_PORT,
        $SMTP_SECURE,
        $SMTP_USER,
        $SMTP_PASS,
        $fromHeader,
        $FROM_EMAIL,
        $TO_EMAIL,
        $replyToHeader,
        $encodedSubject,
        $htmlBody,
        $smtpError
    );
} else {
    $headers = [
        'MIME-Version: 1.0',
        'Content-Type: text/html; charset=UTF-8',
        'Content-Transfer-Encoding: 8bit',
        'From: ' . $fromHeader,
        'Reply-To: ' . $replyToHeader,
        'Return-Path: <' . $FROM_EMAIL . '>',
    ];

    $extraParams = escapeshellarg('-f' . $FROM_EMAIL);
    $sent = @mail($TO_EMAIL, $encodedSubject, $htmlBody, implode("\r\n", $headers), $extraParams);
    if (!$sent) {
        $sent = @mail($TO_EMAIL, $encodedSubject, $htmlBody, implode("\r\n", $headers));
    }
}

if ($sent) {
    echo json_encode([
        'status' => 'success',
        'message' => 'Enquiry sent successfully.'
    ]);
} else {
    http_response_code(503);
    echo json_encode([
        'status' => 'error',
        'message' => $useSmtp
            ? ($smtpError !== '' ? $smtpError : 'SMTP delivery failed. Please check SMTP host, port, and password.')
            : 'Server mail transport unavailable. Set SMTP_PASS in send_enquiry.php.'
    ]);
}
