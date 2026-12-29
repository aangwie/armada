import './bootstrap';
import DataTable from 'datatables.net-dt';

const passwordToggle = document.querySelector('#password-toggle');
if (passwordToggle) {
    const password = document.getElementById('password');
    passwordToggle.hidden = false;
    passwordToggle.addEventListener('click', () => {
        const show = password.type === 'password';
        password.type = show ? 'text' : 'password';
        passwordToggle.textContent = show ? 'Sembunyikan' : 'Tampilkan';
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
