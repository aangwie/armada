import './bootstrap';
import DataTable from 'datatables.net-dt';
import Swal from 'sweetalert2';

const sweetAlertOptions = {
    confirmButtonColor: '#0f766e',
    cancelButtonColor: '#64748b',
    reverseButtons: true,
};

const flashStatus = document.body.dataset.flashStatus;
if (flashStatus) {
    Swal.fire({
        ...sweetAlertOptions,
        toast: true,
        position: 'top-end',
        icon: 'success',
        title: flashStatus,
        showConfirmButton: false,
        timer: 3500,
        timerProgressBar: true,
    });
}

const flashError = document.body.dataset.flashError;
if (flashError) {
    Swal.fire({
        ...sweetAlertOptions,
        icon: 'error',
        title: 'Terjadi kesalahan',
        text: flashError,
        confirmButtonText: 'Mengerti',
    });
}

const loginForm = document.querySelector('form[data-login-error]');
if (loginForm?.dataset.loginError) {
    Swal.fire({
        ...sweetAlertOptions,
        icon: 'error',
        title: 'Gagal masuk',
        text: loginForm.dataset.loginError,
        confirmButtonText: 'Coba lagi',
    });
}

document.querySelectorAll('form[data-confirm]').forEach((form) => {
    form.addEventListener('submit', (event) => {
        if (form.dataset.submitting === 'true') return;
        event.preventDefault();
        Swal.fire({
            ...sweetAlertOptions,
            icon: 'warning',
            title: form.dataset.confirmTitle || 'Konfirmasi',
            text: form.dataset.confirm,
            showCancelButton: true,
            confirmButtonText: form.dataset.confirmButton || 'Ya, lanjutkan',
            cancelButtonText: 'Batal',
        }).then((result) => {
            if (result.isConfirmed) {
                form.dataset.submitting = 'true';
                form.requestSubmit();
            }
        });
    });
});

const passwordToggle = document.querySelector('#password-toggle');
if (passwordToggle) {
    const password = document.getElementById('password');
    const showIcon = passwordToggle.querySelector('[data-icon="show"]');
    const hideIcon = passwordToggle.querySelector('[data-icon="hide"]');
    passwordToggle.hidden = false;
    passwordToggle.addEventListener('click', () => {
        const show = password.type === 'password';
        password.type = show ? 'text' : 'password';
        showIcon.classList.toggle('hidden', show);
        hideIcon.classList.toggle('hidden', !show);
        passwordToggle.setAttribute('aria-label', show ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi');
        passwordToggle.setAttribute('aria-pressed', String(show));
    });
}

const sidebar = document.getElementById('sidebar');
const sidebarBackdrop = document.getElementById('sidebar-backdrop');
const sidebarOpen = document.getElementById('sidebar-open');
const sidebarClose = document.getElementById('sidebar-close');

if (sidebar && sidebarBackdrop) {
    const setSidebar = (open) => {
        sidebar.classList.toggle('-translate-x-full', !open);
        sidebarBackdrop.classList.toggle('hidden', !open);
        sidebarOpen?.setAttribute('aria-expanded', String(open));
    };
    sidebarOpen?.addEventListener('click', () => setSidebar(true));
    sidebarClose?.addEventListener('click', () => setSidebar(false));
    sidebarBackdrop.addEventListener('click', () => setSidebar(false));
}

if (document.querySelector('#inventaris')) {
    new DataTable('#inventaris', {
        order: [],
        columnDefs: [{ targets: -1, orderable: false, searchable: false }],
        language: {
            search: 'Cari kendaraan:',
            lengthMenu: 'Tampilkan _MENU_ kendaraan',
            info: '_START_–_END_ dari _TOTAL_ kendaraan',
            infoEmpty: '0 kendaraan',
            infoFiltered: '(dari _MAX_ kendaraan)',
            emptyTable: 'Belum ada kendaraan terdaftar.',
            zeroRecords: 'Tidak ada kendaraan yang cocok.',
            aria: { paginate: { first: 'Pertama', last: 'Terakhir', next: 'Berikutnya', previous: 'Sebelumnya' } },
        },
    });
}
