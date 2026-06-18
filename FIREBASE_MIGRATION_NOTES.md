# AJP Access Firebase Migration Notes

Project ini sudah diarahkan agar tidak perlu memanggil backend PHP/XAMPP untuk fitur utama.

## Firebase yang dipakai

- Login dan register: Firebase Auth
- Profil user: Firestore `users`
- Foto profil: Firebase Storage `profile_photos`
- Pengiriman: Firestore `shipments`
- Riwayat tracking: subcollection `shipments/{shipmentId}/tracking_logs`

## Struktur utama Firestore

### users/{uid}

```json
{
  "full_name": "Nama user",
  "email": "user@email.com",
  "phone_number": "08123456789",
  "profile_photo": "",
  "role": "customer",
  "created_at": "server timestamp",
  "updated_at": "server timestamp"
}
```

### shipments/{shipmentId}

```json
{
  "user_id": "firebase-auth-uid",
  "tracking_number": "AJP-XXXXXXXX",
  "sender_name": "Nama pengirim",
  "sender_phone": "Nomor pengirim",
  "sender_address": "Alamat/kota pengirim",
  "receiver_name": "Nama penerima",
  "receiver_phone": "Nomor penerima",
  "receiver_address": "Alamat/kota penerima",
  "origin_city": "Kota asal",
  "destination_city": "Kota tujuan",
  "service_type": "Regular",
  "package_type": "Goods",
  "package_description": "",
  "weight": 1.0,
  "shipping_cost": 8000,
  "status": "Pickup Requested",
  "estimated_delivery": "2026-06-18",
  "truck_driver": "",
  "truck_plate": "",
  "truck_location": "GeoPoint",
  "truck_distance": "",
  "location_updated_at": null,
  "route_step": 0,
  "created_at": "server timestamp",
  "updated_at": "server timestamp"
}
```

### shipments/{shipmentId}/tracking_logs/{logId}

```json
{
  "status": "Pickup Requested",
  "location": "Kota asal",
  "description": "Order berhasil dibuat",
  "created_at": "server timestamp"
}
```

## Catatan dari MySQL lama

Database lama memakai `users.id` angka, sedangkan Firebase memakai UID string dari Firebase Auth. Jadi saat memindahkan shipment lama, field `user_id` harus diganti menjadi UID Firebase user yang benar.

Password lama di MySQL berbentuk hash PHP, sehingga tidak bisa langsung dipakai untuk login Firebase Auth dari Flutter. Buat akun user di Firebase Auth dengan email yang sama, lalu hubungkan data lama ke UID Firebase tersebut.

Data SQL yang terdeteksi:

- `users`: 1 data
- `shipments`: 4 data
- `tracking_logs`: 2 data
- `service_types`: Regular, Express, Economy, Cargo

Setelah membuka project, jalankan:

```bash
flutter pub get
flutter run -d chrome
```

Kalau muncul error index Firestore pada query `shipments`, ikuti link yang diberikan Firebase untuk membuat index otomatis.
