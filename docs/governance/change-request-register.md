# Change Request Register

Status: **Active pilot — formal approval tidak diperlukan**

Dokumen ini menjadi register perubahan requirement, scope, governance, atau keputusan proyek. Percakapan informal, commit kode, atau perubahan dokumen tanpa entry tidak dianggap sebagai pilot decision yang tercatat.

## 1. Status workflow

```text
Proposed -> Impact Review -> Awaiting Decision -> Accepted/Rejected
Accepted -> Implemented -> Verified -> Closed
```

Perubahan `Rejected`, `Superseded`, atau `Withdrawn` tetap dipertahankan untuk audit.

## 2. Pilot decision rules

| Jenis perubahan | Decision owner/reviewer |
| --- | --- |
| Scope atau prioritas pilot | Pilot implementation owner/project team |
| Definisi/aturan data finansial pilot | Pilot implementation owner; label configurable/non-authoritative |
| Authorization, fiscal-year lock, correction, atau audit | Pilot decision owner + reviewer domain bila tersedia |
| Security, hosting, environment, atau operasi production | Technical/operations reviewer bila tersedia; tetap non-production jika belum direview |
| Perubahan yang lintas kategori | Catat seluruh reviewer domain yang tersedia |

Formal approver tidak diperlukan untuk pilot. Jika perubahan menyentuh production resmi atau authority organisasi, tandai sebagai deferred dan buat decision record untuk perluasan scope.

## 3. Register

| CR ID | Tanggal/iteration | Pengusul | Baseline terdampak | Ringkasan | Dampak | Decision owner | Status | Decision ID |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| — | — | — | — | Belum ada change request | — | — | No active CR | — |

## 4. Prosedur

1. Pengusul membuat CR dan menyebutkan baseline/requirement yang terdampak.
2. Lead engineer atau reviewer terkait melakukan impact review terhadap scope, jadwal, data, security, operasi, dan test.
3. Pilot decision owner memutuskan perubahan pilot; reviewer Finance, Product, atau System Administrator dicatat bila tersedia.
4. Keputusan disimpan dengan tanggal/iteration, decision owner, versi baseline, dan `Decision ID`.
5. Implementasi baru dimulai setelah status `Accepted` oleh pilot decision owner.
6. Setelah implementasi, evidence test dan dokumentasi diperbarui lalu CR ditutup.

## 5. Template CR

```text
CR ID:
Tanggal diajukan:
Pengusul:
Baseline/requirement terdampak:
Perubahan yang diminta:
Alasan:
Alternatif:
Dampak scope:
Dampak jadwal:
Dampak data:
Dampak security/privacy:
Dampak operasi:
Test/acceptance yang terdampak:
Rekomendasi:
Decision owner:
Reviewer Product (optional):
Reviewer Finance (optional):
Reviewer Supervisor/authority (optional):
Reviewer Technical/Operations (optional):
Decision ID:
Status:
Tanggal keputusan:
Evidence implementasi:
Tanggal verifikasi/penutupan:
```
