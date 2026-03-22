/* GlobalBite Ops Platform — Frontend JS */

document.addEventListener('DOMContentLoaded', () => {

    // ── Auto-dismiss alerts ────────────────────────────────────
    document.querySelectorAll('.alert-auto-dismiss').forEach(el => {
        setTimeout(() => el.classList.add('fade'), 3000);
        setTimeout(() => el.remove(), 3400);
    });

    // ── Active nav highlighting ───────────────────────────────
    const path = window.location.pathname;
    document.querySelectorAll('.nav-pill[href]').forEach(link => {
        if (link.getAttribute('href') !== '/' && path.startsWith(link.getAttribute('href'))) {
            link.classList.add('active');
        }
    });

    // ── SLA bar animation ─────────────────────────────────────
    document.querySelectorAll('.sla-fill').forEach(bar => {
        const width = bar.style.width;
        bar.style.width = '0%';
        setTimeout(() => { bar.style.width = width; }, 200);
    });

    // ── Table row click to expand (future) ───────────────────
    document.querySelectorAll('.gb-table tbody tr').forEach(row => {
        row.style.cursor = 'default';
    });

    // ── API Quick-test form (if present) ─────────────────────
    const testForm = document.getElementById('apiTestForm');
    if (testForm) {
        testForm.addEventListener('submit', async (e) => {
            e.preventDefault();
            const endpoint = document.getElementById('apiEndpoint').value;
            const payload  = document.getElementById('apiPayload').value;
            const resultEl = document.getElementById('apiResult');
            resultEl.textContent = 'Sending…';
            try {
                const res = await fetch(endpoint, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: payload
                });
                const json = await res.json();
                resultEl.textContent = JSON.stringify(json, null, 2);
            } catch (err) {
                resultEl.textContent = 'Error: ' + err.message;
            }
        });
    }
});
