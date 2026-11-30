/**
 * CareSync Modern UI/UX Interactive Enhancements
 */
document.addEventListener('DOMContentLoaded', function () {
    // 1. Mobile Sidebar Toggle
    const sidebarToggle = document.getElementById('sidebarToggle');
    const sidebar = document.querySelector('.sidebar');
    const overlay = document.getElementById('sidebarOverlay');

    if (sidebarToggle && sidebar && overlay) {
        sidebarToggle.addEventListener('click', function () {
            sidebar.classList.toggle('show');
            overlay.classList.toggle('show');
        });

        overlay.addEventListener('click', function () {
            sidebar.classList.remove('show');
            overlay.classList.remove('show');
        });
    }

    // 2. Password Visibility Toggle
    document.querySelectorAll('.toggle-password').forEach(function (button) {
        button.addEventListener('click', function () {
            const targetId = this.getAttribute('data-target');
            const input = document.getElementById(targetId);
            const icon = this.querySelector('i');

            if (input) {
                if (input.type === 'password') {
                    input.type = 'text';
                    if (icon) {
                        icon.classList.remove('bi-eye');
                        icon.classList.add('bi-eye-slash');
                    }
                } else {
                    input.type = 'password';
                    if (icon) {
                        icon.classList.remove('bi-eye-slash');
                        icon.classList.add('bi-eye');
                    }
                }
            }
        });
    });

    // 3. Quick Table Live Filter (Search within table rows)
    function setupSearchFilter(inputElement) {
        if (!inputElement) return;
        inputElement.addEventListener('input', function () {
            const query = this.value.toLowerCase().trim();
            const rows = document.querySelectorAll('.table-custom tbody tr, .table tbody tr');

            rows.forEach(function (row) {
                const text = row.innerText.toLowerCase();
                row.style.display = text.includes(query) ? '' : 'none';
            });
        });
    }

    const tableSearch = document.getElementById('tableSearch');
    setupSearchFilter(tableSearch);

    const globalHeaderSearch = document.getElementById('globalHeaderSearch');
    setupSearchFilter(globalHeaderSearch);

    // Command-K Shortcut for Header Search
    document.addEventListener('keydown', function (e) {
        if ((e.metaKey || e.ctrlKey) && e.key === 'k') {
            e.preventDefault();
            if (globalHeaderSearch) {
                globalHeaderSearch.focus();
                globalHeaderSearch.select();
            } else if (tableSearch) {
                tableSearch.focus();
                tableSearch.select();
            }
        }
    });

    // 4. Dark Mode / Light Mode Interactive Toggle
    function initThemeToggle() {
        const toggleButtons = document.querySelectorAll('.theme-toggle');
        const html = document.documentElement;

        toggleButtons.forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                e.preventDefault();
                const currentTheme = html.getAttribute('data-theme') || 'light';
                const nextTheme = currentTheme === 'dark' ? 'light' : 'dark';

                html.setAttribute('data-theme', nextTheme);
                try {
                    localStorage.setItem('caresync_theme', nextTheme);
                } catch (err) {}
            });
        });
    }

    initThemeToggle();
});
