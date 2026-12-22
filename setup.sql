-- SEED roulette: run once in Supabase SQL Editor.
begin;
create table if not exists public.seed_roulette_state (
  owner_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  revision bigint not null default 0,
  data jsonb not null default '{"baseMembers":[],"winCounts":{},"manualRates":{},"lastWinner":null,"history":[]}'::jsonb
);
alter table public.seed_roulette_state enable row level security;
revoke all on public.seed_roulette_state from anon, authenticated;
grant select, insert, update on public.seed_roulette_state to authenticated;
drop policy if exists seed_owner on public.seed_roulette_state;
create policy seed_owner on public.seed_roulette_state for all to authenticated
  using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

create or replace function public.seed_get_state()
returns public.seed_roulette_state language plpgsql security invoker set search_path = '' as $$
declare s public.seed_roulette_state;
begin
  if auth.uid() is null then raise exception 'LOGIN_REQUIRED'; end if;
  insert into public.seed_roulette_state(owner_id) values(auth.uid()) on conflict do nothing;
  select * into strict s from public.seed_roulette_state where owner_id=auth.uid();
  return s;
end $$;

create or replace function public.seed_save_state(p_revision bigint,p_data jsonb)
returns public.seed_roulette_state language plpgsql security invoker set search_path = '' as $$
declare s public.seed_roulette_state;
begin
  if auth.uid() is null then raise exception 'LOGIN_REQUIRED'; end if;
  if jsonb_typeof(p_data->'baseMembers') is distinct from 'array'
    or jsonb_typeof(p_data->'winCounts') is distinct from 'object'
    or jsonb_typeof(p_data->'manualRates') is distinct from 'object'
    or jsonb_typeof(p_data->'history') is distinct from 'array' then raise exception 'INVALID_DATA'; end if;
  update public.seed_roulette_state set data=p_data,revision=revision+1
    where owner_id=auth.uid() and revision=p_revision returning * into s;
  if not found then raise exception 'REVISION_CONFLICT'; end if;
  return s;
end $$;

create or replace function public.seed_draw(p_revision bigint,p_excluded text[])
returns jsonb language plpgsql security invoker set search_path = '' as $$
declare s public.seed_roulette_state; n text; w double precision; winner text;
  best double precision := '-Infinity'; score double precision; now_at timestamptz := clock_timestamp();
begin
  if auth.uid() is null then raise exception 'LOGIN_REQUIRED'; end if;
  select * into strict s from public.seed_roulette_state where owner_id=auth.uid() for update;
  if s.revision <> p_revision then raise exception 'REVISION_CONFLICT'; end if;
  -- Exponential race: each positive weight wins proportionally to that weight.
  for n in select distinct value from jsonb_array_elements_text(s.data->'baseMembers') loop
    if n = any(coalesce(p_excluded,array[]::text[])) then continue; end if;
    w := coalesce((s.data->'manualRates'->>n)::double precision,1)
        / power(1 + coalesce((s.data->'winCounts'->>n)::double precision,0),1.2);
    if n = s.data->>'lastWinner' then w := w * 0.25; end if;
    if w <= 0 then continue; end if;
    score := ln(greatest(random(),1e-15))/w;
    if score > best then best := score; winner := n; end if;
  end loop;
  if winner is null then raise exception 'NO_ELIGIBLE_MEMBERS'; end if;
  s.data := jsonb_set(s.data,array['winCounts',winner],to_jsonb(coalesce((s.data->'winCounts'->>winner)::bigint,0)+1),true);
  s.data := jsonb_set(s.data,array['lastWinner'],to_jsonb(winner),true);
  s.data := jsonb_set(s.data,array['history'],(s.data->'history') || jsonb_build_array(jsonb_build_object('name',winner,'at',now_at)),true);
  update public.seed_roulette_state set data=s.data,revision=revision+1 where owner_id=auth.uid() returning * into s;
  return jsonb_build_object('winner',winner,'state',to_jsonb(s));
end $$;

revoke all on function public.seed_get_state() from public,anon,authenticated;
revoke all on function public.seed_save_state(bigint,jsonb) from public,anon,authenticated;
revoke all on function public.seed_draw(bigint,text[]) from public,anon,authenticated;
grant execute on function public.seed_get_state() to authenticated;
grant execute on function public.seed_save_state(bigint,jsonb) to authenticated;
grant execute on function public.seed_draw(bigint,text[]) to authenticated;
commit;
