-- ═══════════════════════════════════════════════════════════════════════════
-- PRODEV — LEADER YANG MEMBAGI TUGAS LAYOUT
-- Jalankan di Supabase Dashboard → SQL Editor SEBELUM merge kodenya.
-- Aman dijalankan ulang.
-- ═══════════════════════════════════════════════════════════════════════════
-- Sebelumnya order FPS/FSA otomatis jatuh ke layouter pemetaan innersales
-- (profiles.default_layouter_id). Sekarang order baru masuk TANPA layouter
-- ("Belum ditugaskan"), lalu leader prodev memilih siapa yang mengerjakan —
-- termasuk dirinya sendiri kalau semua layouter penuh.
--
-- is_prodev_leader : ditandai manager di User Management (role prodev).
-- default_layouter_id tidak dipakai lagi tapi kolomnya dibiarkan (data lama).

alter table public.profiles add column if not exists is_prodev_leader boolean not null default false;

-- Adit sebagai leader pertama. Ubah/tambah lewat User Management kalau perlu.
update public.profiles set is_prodev_leader = true
 where role = 'prodev' and full_name ilike 'adit%';

notify pgrst, 'reload schema';

-- Cek hasil:
select id, full_name, role, is_prodev_leader from public.profiles where role = 'prodev';
