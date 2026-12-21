# Deployment PerpusUMP

## Sebelum push ke GitHub
- Pastikan file `.env` tidak ikut di-commit. `.gitignore` sudah disediakan.
- Pastikan folder `backend/prisma/migrations/` ikut masuk ke repository. Folder ini harus berasal dari hasil `npx prisma migrate dev --name init` yang berhasil di komputer lokal. Jangan membuat database production dengan `prisma db push` untuk menggantikan migration.
- Jika folder `migrations` belum ada, jalankan migrasi lokal terlebih dahulu, lalu salin seluruh folder `backend/prisma/migrations/` ke project ini.

## 1. PostgreSQL online (Neon)
Buat project PostgreSQL di Neon dan salin connection string. Gunakan URL pooled/unpooled sesuai instruksi Neon; untuk Prisma, URL harus memuat `sslmode=require`.

## 2. Backend (Render Web Service)
- Connect repository GitHub.
- Root Directory: `backend`
- Build Command: `npm install && npx prisma generate`
- Pre-Deploy Command: `npx prisma migrate deploy` (jika tersedia di paket Render).
- Start Command: `npm start`
- Environment Variables: `DATABASE_URL` (Neon), `JWT_SECRET` (secret acak panjang), `FRONTEND_URL` (domain Vercel, mis. `https://nama-project.vercel.app`).
- Jika paket Render tidak menyediakan Pre-Deploy Command, gunakan Start Command `npx prisma migrate deploy && npm start`.
- Setelah deploy, tes `https://URL-BACKEND/api/health`.

## 3. Frontend (Vercel)
- Import repository yang sama ke Vercel.
- Root Directory: `frontend`
- Framework: Vite
- Build Command: `npm run build`
- Output Directory: `dist`
- Environment Variable: `VITE_API_URL=https://URL-BACKEND/api`
- Deploy.

## 4. Buat akun demo di database online
Setelah backend memiliki `DATABASE_URL` production, jalankan seed satu kali dari environment backend: `npm run seed`. Pastikan seed hanya dijalankan pada database yang memang akan digunakan untuk demo.

## 5. Catatan keamanan
- Jangan commit `.env`, password database, atau JWT secret.
- Ganti password demo sebelum digunakan oleh orang lain.
- `FRONTEND_URL` harus sama persis dengan domain frontend Vercel; bila menggunakan domain custom, tambahkan domain itu juga, dipisahkan koma.
- Backend dan database harus tetap aktif agar website dapat login dan menyimpan data.
