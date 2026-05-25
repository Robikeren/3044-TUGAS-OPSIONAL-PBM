# 📸 SnapDiary — Visual Journal Harian

Aplikasi mobile diary visual yang memungkinkan pengguna mendokumentasikan momen sehari-hari dengan foto, caption, dan mood tag.

## ✨ Fitur

- 📷 **Upload Foto** — Ambil foto langsung dari kamera atau pilih dari galeri
- 😊 **Mood Tagging** — Tandai mood kamu (Happy, Sad, Loved, Angry, Tired, Excited)
- 🗓️ **Timeline Galeri** — Lihat semua momen yang tersimpan dikelompokkan per hari
- 🔍 **Filter Mood** — Filter entri berdasarkan mood tertentu
- 📅 **Search by Date** — Cari entri berdasarkan tanggal
- 🗑️ **Hapus Entry** — Hapus momen yang tidak diinginkan
- ☁️ **Cloud Storage** — Foto & data tersimpan di Supabase

## 🛠️ Tech Stack

| Teknologi | Kegunaan |
|-----------|----------|
| Flutter | Framework UI |
| Supabase | Backend, Database & Storage |
| image_picker | Kamera & upload foto |
| cached_network_image | Load gambar dari cloud |

## 📱 Screenshots

### Home Screen
![Home Screen](screenshots/home.png)

### Tambah Momen
![Add Entry](screenshots/add_entry.png)

### Detail Foto
![Detail](screenshots/detail.png)

### Filter Mood
![Mood Filter](screenshots/mood_filter.png)

## 🚀 Cara Menjalankan

### Prerequisites
- Flutter SDK >= 3.0.0
- Akun Supabase

### Setup

1. Clone repository ini
```bash
   git clone https://github.com/USERNAME/snap_diary.git
   cd snap_diary
```

2. Install dependencies
```bash
   flutter pub get
```

3. Setup Supabase
   - Buat project baru di [supabase.com](https://supabase.com)
   - Buat table `diary_entries` dengan SQL:
```sql
   create table diary_entries (
     id uuid default gen_random_uuid() primary key,
     photo_url text not null,
     caption text,
     mood text not null,
     created_at timestamp with time zone default now()
   );
```
   - Buat storage bucket `diary-photos` (public)
   - Update credentials di `lib/main.dart`

4. Jalankan app
```bash
   flutter run
```

## 👨‍💻 Developer

**Ahmad Robi Faro'id**  
Tugas Mata Kuliah Pemrograman Berbasis Mobile