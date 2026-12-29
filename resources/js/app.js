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

const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content || '';
const systemButtons = Array.from(document.querySelectorAll('[data-system-action]'));
const terminalPanel = document.querySelector('[data-terminal-panel]');
const terminalOutput = document.getElementById('terminal-output');
const terminalClear = document.querySelector('[data-terminal-clear]');

const setSystemBusy = (busy) => {
    systemButtons.forEach((button) => {
        button.disabled = busy;
    });
};

const appendTerminal = (text) => {
    if (!terminalOutput) return;
    terminalPanel?.removeAttribute('hidden');
    const stamp = new Date().toLocaleTimeString('id-ID', { hour12: false });
    terminalOutput.textContent += `\n[${stamp}] ${text}\n`;
    terminalOutput.scrollTop = terminalOutput.scrollHeight;
};

const formatResultLog = (data) => {
    const lines = [];
    if (data?.message) lines.push(data.message);
    if (data?.output) lines.push('', data.output);
    return lines.join('\n');
};

const runSystemAction = async (button, url, method) => {
    setSystemBusy(true);
    if (button.dataset.terminal === '1') {
        appendTerminal(`$ ${method} ${url} ... menunggu output`);
    }
    try {
        const response = await fetch(url, {
            method,
            headers: {
                Accept: 'application/json',
                'X-Requested-With': 'XMLHttpRequest',
                'X-CSRF-TOKEN': csrfToken,
            },
            credentials: 'same-origin',
        });
        const data = await response.json().catch(() => ({
            ok: false,
            message: `Respons server tidak dapat dibaca (HTTP ${response.status}).`,
            output: '',
        }));

        const ok = response.ok && data.ok !== false;
        if (button.dataset.terminal === '1') {
            appendTerminal(formatResultLog(data));
        }
        await Swal.fire({
            ...sweetAlertOptions,
            icon: ok ? 'success' : 'error',
            title: ok ? 'Berhasil' : 'Gagal',
            text: data.message || (ok ? 'Aksi selesai.' : 'Aksi gagal dijalankan.'),
            confirmButtonText: 'OK',
        });
        if (ok && button.dataset.reload === '1') {
            window.location.reload();
        }
        return ok;
    } catch (error) {
        appendTerminal(`Gagal menghubungi server: ${error.message}`);
        await Swal.fire({
            ...sweetAlertOptions,
            icon: 'error',
            title: 'Gagal',
            text: 'Tidak dapat menghubungi server.',
            confirmButtonText: 'OK',
        });
        return false;
    } finally {
        setSystemBusy(false);
    }
};

systemButtons.forEach((button) => {
    button.addEventListener('click', async () => {
        const url = button.dataset.systemAction;
        const method = button.dataset.method || 'POST';
        if (button.dataset.confirm) {
            const result = await Swal.fire({
                ...sweetAlertOptions,
                icon: 'warning',
                title: button.dataset.title || 'Konfirmasi',
                text: button.dataset.confirm,
                showCancelButton: true,
                confirmButtonText: button.dataset.button || 'Ya, lanjutkan',
                cancelButtonText: 'Batal',
            });
            if (!result.isConfirmed) return;
        }
        await runSystemAction(button, url, method);
    });
});

terminalClear?.addEventListener('click', () => {
    if (terminalOutput) terminalOutput.textContent = '';
});

const faviconForm = document.getElementById('favicon-form');
if (faviconForm) {
    faviconForm.addEventListener('submit', async (event) => {
        event.preventDefault();
        const input = document.getElementById('favicon-input');
        if (!input?.files?.length) {
            await Swal.fire({
                ...sweetAlertOptions,
                icon: 'warning',
                title: 'File belum dipilih',
                text: 'Pilih file favicon terlebih dahulu.',
                confirmButtonText: 'OK',
            });
            return;
        }
        const formData = new FormData();
        formData.append('favicon', input.files[0]);
        const buttons = faviconForm.querySelectorAll('button');
        buttons.forEach((b) => { b.disabled = true; });
        try {
            const response = await fetch(faviconForm.dataset.uploadUrl, {
                method: 'POST',
                headers: {
                    Accept: 'application/json',
                    'X-Requested-With': 'XMLHttpRequest',
                    'X-CSRF-TOKEN': csrfToken,
                },
                credentials: 'same-origin',
                body: formData,
            });
            const data = await response.json().catch(() => ({
                ok: false,
                message: `Respons server tidak dapat dibaca (HTTP ${response.status}).`,
            }));
            const ok = response.ok && data.ok !== false;
            await Swal.fire({
                ...sweetAlertOptions,
                icon: ok ? 'success' : 'error',
                title: ok ? 'Berhasil' : 'Gagal',
                text: data.message || (ok ? 'Favicon tersimpan.' : 'Favicon gagal disimpan.'),
                confirmButtonText: 'OK',
            });
            if (ok) window.location.reload();
        } catch (error) {
            await Swal.fire({
                ...sweetAlertOptions,
                icon: 'error',
                title: 'Gagal',
                text: 'Tidak dapat menghubungi server.',
                confirmButtonText: 'OK',
            });
        } finally {
            buttons.forEach((b) => { b.disabled = false; });
        }
    });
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
