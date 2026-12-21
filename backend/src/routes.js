import { Router } from "express";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import { prisma } from "./db.js";
import { auth, allow } from "./middleware/auth.js";
const router = Router();

router.post("/auth/login", async (req,res) => {
  const {username,password} = req.body || {};
  const user = await prisma.petugas.findUnique({where:{username}});
  if (!user || !user.aktif || !(await bcrypt.compare(password || "",user.kataSandiHash)))
    return res.status(401).json({message:"Username atau kata sandi salah."});
  const token = jwt.sign({idPetugas:user.idPetugas,nama:user.nama,peran:user.peran},process.env.JWT_SECRET,{expiresIn:"8h"});
  res.json({token,user:{nama:user.nama,peran:user.peran}});
});
router.get("/auth/me",auth,(req,res)=>res.json({user:req.user}));

router.get("/dashboard",auth,async(req,res)=>{
  const [books,copies,active,late,returns,reports] = await Promise.all([
    prisma.buku.count(), prisma.eksemplar.count(),
    prisma.peminjaman.count({where:{status:"dipinjam"}}),
    prisma.peminjaman.count({where:{status:"dipinjam",tglJatuhTempo:{lt:new Date()}}}),
    prisma.pengembalian.count(), prisma.laporanStatus.count({where:{status:"baru"}})
  ]);
  res.json({books,copies,active,late,returns,reports});
});
router.get("/returns/search/:code",auth,allow("petugas","kepala"),async(req,res)=>{
  const copy = await prisma.eksemplar.findUnique({where:{kodeEksemplar:req.params.code},include:{buku:true,peminjaman:{where:{status:"dipinjam"},include:{anggota:true}}}});
  if(!copy) return res.status(404).json({message:"Kode eksemplar tidak ditemukan."});
  const loan = copy.peminjaman[0];
  if(!loan) return res.status(409).json({message:"Tidak ada peminjaman aktif untuk eksemplar ini.",copy});
  res.json({copy,loan});
});
router.post("/returns",auth,allow("petugas"),async(req,res)=>{
  const {idPeminjaman,idKlien} = req.body || {};
  if(!idPeminjaman || !idKlien) return res.status(400).json({message:"Data pengembalian belum lengkap."});
  try {
    const result = await prisma.$transaction(async tx=>{
      const loan = await tx.peminjaman.findUnique({where:{idPeminjaman},include:{eksemplar:true}});
      if(!loan || loan.status!=="dipinjam") throw new Error("Peminjaman tidak aktif atau sudah dikembalikan.");
      const ret = await tx.pengembalian.create({data:{idPeminjaman,idPetugas:req.user.idPetugas,idKlien}});
      await tx.peminjaman.update({where:{idPeminjaman},data:{status:"dikembalikan"}});
      await tx.eksemplar.update({where:{idEksemplar:loan.idEksemplar},data:{status:"tersedia"}});
      await tx.logStatus.create({data:{idEksemplar:loan.idEksemplar,idPetugas:req.user.idPetugas,statusLama:loan.eksemplar.status,statusBaru:"tersedia"}});
      return ret;
    });
    res.status(201).json({message:"Pengembalian berhasil dicatat.",result});
  } catch(e) { res.status(409).json({message:e.message}); }
});
router.get("/loans/overdue",auth,allow("petugas","kepala"),async(req,res)=>{
  const data=await prisma.peminjaman.findMany({where:{status:"dipinjam",tglJatuhTempo:{lt:new Date()}},include:{anggota:true,eksemplar:{include:{buku:true}}},orderBy:{tglJatuhTempo:"asc"}});
  res.json(data);
});
router.get("/books",auth,async(req,res)=>{
  const data=await prisma.buku.findMany({include:{eksemplar:true},orderBy:{judul:"asc"}});
  res.json(data);
});
router.post("/books",auth,allow("petugas","kepala"),async(req,res)=>{
  const {judul,penulis,kodeKlasifikasi,jumlahEksemplar,kodeAwal}=req.body||{};
  const jumlah=Number(jumlahEksemplar);
  if(!judul?.trim() || !Number.isInteger(jumlah) || jumlah<1 || jumlah>100 || !kodeAwal?.trim())
    return res.status(400).json({message:"Judul, kode awal, dan jumlah eksemplar (1–100) wajib diisi."});
  const prefix=kodeAwal.trim().toUpperCase();
  const codes=Array.from({length:jumlah},(_,i)=>`${prefix}-${String(i+1).padStart(2,"0")}`);
  try {
    const result=await prisma.$transaction(async tx=>{
      const book=await tx.buku.create({data:{judul:judul.trim(),penulis:penulis?.trim()||null,kodeKlasifikasi:kodeKlasifikasi?.trim()||null,eksemplar:{create:codes.map(kodeEksemplar=>({kodeEksemplar,status:"tersedia"}))}},include:{eksemplar:true}});
      return book;
    });
    res.status(201).json({message:"Buku baru berhasil ditambahkan.",book:result});
  } catch(e) {
    if(e.code==="P2002") return res.status(409).json({message:"Kode eksemplar sudah digunakan. Gunakan kode awal yang berbeda."});
    res.status(500).json({message:"Buku gagal ditambahkan."});
  }
});
router.get("/reports",auth,allow("petugas","kepala"),async(req,res)=>{
  res.json(await prisma.laporanStatus.findMany({include:{anggota:true,peminjaman:true},orderBy:{waktuLapor:"desc"}}));
});
export default router;
