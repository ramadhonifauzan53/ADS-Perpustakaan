# Sistem Informasi Pengembalian dan Pemantauan Status Buku — UMP

Starter full-stack:
- Frontend: React + Vite
- Backend: Node.js + Express
- Database: PostgreSQL + Prisma
- Authentication: JWT + bcrypt
- UI: CSS responsif (tema clean professional)

## Persyaratan
Node.js 20+, npm, PostgreSQL.

## 1. Database
Buat database PostgreSQL bernama `perpustakaan_ump`.

Salin `backend/.env.example` menjadi `backend/.env`, lalu sesuaikan `DATABASE_URL` dan `JWT_SECRET`.

## 2. Backend
```bash
cd backend
npm install
npx prisma migrate dev --name init
npm run seed
npm run dev
```
Backend berjalan di http://localhost:4000

Akun demo:
- petugas: `petugas` / `Perpus123!`
- kepala: `kepala` / `Perpus123!`

## 3. Frontend
Buka terminal baru:
```bash
cd frontend
npm install
npm run dev
```
Buka URL Vite yang tampil (umumnya http://localhost:5173).

## Catatan
Ini adalah fondasi implementasi dan data demo, bukan integrasi resmi Smart Library UMP.
Modul offline/IndexedDB dan sinkronisasi Smart Library disiapkan sebagai tahap berikutnya.
Ganti JWT_SECRET sebelum deployment. Gunakan HTTPS dan kredensial yang kuat di lingkungan nyata.
