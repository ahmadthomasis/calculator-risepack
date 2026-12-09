-- ═══════════════════════════════════════════════════════════════════════════
-- PRODEV — STATUS HOLD
-- Jalankan di Supabase Dashboard → SQL Editor SEBELUM merge kodenya.
-- Aman dijalankan ulang.
-- ═══════════════════════════════════════════════════════════════════════════
-- Order yang masih menunggu sesuatu (konfirmasi konsumen, file desain, bahan,
-- dsb.) di-hold: keluar dari antrian layout/rakit dan tidak dihitung beban,
-- sampai di-"Lanjutkan" lagi. Hanya berlaku sebelum rakit selesai.
-- Policy update prodev_orders sudah membolehkan semua user login.

alter table public.prodev_orders add column if not exists is_hold     boolean not null default false;
alter table public.prodev_orders add column if not exists alasan_hold text;
alter table public.prodev_orders add column if not exists hold_at     timestamptz;
alter table public.prodev_orders add column if not exists hold_by     uuid references public.profiles(id) on delete set null;

notify pgrst, 'reload schema';
