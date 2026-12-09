-- ═══════════════════════════════════════════════════════════════════════════
-- PERFORMA RLS — auth.uid() / get_my_role() / is_manager() dihitung SEKALI
-- Jalankan di Supabase Dashboard → SQL Editor. Aman dijalankan ulang.
-- ═══════════════════════════════════════════════════════════════════════════
-- Policy seperti  sales_id = auth.uid()  membuat Postgres memanggil auth.uid()
-- untuk SETIAP baris dan tidak bisa memakai index -> tiap query quotations
-- kena ~85 ms seq scan tabel requests (terukur 8 Des 2026). Dibungkus jadi
-- (select auth.uid()) nilainya dihitung sekali per query dan index terpakai
-- (~2 ms). Ini pola yang direkomendasikan Supabase. Logika akses TIDAK berubah:
-- hanya cara menghitungnya.
--
-- Blok di bawah menulis ulang semua policy di schema public yang memakai
-- ketiga fungsi itu. Yang sudah dibungkus (SELECT ...) dilewati.

do $$
declare
  p record;
  fns text[] := array['auth.uid()', 'get_my_role()', 'is_manager()'];
  f text;
  q text;
  c text;
  sql text;
begin
  for p in
    select schemaname, tablename, policyname, qual, with_check
    from pg_policies
    where schemaname = 'public'
      and (coalesce(qual,'') || coalesce(with_check,'')) ~ '(auth\.uid\(\)|get_my_role\(\)|is_manager\(\))'
  loop
    q := p.qual; c := p.with_check;
    foreach f in array fns loop
      -- lindungi yang sudah berbentuk "SELECT fn()" supaya tidak dibungkus dua kali
      q := replace(replace(replace(q, 'SELECT ' || f, '§§'), f, '(select ' || f || ')'), '§§', 'SELECT ' || f);
      c := replace(replace(replace(c, 'SELECT ' || f, '§§'), f, '(select ' || f || ')'), '§§', 'SELECT ' || f);
    end loop;
    if q is distinct from p.qual or c is distinct from p.with_check then
      sql := format('alter policy %I on %I.%I', p.policyname, p.schemaname, p.tablename);
      if q is not null then sql := sql || format(' using (%s)', q); end if;
      if c is not null then sql := sql || format(' with check (%s)', c); end if;
      execute sql;
      raise notice 'diperbarui: %.%', p.tablename, p.policyname;
    end if;
  end loop;
end $$;

-- Cek: tidak boleh ada lagi baris yang memakai fungsi tanpa dibungkus.
select tablename, policyname, qual
from pg_policies
where schemaname = 'public'
  and regexp_replace(coalesce(qual,'') || coalesce(with_check,''), 'SELECT (auth\.uid\(\)|get_my_role\(\)|is_manager\(\))', '', 'g')
      ~ '(auth\.uid\(\)|get_my_role\(\)|is_manager\(\))';
