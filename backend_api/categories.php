<?php
require_once 'db.php';

$method = $_SERVER['REQUEST_METHOD'];
$userId = intval($_GET['user_id'] ?? 1);

if ($method === 'GET') {
    // Return system categories (user_id IS NULL) + user specific categories
    $stmt = $pdo->prepare("SELECT * FROM categories WHERE user_id IS NULL OR user_id = ? ORDER BY id ASC");
    $stmt->execute([$userId]);
    $categories = $stmt->fetchAll();
    sendResponse(true, $categories, 'Categories retrieved');
}

if ($method === 'POST') {
    $input = getJsonInput();
    $name = trim($input['name'] ?? '');
    $icon = trim($input['icon'] ?? 'category');
    $color = trim($input['color'] ?? '#2196F3');
    $type = trim($input['type'] ?? 'expense');
    $budget = floatval($input['budget_limit'] ?? 0.00);

    if (empty($name)) {
        sendResponse(false, [], 'Category name is required', 400);
    }

    $stmt = $pdo->prepare("INSERT INTO categories (user_id, name, icon, color, type, budget_limit) VALUES (?, ?, ?, ?, ?, ?)");
    $stmt->execute([$userId, $name, $icon, $color, $type, $budget]);
    $catId = $pdo->lastInsertId();

    $stmt = $pdo->prepare("SELECT * FROM categories WHERE id = ?");
    $stmt->execute([$catId]);
    sendResponse(true, $stmt->fetch(), 'Category created successfully', 201);
}

if ($method === 'PUT') {
    $input = getJsonInput();
    $id = intval($input['id'] ?? 0);
    $name = trim($input['name'] ?? '');
    $icon = trim($input['icon'] ?? 'category');
    $color = trim($input['color'] ?? '#2196F3');
    $budget = floatval($input['budget_limit'] ?? 0.00);

    if ($id <= 0 || empty($name)) {
        sendResponse(false, [], 'Valid Category ID and name are required', 400);
    }

    $stmt = $pdo->prepare("UPDATE categories SET name = ?, icon = ?, color = ?, budget_limit = ? WHERE id = ?");
    $stmt->execute([$name, $icon, $color, $budget, $id]);

    $stmt = $pdo->prepare("SELECT * FROM categories WHERE id = ?");
    $stmt->execute([$id]);
    sendResponse(true, $stmt->fetch(), 'Category updated successfully');
}

if ($method === 'DELETE') {
    $id = intval($_GET['id'] ?? 0);
    if ($id <= 0) {
        sendResponse(false, [], 'Valid Category ID is required', 400);
    }

    // Check if expense exists with this category
    $chk = $pdo->prepare("SELECT COUNT(*) FROM expenses WHERE category_id = ?");
    $chk->execute([$id]);
    if ($chk->fetchColumn() > 0) {
        sendResponse(false, [], 'Cannot delete category with associated expenses', 409);
    }

    $stmt = $pdo->prepare("DELETE FROM categories WHERE id = ?");
    $stmt->execute([$id]);
    sendResponse(true, ['id' => $id], 'Category deleted successfully');
}
