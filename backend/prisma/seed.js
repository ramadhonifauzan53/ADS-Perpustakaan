import { PrismaClient } from "@prisma/client";
import bcrypt from "bcryptjs";
const prisma = new PrismaClient();

async function main() {
  const hash = await bcrypt.hash("Perpus123!", 12);
  await prisma.petugas.upsert({
    where: { username: "petugas" },
    update: {},
    create: { username: "petugas", kataSandiHash: hash, nama: "Petugas Perpustakaan", peran: "petugas" }
  });
  await prisma.petugas.upsert({
    where: { username: "kepala" },
    update: {},
    create: { username: "kepala", kataSandiHash: hash, nama: "Kepala Perpustakaan", peran: "kepala" }
  });
  const count = await prisma.buku.count();
  if (!count) {
    const a = await prisma.anggota.create({data:{nomorAnggota:"UMP240001",nama:"Alya Putri",jenis:"mahasiswa"}});
    const b = await prisma.buku.create({data:{judul:"Fundamentals of Database Systems",penulis:"Elmasri & Navathe",kodeKlasifikasi:"005.74"}});
    const e = await prisma.eksemplar.create({data:{idBuku:b.idBuku,kodeEksemplar:"UMP-DB-001",status:"dipinjam"}});
    await prisma.peminjaman.create({data:{idEksemplar:e.idEksemplar,idAnggota:a.idAnggota,tglPinjam:new Date("2026-12-01"),tglJatuhTempo:new Date("2026-12-15"),status:"dipinjam"}});
    await prisma.buku.create({data:{judul:"Systems Analysis and Design",penulis:"Dennis, Wixom & Tegarden",kodeKlasifikasi:"004.21"},include:{eksemplar:true}});
  }
}
main().finally(()=>prisma.$disconnect());
