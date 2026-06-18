# AJP Cloud Functions Scheduler

Backend scheduler ini mengubah status pengiriman walaupun aplikasi tidak dibuka.

## Yang dilakukan scheduler

- Berjalan setiap 15 menit.
- Membaca koleksi `shipments`.
- Mengubah status berdasarkan `created_at` dan `lead_time_days`.
- Mengisi unit/driver jika masih kosong.
- Menambahkan log ke `shipments/{shipmentId}/tracking_logs`.

## Aturan status

- Lewat 2 jam: `Picked Up`
- Lewat 3 jam: `In Transit`
- Lewat lead time: `Delivered`

Rute Jabodetabek seperti `Kota Bekasi -> Kota Jakarta Utara` dihitung 1 hari.

## Syarat

Cloud Functions scheduled function memakai Cloud Scheduler, jadi project perlu Blaze/pay-as-you-go.

## Cara pasang

1. Pastikan sudah login Firebase CLI:

```bash
firebase login
```

2. Masuk ke folder project functions ini:

```bash
cd ajp-cloud-functions
```

3. Pilih project Firebase:

```bash
firebase use ajp-access
```

4. Install dependency:

```bash
npm install
```

5. Deploy scheduler:

```bash
firebase deploy --only functions:updateShipmentStatuses
```

## Cek hasil

Setelah deploy, cek Firebase Console:

- Functions: harus muncul `updateShipmentStatuses`
- Cloud Scheduler: job berjalan setiap 15 menit
- Firestore `shipments`: status berubah otomatis
- Subcollection `tracking_logs`: bertambah otomatis

## Catatan

Auto-update lokal di Flutter boleh tetap ada sebagai fallback, tapi sumber utama setelah deploy adalah backend scheduler ini.
