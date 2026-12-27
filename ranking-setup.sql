-- tamaジュエル オンラインランキング用テーブル作成SQL
-- 使い方: Supabaseダッシュボード → SQL Editor → この内容を全部貼って「Run」を1回押すだけ。
-- ランキングデータはSupabase側に保存されるので、ゲーム（GitHub Pages）を
-- アップデートしても記録は消えません。

create table if not exists public.jewel_ranking (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 1 and 10),
  score integer not null check (score between 0 and 9999999),
  mode integer not null check (mode in (1800, 1000, 500, 260, 45, 25)),
  seconds integer not null default 0 check (seconds between 0 and 86400),
  created_at timestamptz not null default now(),
  -- プレイ時間に対して異常に大きいスコアは登録できない（不正対策）
  check (score <= 10000 + seconds * 3000)
);

alter table public.jewel_ranking enable row level security;

-- 誰でもランキングを見られる
drop policy if exists "ranking read" on public.jewel_ranking;
create policy "ranking read"
  on public.jewel_ranking
  for select
  to anon, authenticated
  using (true);

-- 誰でもスコアを登録できる（更新・削除は誰にも許可しない）
drop policy if exists "ranking insert" on public.jewel_ranking;
create policy "ranking insert"
  on public.jewel_ranking
  for insert
  to anon, authenticated
  with check (true);

grant select, insert on public.jewel_ranking to anon, authenticated;
grant usage, select on sequence public.jewel_ranking_id_seq to anon, authenticated;

create index if not exists jewel_ranking_mode_score_idx
  on public.jewel_ranking (mode, score desc, created_at asc);
