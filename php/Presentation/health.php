<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');

try {
    require_once dirname(__DIR__, 2) . '/config/config.php';

    $stmt = $pdo->query('SELECT DATABASE() AS db');
    $row = $stmt->fetch();

    echo json_encode([
        'status' => 'ok',
        'app' => 'Pedidos Che',
        'database' => $row['db'] ?? null,
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Error de conexión con la base de datos. Verificá .env e importá bdd/init.sql.',
    ], JSON_UNESCAPED_UNICODE);
}
