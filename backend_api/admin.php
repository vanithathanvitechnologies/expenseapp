<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Thanvibiz Expense Tracker — Admin Portal (₹200/Month Subscription)</title>
  <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    :root {
      --primary: #6C5CE7;
      --primary-dark: #5846D8;
      --cyan: #06B6D4;
      --bg: #F6F4FF;
      --card: #FFFFFF;
      --border: #E5E1F5;
      --text-primary: #1E1B4B;
      --text-secondary: #64748B;
      --success: #16A34A;
      --success-bg: #DCFCE7;
      --danger: #E11D48;
      --danger-bg: #FFE4E6;
      --warning: #D97706;
      --warning-bg: #FEF3C7;
    }

    * {
      box-sizing: border-box;
      margin: 0;
      padding: 0;
      font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
    }

    html,
    body {
      max-width: 100%;
      overflow-x: hidden;
    }

    body {
      background: radial-gradient(circle at top left, #EDE9FE 0%, #F6F4FF 45%, #ECFEFF 100%);
      color: var(--text-primary);
      min-height: 100vh;
    }

    /* LOGIN OVERLAY */
    #loginScreen {
      position: fixed;
      inset: 0;
      background: radial-gradient(circle at top right, #DDD6FE 0%, #F6F4FF 55%, #CFFAFE 100%);
      display: flex;
      align-items: center;
      justify-content: center;
      z-index: 1000;
      padding: 20px;
    }

    .login-card {
      background: #fff;
      width: 100%;
      max-width: 430px;
      border-radius: 28px;
      padding: 36px 32px;
      border: 1.5px solid var(--border);
      box-shadow: 0 20px 50px rgba(108, 92, 231, 0.14);
      text-align: center;
    }

    .brand-emblem {
      width: 72px;
      height: 72px;
      border-radius: 20px;
      background: linear-gradient(135deg, #6C5CE7, #06B6D4);
      display: inline-flex;
      align-items: center;
      justify-content: center;
      color: #fff;
      font-size: 30px;
      font-weight: 800;
      margin-bottom: 14px;
      box-shadow: 0 10px 24px rgba(108, 92, 231, 0.3);
    }

    .brand-title {
      font-size: 26px;
      font-weight: 800;
      color: var(--text-primary);
      letter-spacing: -0.5px;
    }

    .brand-badge {
      display: inline-block;
      margin-top: 5px;
      padding: 4px 12px;
      border-radius: 999px;
      background: linear-gradient(90deg, #6C5CE7, #06B6D4);
      color: #fff;
      font-size: 11px;
      font-weight: 700;
      letter-spacing: 0.8px;
    }

    .login-sub {
      font-size: 13px;
      color: var(--text-secondary);
      margin: 12px 0 24px;
    }

    .form-group {
      text-align: left;
      margin-bottom: 16px;
    }

    .form-group label {
      display: block;
      font-size: 12px;
      font-weight: 700;
      color: var(--text-primary);
      margin-bottom: 6px;
    }

    .form-control {
      width: 100%;
      padding: 12px 14px;
      border-radius: 14px;
      border: 1.5px solid var(--border);
      background: #F9F8FE;
      font-size: 14px;
      color: var(--text-primary);
      outline: none;
      transition: all 0.2s;
    }

    .form-control:focus {
      border-color: var(--primary);
      background: #fff;
      box-shadow: 0 0 0 3px rgba(108, 92, 231, 0.12);
    }

    .btn {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 8px;
      padding: 12px 20px;
      border-radius: 14px;
      font-size: 14px;
      font-weight: 700;
      border: none;
      cursor: pointer;
      transition: all 0.2s;
      text-decoration: none;
    }

    .btn-primary {
      background: linear-gradient(135deg, #6C5CE7, #5846D8);
      color: #fff;
      box-shadow: 0 8px 20px rgba(108, 92, 231, 0.3);
    }

    .btn-primary:hover {
      transform: translateY(-1px);
      box-shadow: 0 12px 24px rgba(108, 92, 231, 0.4);
    }

    .btn-success {
      background: #16A34A;
      color: #fff;
      box-shadow: 0 6px 16px rgba(22, 163, 74, 0.25);
    }

    .btn-success:hover {
      background: #15803D;
    }

    .btn-danger {
      background: var(--danger-bg);
      color: var(--danger);
      border: 1px solid #FECDD3;
    }

    .btn-danger:hover {
      background: #FECDD3;
    }

    .btn-outline {
      background: #fff;
      color: var(--text-primary);
      border: 1.5px solid var(--border);
    }

    .btn-outline:hover {
      border-color: var(--primary);
      color: var(--primary);
    }

    .btn-sm {
      padding: 7px 12px;
      font-size: 12px;
      border-radius: 10px;
    }

    /* TOP NAVBAR */
    .navbar {
      background: rgba(255, 255, 255, 0.9);
      backdrop-filter: blur(12px);
      border-bottom: 1px solid var(--border);
      padding: 14px 28px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      position: sticky;
      top: 0;
      z-index: 100;
      flex-wrap: wrap;
      gap: 14px;
    }

    .nav-brand {
      display: flex;
      align-items: center;
      gap: 12px;
    }

    .nav-logo-box {
      width: 44px;
      height: 44px;
      border-radius: 12px;
      background: linear-gradient(135deg, #6C5CE7, #06B6D4);
      display: flex;
      align-items: center;
      justify-content: center;
      color: #fff;
      font-weight: 800;
      font-size: 20px;
      box-shadow: 0 4px 12px rgba(108, 92, 231, 0.25);
    }

    .nav-actions {
      display: flex;
      align-items: center;
      gap: 10px;
      flex-wrap: wrap;
    }

    .plan-pill {
      background: #EDE9FE;
      color: var(--primary);
      padding: 7px 14px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 800;
      border: 1px solid #DDD6FE;
    }

    /* MAIN CONTAINER */
    .container {
      max-width: 1360px;
      width: 100%;
      margin: 24px auto;
      padding: 0 20px 60px;
    }

    /* STATS GRID */
    .stats-grid {
      display: grid;
      grid-template-columns: repeat(4, minmax(0, 1fr));
      gap: 16px;
      margin-bottom: 24px;
    }

    .stat-card {
      background: var(--card);
      border-radius: 20px;
      padding: 20px;
      border: 1px solid var(--border);
      box-shadow: 0 8px 24px rgba(108, 92, 231, 0.05);
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      min-width: 0;
    }

    .stat-label {
      font-size: 13px;
      font-weight: 600;
      color: var(--text-secondary);
      margin-bottom: 6px;
    }

    .stat-value {
      font-size: 28px;
      font-weight: 800;
      color: var(--text-primary);
      line-height: 1.1;
    }

    .stat-sub {
      font-size: 11px;
      font-weight: 600;
      margin-top: 4px;
    }

    .stat-icon {
      width: 48px;
      height: 48px;
      border-radius: 14px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 22px;
      flex-shrink: 0;
    }

    /* MAIN LAYOUT GRID */
    .main-grid {
      display: grid;
      grid-template-columns: 340px minmax(0, 1fr);
      gap: 20px;
      align-items: start;
      width: 100%;
    }

    .panel-card {
      background: var(--card);
      border-radius: 22px;
      padding: 22px;
      border: 1px solid var(--border);
      box-shadow: 0 10px 30px rgba(108, 92, 231, 0.06);
      min-width: 0;
      max-width: 100%;
    }

    .panel-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 16px;
      flex-wrap: wrap;
      gap: 12px;
    }

    .panel-header > div {
      min-width: 0;
      flex: 1 1 220px;
    }

    .panel-title {
      font-size: 18px;
      font-weight: 800;
      color: var(--text-primary);
    }

    .date-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 10px;
    }

    .price-banner {
      background: linear-gradient(135deg, rgba(108, 92, 231, 0.08), rgba(6, 182, 212, 0.08));
      border: 1.5px dashed var(--primary);
      border-radius: 16px;
      padding: 14px;
      margin-bottom: 18px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 10px;
    }

    .price-tag {
      font-size: 22px;
      font-weight: 800;
      color: var(--primary);
      white-space: nowrap;
    }

    /* TABLE */
    .table-Responsive {
      width: 100%;
      max-width: 100%;
      overflow-x: auto;
      -webkit-overflow-scrolling: touch;
      border-radius: 14px;
      border: 1px solid #F1EFFB;
    }

    .table-Responsive::-webkit-scrollbar {
      height: 7px;
    }

    .table-Responsive::-webkit-scrollbar-track {
      background: #F4F2FC;
      border-radius: 999px;
    }

    .table-Responsive::-webkit-scrollbar-thumb {
      background: #C4B5FD;
      border-radius: 999px;
    }

    table {
      width: 100%;
      border-collapse: collapse;
    }

    th {
      text-align: left;
      padding: 12px 12px;
      font-size: 11px;
      text-transform: uppercase;
      letter-spacing: 0.6px;
      color: var(--text-secondary);
      border-bottom: 1.5px solid var(--border);
      background: #F9F8FE;
      white-space: nowrap;
    }

    td {
      padding: 13px 12px;
      border-bottom: 1px solid #F1EFFB;
      font-size: 13px;
      vertical-align: middle;
      word-break: break-word;
    }

    tr:last-child td {
      border-bottom: none;
    }

    tr:hover td {
      background: #FBFAFF;
    }

    .user-cell {
      display: flex;
      align-items: center;
      gap: 10px;
      min-width: 165px;
    }

    .avatar {
      width: 38px;
      height: 38px;
      border-radius: 50%;
      background: linear-gradient(135deg, #6C5CE7, #8B5CF6);
      color: #fff;
      font-weight: 800;
      font-size: 14px;
      display: flex;
      align-items: center;
      justify-content: center;
      flex-shrink: 0;
    }

    .actions-cell {
      text-align: right;
    }

    .action-group {
      display: inline-flex;
      flex-wrap: wrap;
      gap: 6px;
      justify-content: flex-end;
      align-items: center;
    }

    .badge {
      display: inline-flex;
      align-items: center;
      gap: 5px;
      padding: 5px 10px;
      border-radius: 999px;
      font-size: 11px;
      font-weight: 700;
      line-height: 1.25;
    }

    .badge-active {
      background: var(--success-bg);
      color: var(--success);
    }

    .badge-expired {
      background: var(--danger-bg);
      color: var(--danger);
    }

    .filter-bar {
      display: flex;
      gap: 8px;
      align-items: center;
      flex-wrap: wrap;
      margin-bottom: 16px;
    }

    .chip {
      padding: 7px 13px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 700;
      cursor: pointer;
      border: 1px solid var(--border);
      background: #fff;
      color: var(--text-secondary);
      transition: all 0.2s;
      white-space: nowrap;
    }

    .chip.active {
      background: var(--primary);
      color: #fff;
      border-color: var(--primary);
    }

    .toast {
      position: fixed;
      bottom: 24px;
      right: 24px;
      background: #1E1B4B;
      color: #fff;
      padding: 14px 20px;
      border-radius: 14px;
      font-size: 13.5px;
      font-weight: 600;
      box-shadow: 0 12px 30px rgba(0, 0, 0, 0.2);
      display: none;
      z-index: 2000;
      max-width: calc(100vw - 32px);
    }

    /* MODAL */
    .modal-backdrop {
      position: fixed;
      inset: 0;
      background: rgba(30, 27, 75, 0.45);
      backdrop-filter: blur(4px);
      display: none;
      align-items: center;
      justify-content: center;
      z-index: 1500;
      padding: 16px;
    }

    .modal-box {
      background: #fff;
      border-radius: 22px;
      width: 100%;
      max-width: 460px;
      max-height: 90vh;
      overflow-y: auto;
      padding: 24px;
      border: 1px solid var(--border);
      box-shadow: 0 20px 50px rgba(0, 0, 0, 0.2);
    }

    .payment-details-grid {
      display: grid;
      grid-template-columns: 145px minmax(0, 1fr);
      gap: 6px 12px;
      word-break: break-word;
    }

    /* TABLET & SMALL LAPTOP (<= 1140px) */
    @media (max-width: 1140px) {
      .stats-grid {
        grid-template-columns: repeat(2, minmax(0, 1fr));
      }
      .main-grid {
        grid-template-columns: 1fr;
      }
    }

    /* MOBILE RESPONSIVE (<= 768px) */
    @media (max-width: 768px) {
      .navbar {
        padding: 12px 14px;
        gap: 10px;
      }
      .nav-brand {
        width: 100%;
      }
      .nav-logo-box {
        width: 38px;
        height: 38px;
        font-size: 17px;
      }
      .nav-actions {
        width: 100%;
        gap: 8px;
      }
      .nav-actions .btn,
      .nav-actions .plan-pill {
        font-size: 11.5px;
        padding: 6px 10px;
        max-width: 100%;
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
      }
      .container {
        margin: 14px auto;
        padding: 0 12px 48px;
      }
      .stats-grid {
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 10px;
        margin-bottom: 16px;
      }
      .stat-card {
        padding: 14px;
        border-radius: 16px;
      }
      .stat-value {
        font-size: 22px;
      }
      .stat-label {
        font-size: 11.5px;
      }
      .stat-icon {
        width: 38px;
        height: 38px;
        font-size: 18px;
        border-radius: 12px;
      }
      .panel-card {
        padding: 16px;
        border-radius: 18px;
      }
      .panel-title {
        font-size: 16px;
      }
      #searchInput {
        max-width: 100% !important;
        width: 100%;
      }
      .filter-bar {
        flex-wrap: nowrap;
        overflow-x: auto;
        -webkit-overflow-scrolling: touch;
        padding-bottom: 4px;
      }
      .filter-bar::-webkit-scrollbar {
        display: none;
      }

      /* Mobile Card View for Users Table (Eliminates Horizontal Scrolling) */
      .table-Responsive {
        overflow-x: visible;
        border: none;
        border-radius: 0;
      }
      .table-Responsive table,
      .table-Responsive thead,
      .table-Responsive tbody,
      .table-Responsive th,
      .table-Responsive td,
      .table-Responsive tr {
        display: block;
        width: 100%;
      }
      .table-Responsive thead {
        display: none;
      }
      .table-Responsive tbody tr {
        background: #FFFFFF;
        border: 1.5px solid var(--border);
        border-radius: 16px;
        padding: 14px;
        margin-bottom: 12px;
        box-shadow: 0 4px 14px rgba(108, 92, 231, 0.05);
      }
      .table-Responsive tbody tr:hover td {
        background: transparent;
      }
      .table-Responsive tbody td {
        display: flex;
        align-items: flex-start;
        justify-content: space-between;
        gap: 10px;
        padding: 8px 0;
        border-bottom: 1px dashed #ECE7FA;
        text-align: right;
      }
      .table-Responsive tbody td[colspan] {
        display: block;
        text-align: center;
        border-bottom: none;
        padding: 24px 10px;
      }
      .table-Responsive tbody td[colspan]::before {
        display: none;
      }
      .table-Responsive tbody td::before {
        content: attr(data-label);
        font-size: 11px;
        font-weight: 800;
        text-transform: uppercase;
        letter-spacing: 0.4px;
        color: var(--text-secondary);
        text-align: left;
        flex-shrink: 0;
        padding-top: 2px;
      }
      .table-Responsive tbody td:first-child {
        display: block;
        text-align: left;
        padding-top: 0;
        padding-bottom: 10px;
      }
      .table-Responsive tbody td:first-child::before {
        display: none;
      }
      .table-Responsive tbody td:last-child {
        display: block;
        border-bottom: none;
        padding-top: 10px;
        padding-bottom: 0;
        text-align: left;
      }
      .table-Responsive tbody td:last-child::before {
        display: none;
      }
      .table-Responsive tbody td[data-label="Payment"] {
        flex-direction: column;
        align-items: stretch;
        text-align: left;
        gap: 6px;
      }
      .table-Responsive tbody td > div {
        max-width: 100%;
      }
      .user-cell {
        min-width: 0;
      }
      .action-group {
        display: flex;
        width: 100%;
        justify-content: flex-start;
      }
      .action-group .btn {
        flex: 1 1 auto;
        justify-content: center;
      }
      .modal-box {
        padding: 18px;
        border-radius: 18px;
      }
      .payment-details-grid {
        grid-template-columns: 1fr;
        gap: 4px;
      }
      .toast {
        left: 14px;
        right: 14px;
        bottom: 14px;
        text-align: center;
      }
      .login-card {
        padding: 26px 20px;
        border-radius: 22px;
      }
    }

    @media (max-width: 440px) {
      .stats-grid {
        grid-template-columns: 1fr;
      }
      .date-grid {
        grid-template-columns: 1fr;
      }
    }
  </style>
</head>
<body>

  <!-- ADMIN LOGIN SCREEN -->
  <div id="loginScreen">
    <div class="login-card">
      <div class="brand-emblem">T</div>
      <div class="brand-title">Thanvibiz</div>
      <div class="brand-badge">EXPENSE TRACKER • ADMIN</div>
      <p class="login-sub">User & Subscription Management Portal (₹200 / Month Plan)</p>

      <form id="adminLoginForm" onsubmit="handleAdminLogin(event)">
        <div class="form-group">
          <label>Admin Email</label>
          <input type="email" id="adminEmail" class="form-control" value="admin@thanvibiz.com" required />
        </div>
        <div class="form-group">
          <label>Admin Password</label>
          <input type="password" id="adminPass" class="form-control" value="admin123" required />
        </div>
        <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 8px;">
          Sign In to Admin Portal
        </button>
      </form>
    </div>
  </div>

  <!-- TOP NAVBAR -->
  <header class="navbar">
    <div class="nav-brand">
      <div class="nav-logo-box">T</div>
      <div>
        <div style="display:flex; align-items:center; gap:8px;">
          <span style="font-size:20px; font-weight:800; letter-spacing:-0.4px;">Thanvibiz</span>
          <span class="brand-badge" style="margin-top:0;">EXPENSE TRACKER</span>
        </div>
        <div style="font-size:12px; color:var(--text-secondary); font-weight:600;">
          Admin Subscription & User Control Center
        </div>
      </div>
    </div>

    <div class="nav-actions">
      <span class="plan-pill">💳 Standard Plan: ₹200 / Month</span>
      <button class="btn btn-outline btn-sm" onclick="openUpiConfigModal()" id="upiNavBtn">🏦 Thanvi UPI: thanvitechnologies7@okhdfcbank (8438164916)</button>
      <button class="btn btn-outline btn-sm" onclick="openApiConfigModal()">⚙️ Server URL</button>
      <button class="btn btn-primary btn-sm" onclick="loadUsers()">🔄 Refresh</button>
      <button class="btn btn-danger btn-sm" onclick="logoutAdmin()">Logout</button>
    </div>
  </header>

  <!-- MAIN CONTENT -->
  <main class="container">
    <!-- PENDING UPI PAYMENTS VERIFICATION BANNER -->
    <section id="pendingPaymentsSection" style="display:none; margin-bottom:24px;">
      <div style="background:linear-gradient(135deg, #FFFBEB 0%, #FEF3C7 100%); border:2px solid #F59E0B; border-radius:22px; padding:20px 24px; box-shadow:0 12px 30px rgba(245, 158, 11, 0.14);">
        <div style="display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px; margin-bottom:14px;">
          <div style="display:flex; align-items:center; gap:10px;">
            <span style="font-size:24px;">🔔</span>
            <div>
              <div style="font-size:16px; font-weight:800; color:#92400E;">
                Pending UPI Payment Verifications (<span id="pendingCountBadge">0</span>)
              </div>
              <div style="font-size:12.5px; color:#B45309; font-weight:600;">
                Check if the UPI amount is received in Thanvibiz bank/UPI account, then click <strong>"Confirm Payment & Activate Login"</strong> to allow the user to log in.
              </div>
            </div>
          </div>
        </div>
        <div id="pendingPaymentsList" style="display:grid; gap:12px;"></div>
      </div>
    </section>

    <!-- 4 KPI STAT CARDS -->
    <section class="stats-grid">
      <div class="stat-card">
        <div>
          <div class="stat-label">Total Users</div>
          <div class="stat-value" id="statTotalUsers">0</div>
          <div class="stat-sub" style="color:var(--primary);">Registered accounts</div>
        </div>
        <div class="stat-icon" style="background:#EDE9FE; color:var(--primary);">👥</div>
      </div>

      <div class="stat-card">
        <div>
          <div class="stat-label">Active Subscriptions</div>
          <div class="stat-value" id="statActiveUsers" style="color:var(--success);">0</div>
          <div class="stat-sub" style="color:var(--success);">Login enabled</div>
        </div>
        <div class="stat-icon" style="background:var(--success-bg); color:var(--success);">✅</div>
      </div>

      <div class="stat-card">
        <div>
          <div class="stat-label">Plan Expired (Blocked)</div>
          <div class="stat-value" id="statExpiredUsers" style="color:var(--danger);">0</div>
          <div class="stat-sub" style="color:var(--danger);">Login disabled • Needs reactivation</div>
        </div>
        <div class="stat-icon" style="background:var(--danger-bg); color:var(--danger);">⛔</div>
      </div>

      <div class="stat-card">
        <div>
          <div class="stat-label">Subscription Revenue</div>
          <div class="stat-value" id="statRevenue">₹0</div>
          <div class="stat-sub" style="color:#0284C7;">@ ₹200 / Month per user</div>
        </div>
        <div class="stat-icon" style="background:#E0F2FE; color:#0284C7;">₹</div>
      </div>
    </section>

    <!-- MAIN 2-COLUMN SECTION: ADD USER + USER LIST -->
    <div class="main-grid">
      <!-- LEFT: CREATE USER WITH ₹200/MONTH PLAN -->
      <div class="panel-card">
        <div class="panel-header">
          <div class="panel-title">➕ Add New User</div>
        </div>

        <div class="price-banner">
          <div>
            <div style="font-size:12px; font-weight:700; color:var(--text-primary);">Subscription Plan</div>
            <div style="font-size:11px; color:var(--text-secondary);">Auto-blocks login after expiry</div>
          </div>
          <div class="price-tag" id="calculatedPriceTag">₹200<span style="font-size:12px; font-weight:600;">/mo</span></div>
        </div>

        <form id="addUserForm" onsubmit="handleCreateUser(event)">
          <div class="form-group">
            <label>Full Name *</label>
            <input type="text" id="newUserName" class="form-control" placeholder="e.g. Ramesh Kumar" required />
          </div>

          <div class="form-group">
            <label>Email Address (Login ID) *</label>
            <input type="email" id="newUserEmail" class="form-control" placeholder="e.g. ramesh@company.com" required />
          </div>

          <div class="form-group">
            <label>Phone Number</label>
            <input type="text" id="newUserPhone" class="form-control" placeholder="e.g. 9876543210" />
          </div>

          <div class="form-group">
            <label>Login Password *</label>
            <input type="text" id="newUserPassword" class="form-control" value="password123" required />
          </div>

          <div class="form-group">
            <label>Subscription Plan Duration (₹200 / Month) *</label>
            <select id="newUserMonths" class="form-control" onchange="updateCalculatedPlan()">
              <option value="1" selected>1 Month Plan — ₹200 (30 Days)</option>
              <option value="2">2 Months Plan — ₹400 (60 Days)</option>
              <option value="3">3 Months Plan — ₹600 (90 Days)</option>
              <option value="6">6 Months Plan — ₹1,200 (180 Days)</option>
              <option value="12">12 Months Plan — ₹2,400 (1 Year)</option>
            </select>
          </div>

          <div class="date-grid">
            <div class="form-group">
              <label>Plan Start Date</label>
              <input type="date" id="newUserStart" class="form-control" onchange="updateCalculatedEndDate()" required />
            </div>
            <div class="form-group">
              <label>Plan End Date</label>
              <input type="date" id="newUserEnd" class="form-control" required />
            </div>
          </div>

          <div style="background:#FFFBEB; border:1px solid #FDE68A; border-radius:12px; padding:10px 12px; font-size:11.5px; color:#92400E; margin-bottom:16px;">
            🔒 <strong>Auto Login Lock:</strong> Once the plan end date is reached, this user cannot log in to the app until Admin clicks <strong>Reactivate</strong>.
          </div>

          <button type="submit" class="btn btn-primary" style="width:100%;">
            Create User & Activate ₹200/Mo Plan
          </button>
        </form>
      </div>

      <!-- RIGHT: USERS & SUBSCRIPTION STATUS TABLE -->
      <div class="panel-card">
        <div class="panel-header">
          <div>
            <div class="panel-title">📋 Users & Subscription Status</div>
            <div style="font-size:12px; color:var(--text-secondary); margin-top:2px;">
              Manage monthly subscriptions, reactivate expired users, or block login
            </div>
          </div>
          <input
            type="text"
            id="searchInput"
            class="form-control"
            style="max-width:240px;"
            placeholder="🔍 Search name or email..."
            oninput="renderUsersTable()"
          />
        </div>

        <div class="filter-bar">
          <button class="chip active" id="filterAll" onclick="setFilter('all')">All Users</button>
          <button class="chip" id="filterPending" onclick="setFilter('pending')">⏳ Pending UPI Verification</button>
          <button class="chip" id="filterActive" onclick="setFilter('active')">✅ Active Plan</button>
          <button class="chip" id="filterExpired" onclick="setFilter('expired')">⛔ Plan Completed / Expired</button>
        </div>

        <div class="table-Responsive">
          <table>
            <thead>
              <tr>
                <th>User</th>
                <th>Plan (₹200/Mo)</th>
                <th>Validity Period</th>
                <th>UPI Payment Details</th>
                <th>Login Status</th>
                <th style="text-align:right;">Admin Actions</th>
              </tr>
            </thead>
            <tbody id="usersTableBody">
              <tr>
                <td colspan="6" style="text-align:center; padding:32px; color:var(--text-secondary);">
                  Loading users...
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </main>

  <!-- REACTIVATE MODAL -->
  <div class="modal-backdrop" id="reactivateModal">
    <div class="modal-box">
      <h3 style="font-size:18px; font-weight:800; margin-bottom:6px;">⚡ Reactivate / Renew Plan</h3>
      <p id="reactivateUserLabel" style="font-size:13px; color:var(--text-secondary); margin-bottom:18px;"></p>
      <input type="hidden" id="reactivateUserId" />

      <div class="form-group">
        <label>Select Renewal Plan (₹200 / Month)</label>
        <select id="reactivateMonths" class="form-control">
          <option value="1" selected>1 Month Renewal — ₹200</option>
          <option value="2">2 Months Renewal — ₹400</option>
          <option value="3">3 Months Renewal — ₹600</option>
          <option value="6">6 Months Renewal — ₹1,200</option>
          <option value="12">12 Months Renewal — ₹2,400</option>
        </select>
      </div>

      <div style="display:flex; gap:10px; justify-content:flex-end; margin-top:20px;">
        <button class="btn btn-outline btn-sm" onclick="closeReactivateModal()">Cancel</button>
        <button class="btn btn-success btn-sm" onclick="confirmReactivate()">✅ Confirm & Reactivate Login</button>
      </div>
    </div>
  </div>

  <!-- USER UPI PAYMENT DETAILS & CONFIRMATION MODAL -->
  <div class="modal-backdrop" id="paymentDetailsModal">
    <div class="modal-box" style="max-width:500px;">
      <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:10px;">
        <div>
          <h3 style="font-size:18px; font-weight:800; color:var(--text-primary);">💳 User UPI Payment Details & Confirmation</h3>
          <p style="font-size:12px; color:var(--text-secondary); margin-top:2px;">
            Verify payment in <strong>Thanvi Technologies UPI (thanvitechnologies7@okhdfcbank / 8438164916)</strong> and confirm to unlock login.
          </p>
        </div>
        <button class="btn btn-outline btn-sm" onclick="closePaymentDetailsModal()">✕</button>
      </div>

      <input type="hidden" id="verifyPaymentUserId" />

      <div id="paymentDetailsCardBody" style="background:#F8F7FF; border:1.5px solid #DDD6FE; border-radius:16px; padding:16px; margin-bottom:16px; font-size:13px; line-height:1.7;">
      </div>

      <div class="form-group">
        <label>Subscription Duration to Activate (₹200 / Month)</label>
        <select id="verifyPaymentMonths" class="form-control">
          <option value="1">1 Month Plan — ₹200</option>
          <option value="2">2 Months Plan — ₹400</option>
          <option value="3">3 Months Plan — ₹600</option>
          <option value="6">6 Months Plan — ₹1,200</option>
          <option value="12">12 Months Plan — ₹2,400</option>
        </select>
      </div>

      <div style="display:flex; gap:10px; justify-content:flex-end; flex-wrap:wrap; margin-top:18px;">
        <button class="btn btn-outline btn-sm" onclick="closePaymentDetailsModal()">Close</button>
        <button class="btn btn-danger btn-sm" onclick="rejectFromPaymentModal()">❌ Not Received • Reject</button>
        <button class="btn btn-success btn-sm" onclick="confirmFromPaymentModal()">✅ Amount Received • Confirm & Activate Login</button>
      </div>
    </div>
  </div>

  <!-- SERVER CONFIG MODAL -->
  <div class="modal-backdrop" id="apiConfigModal">
    <div class="modal-box">
      <h3 style="font-size:18px; font-weight:800; margin-bottom:6px;">⚙️ Backend API URL</h3>
      <p style="font-size:12px; color:var(--text-secondary); margin-bottom:16px;">
        Point to your live server or local PHP backend folder (`backend_api`).
      </p>
      <div class="form-group">
        <label>API Base URL</label>
        <input type="text" id="apiBaseUrlInput" class="form-control" placeholder="https://thanvibiz.app/expense/backend_api" />
      </div>
      <div style="display:flex; gap:10px; justify-content:flex-end; margin-top:18px;">
        <button class="btn btn-outline btn-sm" onclick="closeApiConfigModal()">Cancel</button>
        <button class="btn btn-primary btn-sm" onclick="saveApiBaseUrl()">Save & Connect</button>
      </div>
    </div>
  </div>

  <!-- THANVIBIZ UPI CONFIG MODAL -->
  <div class="modal-backdrop" id="upiConfigModal">
    <div class="modal-box">
      <h3 style="font-size:18px; font-weight:800; margin-bottom:6px;">🏦 Official UPI Settings (Thanvi Technologies)</h3>
      <p style="font-size:12px; color:var(--text-secondary); margin-bottom:16px;">
        Expired users in the mobile/web app will scan & pay ₹200/month to this UPI ID or GPay/PhonePe number.
      </p>
      <div class="form-group">
        <label>Official UPI ID *</label>
        <input type="text" id="thanvibizUpiIdInput" class="form-control" placeholder="thanvitechnologies7@okhdfcbank" />
      </div>
      <div class="form-group">
        <label>GPay / PhonePe / UPI Phone Number *</label>
        <input type="text" id="thanvibizUpiPhoneInput" class="form-control" placeholder="8438164916" />
      </div>
      <div class="form-group">
        <label>Merchant / Account Name *</label>
        <input type="text" id="thanvibizMerchantInput" class="form-control" placeholder="Thanvi Technologies" />
      </div>
      <div style="display:flex; gap:10px; justify-content:flex-end; margin-top:18px;">
        <button class="btn btn-outline btn-sm" onclick="closeUpiConfigModal()">Cancel</button>
        <button class="btn btn-primary btn-sm" onclick="saveUpiConfig()">Save UPI Details</button>
      </div>
    </div>
  </div>

  <div class="toast" id="toastMsg"></div>

  <script>
    // Determine default API Base URL
    const defaultRemoteApi = 'https://thanvibiz.app/expense/backend_api';
    let savedAdminApi = localStorage.getItem('thanvibiz_admin_api_url');
    if (savedAdminApi && savedAdminApi.includes('ttbilling.in/expenseapp/backend_api')) {
      savedAdminApi = defaultRemoteApi;
      localStorage.setItem('thanvibiz_admin_api_url', defaultRemoteApi);
    }
    let apiBaseUrl = savedAdminApi || defaultRemoteApi;

    // If opened directly from backend_api/admin.php on a server, use current directory
    if (window.location.protocol.startsWith('http') && window.location.pathname.includes('/backend_api')) {
      apiBaseUrl = window.location.origin + window.location.pathname.substring(0, window.location.pathname.lastIndexOf('/'));
    }

    let allUsers = [];
    let currentFilter = 'all';
    let registryUserId = null;
    let validCategoryId = null;

    async function registerUserOnLiveServer(userObj) {
      const rawEmail = (userObj.email || '').trim();
      const lowerEmail = rawEmail.toLowerCase();
      const pass = userObj.password || 'password123';
      const name = userObj.name || rawEmail.split('@')[0] || 'User';

      try {
        await fetch(`${apiBaseUrl}/auth.php?action=register`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ name, email: rawEmail, password: pass })
        });
        if (rawEmail !== lowerEmail) {
          await fetch(`${apiBaseUrl}/auth.php?action=register`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ name, email: lowerEmail, password: pass })
          });
        }
      } catch (e) {
        console.warn('registerUserOnLiveServer error:', e);
      }
    }

    async function getValidCategoryId(regUid) {
      if (validCategoryId) return validCategoryId;
      try {
        const res = await fetch(`${apiBaseUrl}/categories.php?user_id=${regUid}`);
        const json = await res.json();
        if (json.status === 'success' && Array.isArray(json.data) && json.data.length > 0) {
          validCategoryId = parseInt(json.data[0].id, 10);
          return validCategoryId;
        }
        const createRes = await fetch(`${apiBaseUrl}/categories.php?user_id=${regUid}`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ name: 'Subscription Registry', icon: 'badge', color: '#6C5CE7', type: 'expense', budget_limit: 0 })
        });
        const createJson = await createRes.json();
        if (createJson.status === 'success' && createJson.data && createJson.data.id) {
          validCategoryId = parseInt(createJson.data.id, 10);
          return validCategoryId;
        }
      } catch (_) {}
      return 1;
    }

    // Cloud Registry Helper: Uses existing live MySQL endpoints (expenses.php?user_id=1)
    // on https://thanvibiz.app/expense/backend_api if admin_api.php is not yet uploaded to cPanel
    async function getCloudRegistryUserId() {
      return 1;
    }

    async function fetchCloudRegistryUsers() {
      const regUid = await getCloudRegistryUserId();
      try {
        const res = await fetch(`${apiBaseUrl}/expenses.php?user_id=${regUid}&search=SUB_USER:`);
        const json = await res.json();
        if (json.status === 'success' && Array.isArray(json.data)) {
          const usersMap = new Map();
          json.data.forEach(row => {
            if (row.title && row.title.startsWith('SUB_USER:') && row.notes) {
              try {
                const u = JSON.parse(row.notes);
                const emailKey = (u.email || '').toLowerCase();
                // expenses.php returns rows ordered by id DESC (newest first), so keep the first seen entry
                if (!usersMap.has(emailKey)) {
                  u._expenseRowId = parseInt(row.id, 10);
                  usersMap.set(emailKey, u);
                }
              } catch (_) {}
            }
          });
          return Array.from(usersMap.values());
        }
      } catch (e) {
        console.warn('fetchCloudRegistryUsers error:', e);
      }
      return null;
    }

    async function upsertCloudRegistryUser(userObj) {
      // 1. Register user in live MySQL `users` table if supported
      await registerUserOnLiveServer(userObj);

      // 2. Store subscription metadata in Cloud Registry (user_id=1, date 2000-01-01)
      const regUid = await getCloudRegistryUserId();
      const catId = await getValidCategoryId(regUid);
      const emailKey = (userObj.email || '').trim().toLowerCase();
      const titleTag = `SUB_USER:${emailKey}`;

      try {
        const listRes = await fetch(`${apiBaseUrl}/expenses.php?user_id=${regUid}&search=${encodeURIComponent(titleTag)}`);
        const listJson = await listRes.json();
        let existingRowId = userObj._expenseRowId || null;
        if (!existingRowId && listJson.status === 'success' && Array.isArray(listJson.data)) {
          const found = listJson.data.find(r => (r.title || '').toLowerCase() === titleTag.toLowerCase());
          if (found) existingRowId = parseInt(found.id, 10);
        }

        const payload = {
          id: existingRowId,
          category_id: catId,
          title: titleTag,
          amount: 0.01,
          expense_date: '2000-01-01',
          payment_method: parseInt(userObj.is_active, 10) === 1 ? 'ACTIVE' : 'EXPIRED',
          notes: JSON.stringify(userObj)
        };

        if (existingRowId) {
          await fetch(`${apiBaseUrl}/expenses.php?user_id=${regUid}`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
          });
        } else {
          await fetch(`${apiBaseUrl}/expenses.php?user_id=${regUid}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
          });
        }
        return true;
      } catch (e) {
        console.warn('upsertCloudRegistryUser error:', e);
        return false;
      }
    }

    // Local fallback users storage so Admin Portal works even when offline / local file://
    function getLocalUsers() {
      const raw = localStorage.getItem('thanvibiz_local_users');
      if (raw) {
        try { return JSON.parse(raw); } catch (_) {}
      }
      const today = new Date().toISOString().split('T')[0];
      const nextMonth = new Date(Date.now() + 30 * 86400000).toISOString().split('T')[0];
      const seed = [
        {
          id: 1,
          name: 'Demo User',
          email: 'demo@expense.com',
          phone: '9876543210',
          password: 'password123',
          plan_name: 'Monthly Plan (₹200/mo)',
          plan_amount: 200,
          plan_months: 1,
          subscription_start: today,
          subscription_end: nextMonth,
          is_active: 1
        }
      ];
      localStorage.setItem('thanvibiz_local_users', JSON.stringify(seed));
      return seed;
    }

    function saveLocalUsers(list) {
      localStorage.setItem('thanvibiz_local_users', JSON.stringify(list));
    }

    function initDates() {
      const today = new Date();
      const startStr = today.toISOString().split('T')[0];
      document.getElementById('newUserStart').value = startStr;
      updateCalculatedEndDate();
    }

    function updateCalculatedPlan() {
      const months = parseInt(document.getElementById('newUserMonths').value || '1', 10);
      const total = months * 200;
      document.getElementById('calculatedPriceTag').innerHTML = `₹${total}<span style="font-size:12px; font-weight:600;">/${months === 1 ? 'mo' : months + ' mos'}</span>`;
      updateCalculatedEndDate();
    }

    function updateCalculatedEndDate() {
      const startVal = document.getElementById('newUserStart').value;
      const months = parseInt(document.getElementById('newUserMonths').value || '1', 10);
      if (!startVal) return;
      const d = new Date(startVal);
      d.setMonth(d.getMonth() + months);
      document.getElementById('newUserEnd').value = d.toISOString().split('T')[0];
    }

    function showToast(msg) {
      const el = document.getElementById('toastMsg');
      el.textContent = msg;
      el.style.display = 'block';
      setTimeout(() => { el.style.display = 'none'; }, 3500);
    }

    function handleAdminLogin(e) {
      e.preventDefault();
      const email = document.getElementById('adminEmail').value.trim();
      const pass = document.getElementById('adminPass').value.trim();
      if (email && pass) {
        sessionStorage.setItem('thanvibiz_admin_logged_in', '1');
        document.getElementById('loginScreen').style.display = 'none';
        loadUsers();
      }
    }

    function logoutAdmin() {
      sessionStorage.removeItem('thanvibiz_admin_logged_in');
      document.getElementById('loginScreen').style.display = 'flex';
    }

    function setFilter(f) {
      currentFilter = f;
      document.getElementById('filterAll').classList.toggle('active', f === 'all');
      document.getElementById('filterPending').classList.toggle('active', f === 'pending');
      document.getElementById('filterActive').classList.toggle('active', f === 'active');
      document.getElementById('filterExpired').classList.toggle('active', f === 'expired');
      renderUsersTable();
    }

    function computeUserStatus(u) {
      const today = new Date().toISOString().split('T')[0];
      const end = u.subscription_end || today;
      const diffMs = new Date(end) - new Date(today);
      const daysLeft = Math.ceil(diffMs / 86400000);
      const isPendingPayment = u.payment_status === 'PENDING_VERIFICATION';
      const isExpired = isPendingPayment || (parseInt(u.is_active, 10) === 0) || (end < today);
      return { isExpired, isPendingPayment, daysLeft };
    }

    async function loadUsers() {
      await loadUpiConfig();

      // 1. Fetch latest Cloud Registry users FIRST so any user UPI payment submitted from the app is immediately loaded!
      const cloudUsers = await fetchCloudRegistryUsers();
      const localList = getLocalUsers();

      if (cloudUsers && cloudUsers.length > 0) {
        const mergedMap = new Map();
        localList.forEach(u => mergedMap.set((u.email || '').toLowerCase(), u));
        // Cloud Registry takes priority (contains live user UPI payments & status)
        cloudUsers.forEach(cu => mergedMap.set((cu.email || '').toLowerCase(), cu));
        allUsers = Array.from(mergedMap.values());
        saveLocalUsers(allUsers);
        updateStats();
        renderPendingPaymentsSection();
        renderUsersTable();
        return;
      }

      // 2. Try dedicated admin_api.php if available
      try {
        const res = await fetch(`${apiBaseUrl}/admin_api.php?action=users`);
        if (res.ok) {
          const json = await res.json();
          if (json.status === 'success' && json.data && Array.isArray(json.data.users)) {
            allUsers = json.data.users;
            saveLocalUsers(allUsers);
            updateStats();
            renderPendingPaymentsSection();
            renderUsersTable();
            return;
          }
        }
      } catch (_) {}

      // 3. Seed local users to cloud registry if cloud was empty
      for (const locUser of localList) {
        await upsertCloudRegistryUser(locUser);
      }

      allUsers = localList;
      updateStats();
      renderPendingPaymentsSection();
      renderUsersTable();
    }

    function updateStats() {
      let active = 0;
      let expired = 0;
      let pending = 0;
      let revenue = 0;

      allUsers.forEach(u => {
        const { isExpired, isPendingPayment } = computeUserStatus(u);
        if (isPendingPayment) pending++;
        if (isExpired) expired++;
        else active++;
        revenue += parseFloat(u.plan_amount || 200);
      });

      document.getElementById('statTotalUsers').textContent = allUsers.length;
      document.getElementById('statActiveUsers').textContent = active;
      document.getElementById('statExpiredUsers').textContent = expired;
      document.getElementById('statRevenue').textContent = '₹' + revenue.toLocaleString('en-IN');
      const filterPendingBtn = document.getElementById('filterPending');
      if (filterPendingBtn) {
        filterPendingBtn.innerHTML = `⏳ Pending UPI Verification (${pending})`;
      }
    }

    function renderPendingPaymentsSection() {
      const section = document.getElementById('pendingPaymentsSection');
      const listEl = document.getElementById('pendingPaymentsList');
      const countBadge = document.getElementById('pendingCountBadge');

      const pendingUsers = allUsers.filter(u => u.payment_status === 'PENDING_VERIFICATION');
      countBadge.textContent = pendingUsers.length;

      if (pendingUsers.length === 0) {
        section.style.display = 'none';
        return;
      }

      section.style.display = 'block';
      listEl.innerHTML = pendingUsers.map(u => {
        const paidAmt = parseFloat(u.payment_amount || 200).toFixed(0);
        const paidMonths = u.payment_months || 1;
        const paidDate = u.payment_date || '-';
        const paidApp = u.payment_app || 'UPI';
        const paidUtr = u.payment_utr || '-';
        const paidSender = u.payment_sender || u.phone || '-';

        return `
          <div style="background:#fff; border:1.5px solid #FCD34D; border-radius:16px; padding:14px 18px; display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:14px;">
            <div>
              <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                <span style="font-size:15px; font-weight:800; color:var(--text-primary);">${escapeHtml(u.name)}</span>
                <span style="font-size:12px; color:var(--text-secondary);">(${escapeHtml(u.email)})</span>
                <span style="background:#FEF3C7; color:#B45309; font-size:11px; font-weight:800; padding:3px 10px; border-radius:999px;">
                  ⏳ Paid ₹${paidAmt} (${paidMonths} Mo) • Waiting for Admin Check
                </span>
              </div>
              <div style="margin-top:6px; font-size:12.5px; color:var(--text-primary); display:flex; flex-wrap:wrap; gap:14px;">
                <span>📅 <strong>Payment Date:</strong> ${escapeHtml(paidDate)}</span>
                <span>💰 <strong>Amount:</strong> <strong style="color:var(--success);">₹${paidAmt}</strong> (${paidMonths} Month Plan)</span>
                <span>📱 <strong>UPI App:</strong> ${escapeHtml(paidApp)}</span>
                <span>🧾 <strong>UTR / UPI Ref No:</strong> <code style="background:#F1F5F9; padding:2px 6px; border-radius:6px; font-weight:800; color:var(--primary);">${escapeHtml(paidUtr)}</code></span>
                <span>👤 <strong>Paid From:</strong> ${escapeHtml(paidSender)}</span>
              </div>
            </div>
            <div style="display:flex; gap:8px; align-items:center;">
              <button class="btn btn-success btn-sm" onclick="confirmUpiPayment(${u.id})">
                ✅ Amount Received • Confirm & Activate Login
              </button>
              <button class="btn btn-danger btn-sm" onclick="rejectUpiPayment(${u.id})">
                ❌ Not Received • Reject
              </button>
            </div>
          </div>
        `;
      }).join('');
    }

    function renderUsersTable() {
      const tbody = document.getElementById('usersTableBody');
      const q = (document.getElementById('searchInput').value || '').toLowerCase().trim();

      const filtered = allUsers.filter(u => {
        const { isExpired, isPendingPayment } = computeUserStatus(u);
        if (currentFilter === 'pending' && !isPendingPayment) return false;
        if (currentFilter === 'active' && isExpired) return false;
        if (currentFilter === 'expired' && !isExpired) return false;
        if (q) {
          const matchName = (u.name || '').toLowerCase().includes(q);
          const matchEmail = (u.email || '').toLowerCase().includes(q);
          const matchPhone = (u.phone || '').toLowerCase().includes(q);
          const matchUtr = (u.payment_utr || '').toLowerCase().includes(q);
          return matchName || matchEmail || matchPhone || matchUtr;
        }
        return true;
      });

      if (filtered.length === 0) {
        tbody.innerHTML = `
          <tr>
            <td colspan="6" style="text-align:center; padding:36px; color:var(--text-secondary);">
              No users found matching filter.
            </td>
          </tr>`;
        return;
      }

      tbody.innerHTML = filtered.map(u => {
        const { isExpired, isPendingPayment, daysLeft } = computeUserStatus(u);
        const initial = (u.name || 'U').charAt(0).toUpperCase();
        const planAmt = parseFloat(u.plan_amount || 200).toFixed(0);
        const months = u.plan_months || 1;

        const validityBadge = isExpired
          ? `<div style="font-size:11.5px; color:var(--danger); font-weight:700;">Ended: ${u.subscription_end || '-'}</div>
             <div style="font-size:11px; color:var(--text-secondary);">${isPendingPayment ? 'User submitted UPI payment' : 'Needs UPI payment or Admin reactivation'}</div>`
          : `<div style="font-size:12px; font-weight:700; color:var(--text-primary);">${u.subscription_start || '-'} → ${u.subscription_end || '-'}</div>
             <div style="font-size:11px; color:var(--success); font-weight:700;">${daysLeft} day(s) remaining</div>`;

        const pDate = u.payment_date || u.subscription_start || '-';
        const pAmt = parseFloat(u.payment_amount || u.plan_amount || 200).toFixed(0);
        const pMos = u.payment_months || u.plan_months || 1;
        const pApp = u.payment_app || 'UPI / Admin Plan';
        const pUtr = u.payment_utr || 'Initial Plan';
        const pSender = u.payment_sender || u.phone || '-';
        const pStatusBadge = u.payment_status === 'PENDING_VERIFICATION'
          ? `<span style="background:#FEF3C7; color:#B45309; font-size:10.5px; font-weight:800; padding:2px 8px; border-radius:999px;">⏳ Pending Admin Check</span>`
          : (u.payment_status === 'REJECTED'
            ? `<span style="background:#FFE4E6; color:#E11D48; font-size:10.5px; font-weight:800; padding:2px 8px; border-radius:999px;">❌ Rejected</span>`
            : `<span style="background:#DCFCE7; color:#16A34A; font-size:10.5px; font-weight:800; padding:2px 8px; border-radius:999px;">✅ Confirmed</span>`);

        const paymentDetailsCell = `
          <div style="font-size:12px; font-weight:800; color:var(--text-primary);">
            ₹${pAmt} (${pMos} Mo) • ${escapeHtml(pApp)}
          </div>
          <div style="font-size:11px; color:var(--primary); font-weight:700;">
            UTR/Ref: ${escapeHtml(pUtr)}
          </div>
          <div style="font-size:11px; color:var(--text-secondary);">
            📅 Date: ${escapeHtml(pDate)} | From: ${escapeHtml(pSender)}
          </div>
          <div style="margin-top:4px; display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
            ${pStatusBadge}
            <button class="btn btn-outline btn-sm" style="padding:2px 8px; font-size:10.5px;" onclick="openPaymentDetailsModal(${u.id})">
              🔍 View Details & Confirm
            </button>
          </div>
        `;

        const statusBadge = isPendingPayment
          ? `<span class="badge" style="background:#FEF3C7; color:#B45309;">⏳ UPI Paid • Awaiting Admin Confirm</span>`
          : (isExpired
            ? `<span class="badge badge-expired">⛔ Plan Completed (Login Blocked)</span>`
            : `<span class="badge badge-active">● Active (Login Allowed)</span>`);

        return `
          <tr>
            <td data-label="User">
              <div class="user-cell">
                <div class="avatar">${initial}</div>
                <div style="min-width:0;">
                  <div style="font-weight:800; color:var(--text-primary);">${escapeHtml(u.name)}</div>
                  <div style="font-size:12px; color:var(--text-secondary); word-break:break-all;">${escapeHtml(u.email)}</div>
                  ${u.phone ? `<div style="font-size:11px; color:var(--text-secondary);">📞 ${escapeHtml(u.phone)}</div>` : ''}
                </div>
              </div>
            </td>
            <td data-label="Plan">
              <div>
                <div style="font-weight:800; color:var(--primary);">₹${planAmt} (${months} Mo)</div>
                <div style="font-size:11px; color:var(--text-secondary);">₹200 / Month Plan</div>
              </div>
            </td>
            <td data-label="Validity"><div>${validityBadge}</div></td>
            <td data-label="Payment"><div>${paymentDetailsCell}</div></td>
            <td data-label="Status"><div>${statusBadge}</div></td>
            <td class="actions-cell" data-label="Actions">
              <div class="action-group">
                ${isPendingPayment
                  ? `<button class="btn btn-success btn-sm" onclick="openPaymentDetailsModal(${u.id})">✅ Confirm</button>
                     <button class="btn btn-danger btn-sm" onclick="rejectUpiPayment(${u.id})">❌ Reject</button>`
                  : (isExpired
                    ? `<button class="btn btn-success btn-sm" onclick="openPaymentDetailsModal(${u.id})">💳 Verify / Reactivate</button>`
                    : `<button class="btn btn-outline btn-sm" onclick="openPaymentDetailsModal(${u.id})">💳 Payment Details</button>
                       <button class="btn btn-danger btn-sm" onclick="expireUserNow(${u.id}, '${escapeHtml(u.name)}')" title="Mark Plan Completed & Block Login">Expire / Block</button>`)
                }
                <button class="btn btn-outline btn-sm" style="color:var(--danger); border-color:#FECDD3; flex:0 0 auto;" onclick="deleteUser(${u.id}, '${escapeHtml(u.name)}')" title="Delete User">🗑️</button>
              </div>
            </td>
          </tr>
        `;
      }).join('');
    }

    async function handleCreateUser(e) {
      e.preventDefault();
      const name = document.getElementById('newUserName').value.trim();
      const email = document.getElementById('newUserEmail').value.trim();
      const phone = document.getElementById('newUserPhone').value.trim();
      const password = document.getElementById('newUserPassword').value.trim();
      const plan_months = parseInt(document.getElementById('newUserMonths').value || '1', 10);
      const subscription_start = document.getElementById('newUserStart').value;
      const subscription_end = document.getElementById('newUserEnd').value;

      const payload = { name, email, phone, password, plan_months, subscription_start, subscription_end };

      try {
        const res = await fetch(`${apiBaseUrl}/admin_api.php?action=add_user`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(payload)
        });
        const json = await res.json().catch(() => null);
        if (res.ok && json && json.status === 'success') {
          await upsertCloudRegistryUser({
            id: (json.data && json.data.id) ? json.data.id : Date.now(),
            name,
            email,
            phone,
            password,
            plan_name: (json.data && json.data.plan_name) ? json.data.plan_name : `Monthly Plan (₹200/mo)`,
            plan_amount: plan_months * 200,
            plan_months,
            subscription_start,
            subscription_end,
            is_active: 1,
            payment_status: 'VERIFIED'
          });
          showToast(`✅ ${json.message}`);
          document.getElementById('addUserForm').reset();
          document.getElementById('newUserPassword').value = 'password123';
          initDates();
          loadUsers();
          return;
        } else if (json && json.message) {
          alert(json.message);
          return;
        }
      } catch (_) {}

      // Fallback: Register directly on live MySQL server via auth.php + Cloud Registry
      const list = getLocalUsers();
      const newUser = {
        id: Date.now(),
        name,
        email,
        phone,
        password,
        plan_name: `Monthly Plan (₹200/mo)`,
        plan_amount: plan_months * 200,
        plan_months,
        subscription_start,
        subscription_end,
        is_active: 1
      };
      await upsertCloudRegistryUser(newUser);
      const existingIdx = list.findIndex(u => (u.email || '').toLowerCase() === email.toLowerCase());
      if (existingIdx !== -1) {
        list[existingIdx] = newUser;
      } else {
        list.unshift(newUser);
      }
      saveLocalUsers(list);
      await loadUsers();
      showToast(`✅ User "${name}" created on live server with ₹${plan_months * 200} plan!`);
      document.getElementById('addUserForm').reset();
      document.getElementById('newUserPassword').value = 'password123';
      initDates();
    }

    function openReactivateModal(userId, name) {
      document.getElementById('reactivateUserId').value = userId;
      document.getElementById('reactivateUserLabel').textContent = `Reactivate or extend ₹200/month subscription for "${name}"`;
      document.getElementById('reactivateModal').style.display = 'flex';
    }

    function closeReactivateModal() {
      document.getElementById('reactivateModal').style.display = 'none';
    }

    async function confirmReactivate() {
      const userId = parseInt(document.getElementById('reactivateUserId').value, 10);
      const months = parseInt(document.getElementById('reactivateMonths').value || '1', 10);
      closeReactivateModal();

      try {
        const res = await fetch(`${apiBaseUrl}/admin_api.php?action=reactivate`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ user_id: userId, plan_months: months })
        });
        const json = await res.json();
        if (json.status === 'success') {
          showToast(`✅ ${json.message}`);
          loadUsers();
          return;
        }
      } catch (_) {}

      // Cloud Registry + Local reactivation
      const list = allUsers.length ? allUsers : getLocalUsers();
      const idx = list.findIndex(u => u.id === userId);
      if (idx !== -1) {
        const today = new Date();
        const end = new Date();
        end.setMonth(end.getMonth() + months);
        list[idx].subscription_start = today.toISOString().split('T')[0];
        list[idx].subscription_end = end.toISOString().split('T')[0];
        list[idx].plan_months = months;
        list[idx].plan_amount = months * 200;
        list[idx].is_active = 1;
        list[idx].payment_status = 'VERIFIED';
        saveLocalUsers(list);
        await upsertCloudRegistryUser(list[idx]);
        await loadUsers();
        showToast(`✅ Reactivated for ${months} month(s) (₹${months * 200})!`);
      }
    }

    function openPaymentDetailsModal(userId) {
      const list = allUsers.length ? allUsers : getLocalUsers();
      const u = list.find(x => x.id === userId);
      if (!u) return;

      document.getElementById('verifyPaymentUserId').value = u.id;
      const pMonths = parseInt(u.payment_months || u.plan_months || 1, 10);
      document.getElementById('verifyPaymentMonths').value = String([1, 2, 3, 6, 12].includes(pMonths) ? pMonths : 1);

      const pDate = u.payment_date || u.subscription_start || '-';
      const pAmt = parseFloat(u.payment_amount || u.plan_amount || (pMonths * 200)).toFixed(0);
      const pApp = u.payment_app || 'UPI / Direct';
      const pUtr = u.payment_utr || 'Not submitted yet';
      const pSender = u.payment_sender || u.phone || '-';
      const pStatus = u.payment_status === 'PENDING_VERIFICATION'
        ? '⏳ Pending Admin Confirmation (Login Blocked)'
        : (u.payment_status === 'REJECTED'
          ? '❌ Rejected (Login Blocked)'
          : '✅ Confirmed & Active');

      document.getElementById('paymentDetailsCardBody').innerHTML = `
        <div class="payment-details-grid">
          <div style="color:var(--text-secondary); font-weight:600;">👤 User Name:</div>
          <div style="font-weight:800; color:var(--text-primary);">${escapeHtml(u.name)} (${escapeHtml(u.email)})</div>

          <div style="color:var(--text-secondary); font-weight:600;">📅 Payment Date:</div>
          <div style="font-weight:800; color:var(--text-primary);">${escapeHtml(pDate)}</div>

          <div style="color:var(--text-secondary); font-weight:600;">💰 Amount Paid:</div>
          <div style="font-weight:900; color:var(--success); font-size:15px;">₹${pAmt} (${pMonths} Month Plan)</div>

          <div style="color:var(--text-secondary); font-weight:600;">📱 UPI App:</div>
          <div style="font-weight:700; color:var(--text-primary);">${escapeHtml(pApp)}</div>

          <div style="color:var(--text-secondary); font-weight:600;">🧾 UTR / UPI Ref No:</div>
          <div><code style="background:#EDE9FE; color:var(--primary); padding:2px 8px; border-radius:6px; font-weight:800;">${escapeHtml(pUtr)}</code></div>

          <div style="color:var(--text-secondary); font-weight:600;">📞 Sender Phone/UPI:</div>
          <div style="font-weight:700; color:var(--text-primary);">${escapeHtml(pSender)}</div>

          <div style="color:var(--text-secondary); font-weight:600;">🏦 Paid To UPI ID:</div>
          <div style="font-weight:700; color:var(--primary);">${escapeHtml(thanvibizUpiConfig.upi_id)}</div>

          <div style="color:var(--text-secondary); font-weight:600;">📱 Official UPI Number:</div>
          <div style="font-weight:700; color:#16A34A;">${escapeHtml(thanvibizUpiConfig.upi_phone || '8438164916')}</div>

          <div style="color:var(--text-secondary); font-weight:600;">🔒 Payment Status:</div>
          <div style="font-weight:800;">${pStatus}</div>
        </div>
      `;

      document.getElementById('paymentDetailsModal').style.display = 'flex';
    }

    function closePaymentDetailsModal() {
      document.getElementById('paymentDetailsModal').style.display = 'none';
    }

    async function confirmFromPaymentModal() {
      const userId = parseInt(document.getElementById('verifyPaymentUserId').value, 10);
      const selectedMonths = parseInt(document.getElementById('verifyPaymentMonths').value || '1', 10);
      closePaymentDetailsModal();

      const list = allUsers.length ? allUsers : getLocalUsers();
      const idx = list.findIndex(u => u.id === userId);
      if (idx === -1) return;

      const u = list[idx];
      const amt = (selectedMonths * 200).toFixed(0);
      const today = new Date();
      const end = new Date();
      end.setMonth(end.getMonth() + selectedMonths);

      list[idx].subscription_start = today.toISOString().split('T')[0];
      list[idx].subscription_end = end.toISOString().split('T')[0];
      list[idx].plan_months = selectedMonths;
      list[idx].plan_amount = parseFloat(amt);
      list[idx].payment_months = selectedMonths;
      list[idx].payment_amount = parseFloat(amt);
      if (!list[idx].payment_date) {
        list[idx].payment_date = today.toISOString().slice(0, 16).replace('T', ' ');
      }
      list[idx].is_active = 1;
      list[idx].payment_status = 'VERIFIED';

      saveLocalUsers(list);
      await upsertCloudRegistryUser(list[idx]);
      await loadUsers();
      showToast(`✅ Payment of ₹${amt} confirmed! Login is now active for "${u.name}".`);
    }

    async function rejectFromPaymentModal() {
      const userId = parseInt(document.getElementById('verifyPaymentUserId').value, 10);
      closePaymentDetailsModal();
      await rejectUpiPayment(userId);
    }

    async function confirmUpiPayment(userId) {
      const list = allUsers.length ? allUsers : getLocalUsers();
      const idx = list.findIndex(u => u.id === userId);
      if (idx === -1) return;

      const u = list[idx];
      const months = parseInt(u.payment_months || 1, 10);
      const amt = parseFloat(u.payment_amount || (months * 200)).toFixed(0);

      if (!confirm(`Confirm that ₹${amt} UPI payment (UTR: ${u.payment_utr || '-'}) from "${u.name}" has been received?\n\nThis will activate their subscription for ${months} month(s) and unlock app login.`)) {
        return;
      }

      const today = new Date();
      const end = new Date();
      end.setMonth(end.getMonth() + months);

      list[idx].subscription_start = today.toISOString().split('T')[0];
      list[idx].subscription_end = end.toISOString().split('T')[0];
      list[idx].plan_months = months;
      list[idx].plan_amount = parseFloat(amt);
      list[idx].is_active = 1;
      list[idx].payment_status = 'VERIFIED';

      saveLocalUsers(list);
      await upsertCloudRegistryUser(list[idx]);
      await loadUsers();
      showToast(`✅ Payment of ₹${amt} confirmed! Login is now active for "${u.name}".`);
    }

    async function rejectUpiPayment(userId) {
      const list = allUsers.length ? allUsers : getLocalUsers();
      const idx = list.findIndex(u => u.id === userId);
      if (idx === -1) return;

      const u = list[idx];
      if (!confirm(`Reject UPI payment (UTR: ${u.payment_utr || '-'}) for "${u.name}"?\n\nLogin will remain blocked.`)) {
        return;
      }

      list[idx].is_active = 0;
      list[idx].payment_status = 'REJECTED';
      saveLocalUsers(list);
      await upsertCloudRegistryUser(list[idx]);
      await loadUsers();
      showToast(`❌ Payment rejected for "${u.name}". Login remains blocked.`);
    }

    // Permanent and Locked Thanvi Technologies Official Details
    const DEFAULT_UPI_ID = 'thanvitechnologies7@okhdfcbank';
    const DEFAULT_MERCHANT_NAME = 'Thanvi Technologies';
    const DEFAULT_UPI_PHONE = '8438164916';

    localStorage.setItem('thanvibiz_upi_id', DEFAULT_UPI_ID);
    localStorage.setItem('thanvibiz_merchant_name', DEFAULT_MERCHANT_NAME);
    localStorage.setItem('thanvibiz_upi_phone', DEFAULT_UPI_PHONE);

    let thanvibizUpiConfig = {
      upi_id: DEFAULT_UPI_ID,
      merchant_name: DEFAULT_MERCHANT_NAME,
      upi_phone: DEFAULT_UPI_PHONE
    };

    async function loadUpiConfig() {
      // Strictly maintain locked Thanvi Technologies UPI details
      const btn = document.getElementById('upiNavBtn');
      if (btn) btn.textContent = `🏦 Thanvi UPI: ${DEFAULT_UPI_ID} (${DEFAULT_UPI_PHONE})`;
    }

    function openUpiConfigModal() {
      document.getElementById('thanvibizUpiIdInput').value = thanvibizUpiConfig.upi_id;
      document.getElementById('thanvibizMerchantInput').value = thanvibizUpiConfig.merchant_name;
      document.getElementById('thanvibizUpiPhoneInput').value = thanvibizUpiConfig.upi_phone || DEFAULT_UPI_PHONE;
      document.getElementById('upiConfigModal').style.display = 'flex';
    }

    function closeUpiConfigModal() {
      document.getElementById('upiConfigModal').style.display = 'none';
    }

    async function saveUpiConfig() {
      const upi_id = document.getElementById('thanvibizUpiIdInput').value.trim() || DEFAULT_UPI_ID;
      const merchant_name = document.getElementById('thanvibizMerchantInput').value.trim() || DEFAULT_MERCHANT_NAME;
      const upi_phone = document.getElementById('thanvibizUpiPhoneInput').value.trim() || DEFAULT_UPI_PHONE;
      thanvibizUpiConfig.upi_id = upi_id;
      thanvibizUpiConfig.merchant_name = merchant_name;
      thanvibizUpiConfig.upi_phone = upi_phone;
      localStorage.setItem('thanvibiz_upi_id', upi_id);
      localStorage.setItem('thanvibiz_merchant_name', merchant_name);
      localStorage.setItem('thanvibiz_upi_phone', upi_phone);
      closeUpiConfigModal();

      const catId = await getValidCategoryId(1);
      const payload = {
        id: thanvibizUpiConfig._rowId,
        category_id: catId,
        title: 'SUB_CONFIG:UPI',
        amount: 0.01,
        expense_date: '2000-01-01',
        payment_method: 'UPI_CONFIG',
        notes: JSON.stringify({ upi_id, merchant_name, upi_phone })
      };

      try {
        if (thanvibizUpiConfig._rowId) {
          await fetch(`${apiBaseUrl}/expenses.php?user_id=1`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
          });
        } else {
          await fetch(`${apiBaseUrl}/expenses.php?user_id=1`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
          });
        }
      } catch (_) {}
      await loadUpiConfig();
      showToast(`✅ Thanvibiz UPI ID updated to: ${upi_id}`);
    }

    async function expireUserNow(userId, name) {
      if (!confirm(`Mark "${name}" subscription plan as completed/expired?\n\nThey will NOT be able to log in until you click Reactivate.`)) return;

      try {
        const res = await fetch(`${apiBaseUrl}/admin_api.php?action=expire_now`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ user_id: userId })
        });
        if (res.ok) {
          const json = await res.json();
          if (json.status === 'success') {
            showToast(`⛔ ${json.message}`);
            loadUsers();
            return;
          }
        }
      } catch (_) {}

      // Cloud Registry + Local expire
      const list = allUsers.length ? allUsers : getLocalUsers();
      const idx = list.findIndex(u => u.id === userId);
      if (idx !== -1) {
        const yesterday = new Date(Date.now() - 86400000).toISOString().split('T')[0];
        list[idx].subscription_end = yesterday;
        list[idx].is_active = 0;
        saveLocalUsers(list);
        await upsertCloudRegistryUser(list[idx]);
        await loadUsers();
        showToast(`⛔ Plan marked completed for "${name}". Login is now blocked.`);
      }
    }

    async function deleteUser(userId, name) {
      if (!confirm(`Are you sure you want to delete user "${name}"?`)) return;

      try {
        const res = await fetch(`${apiBaseUrl}/admin_api.php?action=delete_user`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ user_id: userId })
        });
        if (res.ok) {
          const json = await res.json();
          if (json.status === 'success') {
            showToast(`🗑️ User "${name}" deleted.`);
            loadUsers();
            return;
          }
        }
      } catch (_) {}

      const target = allUsers.find(u => u.id === userId);
      if (target && target._expenseRowId) {
        const regUid = await getCloudRegistryUserId();
        if (regUid) {
          try {
            await fetch(`${apiBaseUrl}/expenses.php?id=${target._expenseRowId}&user_id=${regUid}`, { method: 'DELETE' });
          } catch (_) {}
        }
      }
      const list = getLocalUsers().filter(u => u.id !== userId);
      saveLocalUsers(list);
      allUsers = list;
      updateStats();
      renderUsersTable();
      showToast(`🗑️ User "${name}" removed.`);
    }

    function openApiConfigModal() {
      document.getElementById('apiBaseUrlInput').value = apiBaseUrl;
      document.getElementById('apiConfigModal').style.display = 'flex';
    }

    function closeApiConfigModal() {
      document.getElementById('apiConfigModal').style.display = 'none';
    }

    function saveApiBaseUrl() {
      const val = document.getElementById('apiBaseUrlInput').value.trim().replace(/\/$/, '');
      if (val) {
        apiBaseUrl = val;
        localStorage.setItem('thanvibiz_admin_api_url', apiBaseUrl);
        closeApiConfigModal();
        showToast(`Connected to ${apiBaseUrl}`);
        loadUsers();
      }
    }

    function escapeHtml(str) {
      return String(str || '').replace(/[&<>"']/g, s => ({
        '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
      }[s]));
    }

    // Initialize
    initDates();
    if (sessionStorage.getItem('thanvibiz_admin_logged_in') === '1') {
      document.getElementById('loginScreen').style.display = 'none';
      loadUsers();
    }
  </script>
</body>
</html>
