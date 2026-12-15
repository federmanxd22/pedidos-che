<?php
declare(strict_types=1);

/**
 * Carga variables de entorno desde un archivo .env en la raíz del proyecto.
 */
function loadEnvFile(string $envPath): array
{
    if (!is_file($envPath)) {
        throw new RuntimeException('No se encontró el archivo .env. Copiá .env.example como .env.');
    }

    $vars = [];
    $lines = file($envPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if ($lines === false) {
        throw new RuntimeException('No se pudo leer el archivo .env.');
    }

    foreach ($lines as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || str_starts_with($trimmed, '#')) {
            continue;
        }

        $separatorPos = strpos($trimmed, '=');
        if ($separatorPos === false) {
            continue;
        }

        $key = trim(substr($trimmed, 0, $separatorPos));
        $value = trim(substr($trimmed, $separatorPos + 1));
        $value = trim($value, "\"'");

        if ($key !== '') {
            $vars[$key] = $value;
        }
    }

    return $vars;
}

$env = loadEnvFile(dirname(__DIR__) . DIRECTORY_SEPARATOR . '.env');

$requiredKeys = ['DB_HOST', 'DB_NAME', 'DB_USER', 'DB_PASS'];
foreach ($requiredKeys as $key) {
    if (!array_key_exists($key, $env) || $env[$key] === '') {
        throw new RuntimeException("Falta la variable obligatoria {$key} en el archivo .env.");
    }
}

$host = $env['DB_HOST'];
$database = $env['DB_NAME'];
$username = $env['DB_USER'];
$password = $env['DB_PASS'];
$charset = $env['DB_CHARSET'] ?? 'utf8mb4';

$dsn = "mysql:host={$host};dbname={$database};charset={$charset}";
$options = [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES => false,
];

$pdo = new PDO($dsn, $username, $password, $options);
