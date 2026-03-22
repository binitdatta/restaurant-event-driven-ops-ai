/* GlobalBite AI Intelligence — Frontend JS */

document.addEventListener('DOMContentLoaded', () => {
    // Highlight active nav pill based on current path
    const path = window.location.pathname;
    document.querySelectorAll('.nav-pill').forEach(link => {
        const href = link.getAttribute('href');
        if (href && path === href) {
            link.classList.add('active');
        }
    });
});
