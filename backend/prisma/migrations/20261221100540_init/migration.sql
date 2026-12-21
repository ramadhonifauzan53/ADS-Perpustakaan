-- CreateTable
CREATE TABLE "anggota" (
    "id_anggota" SERIAL NOT NULL,
    "nomor_anggota" VARCHAR(20) NOT NULL,
    "nama" VARCHAR(100) NOT NULL,
    "jenis" VARCHAR(20) NOT NULL,

    CONSTRAINT "anggota_pkey" PRIMARY KEY ("id_anggota")
);

-- CreateTable
CREATE TABLE "petugas" (
    "id_petugas" SERIAL NOT NULL,
    "username" VARCHAR(50) NOT NULL,
    "kata_sandi_hash" VARCHAR(255) NOT NULL,
    "nama" VARCHAR(100) NOT NULL,
    "peran" VARCHAR(10) NOT NULL,
    "aktif" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "petugas_pkey" PRIMARY KEY ("id_petugas")
);

-- CreateTable
CREATE TABLE "buku" (
    "id_buku" SERIAL NOT NULL,
    "judul" VARCHAR(200) NOT NULL,
    "penulis" VARCHAR(150),
    "kode_klasifikasi" VARCHAR(30),

    CONSTRAINT "buku_pkey" PRIMARY KEY ("id_buku")
);

-- CreateTable
CREATE TABLE "eksemplar" (
    "id_eksemplar" SERIAL NOT NULL,
    "id_buku" INTEGER NOT NULL,
    "kode_eksemplar" VARCHAR(30) NOT NULL,
    "status" VARCHAR(20) NOT NULL DEFAULT 'tersedia',

    CONSTRAINT "eksemplar_pkey" PRIMARY KEY ("id_eksemplar")
);

-- CreateTable
CREATE TABLE "peminjaman" (
    "id_peminjaman" SERIAL NOT NULL,
    "id_eksemplar" INTEGER NOT NULL,
    "id_anggota" INTEGER NOT NULL,
    "tgl_pinjam" DATE NOT NULL,
    "tgl_jatuh_tempo" DATE NOT NULL,
    "status" VARCHAR(20) NOT NULL DEFAULT 'dipinjam',

    CONSTRAINT "peminjaman_pkey" PRIMARY KEY ("id_peminjaman")
);

-- CreateTable
CREATE TABLE "pengembalian" (
    "id_pengembalian" SERIAL NOT NULL,
    "id_peminjaman" INTEGER NOT NULL,
    "id_petugas" INTEGER NOT NULL,
    "id_klien" CHAR(36) NOT NULL,
    "waktu_terima" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "waktu_catat" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sumber" VARCHAR(15) NOT NULL DEFAULT 'langsung',
    "status_kirim" VARCHAR(20) NOT NULL DEFAULT 'terkirim',

    CONSTRAINT "pengembalian_pkey" PRIMARY KEY ("id_pengembalian")
);

-- CreateTable
CREATE TABLE "laporan_status" (
    "id_laporan" SERIAL NOT NULL,
    "id_peminjaman" INTEGER NOT NULL,
    "id_anggota" INTEGER NOT NULL,
    "keterangan" TEXT NOT NULL,
    "status" VARCHAR(20) NOT NULL DEFAULT 'baru',
    "waktu_lapor" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "laporan_status_pkey" PRIMARY KEY ("id_laporan")
);

-- CreateTable
CREATE TABLE "verifikasi" (
    "id_verifikasi" SERIAL NOT NULL,
    "id_peminjaman" INTEGER NOT NULL,
    "id_petugas" INTEGER NOT NULL,
    "id_laporan" INTEGER,
    "hasil" VARCHAR(30) NOT NULL,
    "catatan" TEXT,
    "waktu" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "verifikasi_pkey" PRIMARY KEY ("id_verifikasi")
);

-- CreateTable
CREATE TABLE "log_status" (
    "id_log" SERIAL NOT NULL,
    "id_eksemplar" INTEGER NOT NULL,
    "id_petugas" INTEGER,
    "status_lama" VARCHAR(20) NOT NULL,
    "status_baru" VARCHAR(20) NOT NULL,
    "waktu" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "log_status_pkey" PRIMARY KEY ("id_log")
);

-- CreateIndex
CREATE UNIQUE INDEX "anggota_nomor_anggota_key" ON "anggota"("nomor_anggota");

-- CreateIndex
CREATE UNIQUE INDEX "petugas_username_key" ON "petugas"("username");

-- CreateIndex
CREATE UNIQUE INDEX "eksemplar_kode_eksemplar_key" ON "eksemplar"("kode_eksemplar");

-- CreateIndex
CREATE INDEX "peminjaman_id_eksemplar_status_idx" ON "peminjaman"("id_eksemplar", "status");

-- CreateIndex
CREATE UNIQUE INDEX "pengembalian_id_peminjaman_key" ON "pengembalian"("id_peminjaman");

-- CreateIndex
CREATE UNIQUE INDEX "pengembalian_id_klien_key" ON "pengembalian"("id_klien");

-- AddForeignKey
ALTER TABLE "eksemplar" ADD CONSTRAINT "eksemplar_id_buku_fkey" FOREIGN KEY ("id_buku") REFERENCES "buku"("id_buku") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "peminjaman" ADD CONSTRAINT "peminjaman_id_eksemplar_fkey" FOREIGN KEY ("id_eksemplar") REFERENCES "eksemplar"("id_eksemplar") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "peminjaman" ADD CONSTRAINT "peminjaman_id_anggota_fkey" FOREIGN KEY ("id_anggota") REFERENCES "anggota"("id_anggota") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pengembalian" ADD CONSTRAINT "pengembalian_id_peminjaman_fkey" FOREIGN KEY ("id_peminjaman") REFERENCES "peminjaman"("id_peminjaman") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pengembalian" ADD CONSTRAINT "pengembalian_id_petugas_fkey" FOREIGN KEY ("id_petugas") REFERENCES "petugas"("id_petugas") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "laporan_status" ADD CONSTRAINT "laporan_status_id_peminjaman_fkey" FOREIGN KEY ("id_peminjaman") REFERENCES "peminjaman"("id_peminjaman") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "laporan_status" ADD CONSTRAINT "laporan_status_id_anggota_fkey" FOREIGN KEY ("id_anggota") REFERENCES "anggota"("id_anggota") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verifikasi" ADD CONSTRAINT "verifikasi_id_peminjaman_fkey" FOREIGN KEY ("id_peminjaman") REFERENCES "peminjaman"("id_peminjaman") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verifikasi" ADD CONSTRAINT "verifikasi_id_petugas_fkey" FOREIGN KEY ("id_petugas") REFERENCES "petugas"("id_petugas") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "verifikasi" ADD CONSTRAINT "verifikasi_id_laporan_fkey" FOREIGN KEY ("id_laporan") REFERENCES "laporan_status"("id_laporan") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "log_status" ADD CONSTRAINT "log_status_id_eksemplar_fkey" FOREIGN KEY ("id_eksemplar") REFERENCES "eksemplar"("id_eksemplar") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "log_status" ADD CONSTRAINT "log_status_id_petugas_fkey" FOREIGN KEY ("id_petugas") REFERENCES "petugas"("id_petugas") ON DELETE SET NULL ON UPDATE CASCADE;
