# Fase 01 — Initial Role-Permission Matrix

Status: **Pilot decision adopted — bukan authority organisasi production**

Nama pemegang role individual belum diperlukan untuk pilot. Matrix ini menetapkan role-level behavior berdasarkan `D-0128`. Permission sensitif wajib diperiksa di server; tanda pada matrix tidak menggantikan authorization check.

Legenda:

- `✓` kandidat boleh menjalankan aksi;
- `✓*` boleh menjalankan aksi hanya pada record yang dikembalikan untuk koreksi dan belum diverifikasi;
- `R` kandidat reviewer/read-only;
- `R*` read-only terbatas pada metadata teknis/security, bukan payload finansial atau isi dokumen;
- `—` tidak diberikan;
- `TBD` belum ditetapkan untuk perluasan production atau delegation individual.

## 1. Matrix awal

| Capability | Staff | Finance Admin | Supervisor | System Administrator | Status/owner validasi |
| --- | --- | --- | --- | --- | --- |
| Melihat dashboard/report yang diizinkan | ✓ | ✓ | ✓ | — | Finance owner; SysAdmin tidak mendapat akses finansial default |
| Melihat budget code/dimension aktif | ✓ | ✓ | ✓ | — | Finance owner |
| Mengajukan realization/entry draft | ✓ | ✓ | R | — | Workflow dan field wajib masih perlu divalidasi |
| Mengubah draft milik sendiri sebelum submit | ✓ | ✓ | R | — | Finance owner |
| Mengubah entry yang sudah submitted | — | ✓* | R | — | Hanya record returned/rejected yang belum diverifikasi |
| Verify realization | — | R | ✓ | — | Supervisor menjadi verifier pilot |
| Menolak/meminta koreksi entry | — | R | ✓ | — | Supervisor approve/reject; Finance Admin menyiapkan |
| Membuat/mengubah commitment | — | ✓ | R | — | Finance Admin prepare; Supervisor review |
| Fulfill/release commitment | — | R | ✓ | — | Wajib link ke realization dan audit |
| Upload evidence/dokumen privat | ✓ | ✓ | R | — | Pilot upload diizinkan; klasifikasi/retention production tetap Q-016/Q-011 |
| Import ke staging | — | ✓ | R | — | Provisional operational proposal |
| Commit import ke domain authoritative | — | R | ✓ | — | Supervisor approve commit pilot |
| Menjalankan reconciliation | — | ✓ | R | — | Pilot exact-match rule via `D-0126`; variance menjadi exception |
| Menyetujui exception reconciliation | — | R | ✓ | — | Supervisor approve exception |
| Mengunci fiscal year | — | R | ✓ | — | Supervisor lock dengan audit |
| Membuka kembali fiscal year | — | R | ✓ | — | Supervisor reopen dengan alasan/audit |
| Mengajukan correction periode terkunci | ✓ | ✓ | R | — | Tidak sama dengan approve/apply correction |
| Approve/apply correction periode terkunci | — | R | ✓ | — | Supervisor approve/apply dengan audit |
| Melihat audit trail finansial | R | R | ✓ | R* | SysAdmin hanya metadata/security audit; akses payload memakai break-glass ter-audit |
| Mengelola user, role, session, dan emergency access | — | — | — | ✓ | Q-013; server-side only |
| Mengubah permission policy/system configuration | — | — | R | ✓ | SysAdmin + domain review bila berdampak Finance |

## 2. Separation-of-duties minimum

Hal berikut tidak boleh dilakukan oleh satu sesi/aktor tanpa kontrol tambahan:

1. membuat atau mengubah data sensitif lalu memverifikasi data yang sama;
2. mengimpor source lalu menyetujui exception reconciliation tanpa reviewer;
3. mengunci atau membuka fiscal year tanpa kewenangan Finance/Supervisor;
4. menerapkan correction pada periode terkunci tanpa alasan, approval, dan audit trail;
5. mengelola permission lalu menggunakan permission tersebut untuk menyetujui transaksi sendiri.

Jika pilot belum memiliki personel terpisah, exception harus dicatat sebagai pilot decision dengan scope, reviewer, expiry/review date, dan audit trail. Exception tidak menjadi authority production.

Akses `R*` tidak memberi akses rutin ke nominal, dokumen privat, atau data Finance. Break-glass untuk incident response harus memiliki case ID, alasan, scope, expiry, reviewer, dan audit event.

## 3. Remaining production/operational follow-up

- siapa pemegang role dan delegate-nya;
- provisioning, deprovisioning, MFA/session, dan emergency access;
- klasifikasi data serta akses dokumen privat.
- nama individual, delegate, dan expiry delegation;
- formal production appointment dan escalation path.

Matrix ini dapat dipakai sebagai permission seed/configuration pilot setelah server-side authorization test tersedia. Ia tetap bukan policy organisasi production.
