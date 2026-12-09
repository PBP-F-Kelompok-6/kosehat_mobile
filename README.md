# KoSehat Mobile — Sustainable Living Tracker for Campus Life

---

## 👥 Anggota Kelompok & Pembagian Modul

| No  | Nama Anggota                    | NPM          | Modul                                       | Deskripsi & Pembagian Kerja                                                                                                          |
| --- | ------------------------------- | ------------ | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| 1   | **Zidane Ahdina Putra**         | `2506583953` | **Autentikasi & Profil Pengguna**           | Mengelola sistem masuk berbasis SSO UI, pendaftaran preferensi target kesehatan, dan pembaruan profil pengguna via DRF.              |
| 2   | **Fata Akhmad Aulia**           | `2506540853` | **Meal Planner & Eco-Diet**                 | Penjadwalan menu makan harian sehat hemat kos serta fitur pencatatan pengurangan konsumsi makanan cepat saji berwadah sekali pakai.  |
| 3   | **Ranu Ario Sulistianto**       | `2506657270` | **Health & Habit Tracker**                  | Pencatatan dan penjadwalan rutinitas harian yang seimbang meliputi olahraga ringan, durasi tidur teratur, dan asupan hidrasi harian. |
| 4   | **Prajna Kausalya Damdami**     | `2506657213` | **Eco Actions**                             | Pencatatan aksi ramah lingkungan harian beserta poin dan ringkasan dampak mingguan.                                                     |
| 5   | **Dzakwan Farabi Al Muzhaffar** | `2506612436` | **Katalog Resep & Edukasi Eco-Mindfulness** | Pengelolaan katalog resep masakan sehat hemat serta fitur materi edukasi seputar kesejahteraan fisik dan mental mahasiswa kos.       |

---

## 📌 Deskripsi Aplikasi

**KoSehat Mobile** adalah platform _mobile-based tracking & scheduling_ gaya hidup berkelanjutan dan manajemen kebiasaan harian yang dirancang untuk membantu mahasiswa Universitas Indonesia dalam beradaptasi dengan kehidupan mandiri di kos atau asrama.

Aplikasi mobile ini terhubung secara _real-time_ dengan situs web utama Django KoSehat melalui web service berbasis **Django REST Framework (DRF)**.

---

## 🎭 Peran / Aktor Pengguna Aplikasi

- **Pengguna (Mahasiswa UI)**: Mengelola profil pribadi, menyusun jadwal perencanaan makan sehat, mencatat aktivitas olahraga harian, memantau durasi tidur dan tingkat hidrasi, mencatat aksi ramah lingkungan harian, serta melihat poin dan ringkasan dampak mingguan.
- **Admin**: Mengelola katalog resep makanan sehat hemat, memperbarui daftar panduan olahraga ringan, serta menguraikan konten edukasi gaya hidup ramah lingkungan.

---

## 🔄 Alur Pengintegrasian Data (Flutter & Web Service DRF)

1. **HTTP Request**: Aplikasi Flutter melakukan pemanggilan HTTP asinkron (`GET` / `POST`) ke endpoint Django REST Framework yang berjalan di server PWS.
2. **Serialisasi DRF**: Django menerima permintaan, mengambil data dari model ORM, lalu men-serialisasi data tersebut menjadi respons dalam format JSON.
3. **Parsing Data JSON**: Aplikasi Flutter menerima respons JSON dan melakukan deserialisasi data menjadi objek model Dart.
4. **Rendering UI**: Data yang sudah diparsing ditampilkan secara dinamis pada antarmuka Flutter menggunakan widget `FutureBuilder` atau state management.

---

## 🌐 Daftar Endpoint Django REST Framework (DRF)

| Modul / App | Method | Endpoint URL | Fungsi |
| --- | --- | --- | --- |
| `user_profile` | `GET` | `/auth/api/csrf/` | Mengambil token CSRF untuk sesi aktif |
| `user_profile` | `POST` | `/auth/api/login/` | Autentikasi pengguna |
| `user_profile` | `POST` | `/auth/api/logout/` | Logout pengguna |
| `user_profile` | `GET` | `/auth/api/profile/` | Mengambil data profil dan preferensi kesehatan |
| `user_profile` | `POST` | `/auth/api/profile/` | Menyimpan preferensi kesehatan |
| `meal_planner` | `GET` | `/meal/api/plans/` | Mengambil daftar jadwal meal plan |
| `meal_planner` | `POST` | `/meal/api/create-flutter/` | Menambahkan rencana makan baru |
| `meal_planner` | `POST` | `/meal-planner/hitung-kalori/` | Mengestimasi kalori menu |
| `habit_tracker` | `GET` | `/habit-tracker/api/v1/summary/` | Mengambil ringkasan habit, tidur, hidrasi, dan fokus |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/habits/` | Menambahkan kebiasaan baru |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/habits/<id>/toggle/` | Menandai kebiasaan selesai |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/habits/<id>/progress/` | Menambah progres kebiasaan |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/habits/<id>/archive/` | Mengarsipkan kebiasaan |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/sleep/` | Mencatat tidur |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/hydration/` | Mencatat hidrasi |
| `habit_tracker` | `POST` | `/habit-tracker/api/v1/focus/` | Mencatat waktu fokus |
| `eco_actions` | `GET/POST` | `/eco-actions/api/check-ins/` | Mengambil dan mencatat aksi ramah lingkungan |
| `eco_actions` | `PUT/DELETE` | `/eco-actions/api/check-ins/<id>/` | Mengubah atau menghapus catatan aksi |
| `eco_actions` | `GET` | `/eco-actions/api/weekly-summary/` | Mengambil ringkasan poin mingguan |
| `recipe_catalog` | `GET` | `/catalog/api/filter/` | Mengambil dan memfilter katalog resep |
| `recipe_catalog` | `GET` | `/catalog/api/detail/<id>/` | Mengambil detail resep |
| `recipe_catalog` | `GET` | `/catalog/api/articles/` | Mengambil daftar artikel edukasi |
| `recipe_catalog` | `GET` | `/catalog/api/article/<id>/` | Mengambil detail artikel |
| `recipe_catalog` | `POST` | `/catalog/api/article/create/` | Menambahkan artikel (editor) |
| `recipe_catalog` | `POST` | `/catalog/api/article/update/<id>/` | Mengubah artikel (editor) |
| `recipe_catalog` | `POST` | `/catalog/api/article/delete/<id>/` | Menghapus artikel (editor) |

---

Flutter mengirim `username` dan `password` sebagai data form saat login. Login menggunakan cookie sesi Django. Login, logout, dan penyimpanan preferensi mengharapkan boolean `status` atau `success` bernilai `true` pada respons berhasil.

## 🔗 Link Desain & Deployment

- **Web (PWS)**: https://dzakwan-farabi-kosehat.pws.cs.ui.ac.id
- **Link Figma (UI)**: https://www.figma.com/design/hMQFcCGOQjJC8QqEYC8W7N/Untitled?t=swdStNdJYmVKDM9C-1
- **Link APK Release**: https://github.com/PBP-F-Kelompok-6/kosehat_mobile/releases/tag/v1.0.0
- **Video Promosi**: https://youtu.be/407BU4lCFIY
