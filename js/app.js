document.addEventListener('DOMContentLoaded', () => {
    const btnHealth = document.getElementById('btn-health');
    const resultEl = document.getElementById('health-result');

    if (!btnHealth || !resultEl) {
        return;
    }

    btnHealth.addEventListener('click', async () => {
        resultEl.textContent = 'Verificando conexión...';

        try {
            const response = await fetch('../php/Presentation/health.php');
            const data = await response.json();

            if (response.ok && data.status === 'ok') {
                resultEl.textContent = `Conexión exitosa (${data.database})`;
            } else {
                resultEl.textContent = data.message || 'Error al verificar el servidor.';
            }
        } catch (error) {
            resultEl.textContent = 'No se pudo conectar con el backend PHP.';
        }
    });
});
