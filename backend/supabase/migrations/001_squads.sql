-- Optional aggregate-only squad backend. Not contacted by the offline app.
-- Apply to a Supabase development project before integrating auth or sync.
create schema if not exists app_private;
revoke all on schema app_private from public, anon, authenticated;
create extension if not exists pgcrypto with schema extensions;

create table public.bloom_squads (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 1 and 48),
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create index bloom_squads_owner_idx on public.bloom_squads(owner_id);
create table public.bloom_members (
  squad_id bigint not null references public.bloom_squads(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  alias text not null check (char_length(alias) between 1 and 24),
  joined_at timestamptz not null default now(),
  primary key(squad_id, user_id)
);
create index bloom_members_user_idx on public.bloom_members(user_id, squad_id);
create table public.bloom_daily_scores (
  squad_id bigint not null,
  user_id uuid not null,
  day date not null,
  focus_minutes smallint not null check (focus_minutes between 0 and 1440),
  bypass_count smallint not null check (bypass_count between 0 and 1000),
  health smallint not null check (health between 0 and 100),
  updated_at timestamptz not null default now(),
  primary key(squad_id, user_id, day),
  foreign key(squad_id, user_id) references public.bloom_members(squad_id, user_id) on delete cascade
);
create index bloom_scores_week_idx on public.bloom_daily_scores(squad_id, day desc);
create table app_private.bloom_invites (
  token_hash bytea primary key,
  squad_id bigint not null references public.bloom_squads(id) on delete cascade,
  expires_at timestamptz not null default now() + interval '7 days',
  remaining_uses smallint not null default 10 check (remaining_uses >= 0)
);
create index bloom_invites_squad_idx on app_private.bloom_invites(squad_id);
alter table public.bloom_squads enable row level security;
alter table public.bloom_members enable row level security;
alter table public.bloom_daily_scores enable row level security;
alter table app_private.bloom_invites enable row level security;
revoke all on public.bloom_squads, public.bloom_members, public.bloom_daily_scores from anon;
revoke all on public.bloom_squads, public.bloom_members, public.bloom_daily_scores from authenticated;
grant select on public.bloom_squads, public.bloom_members, public.bloom_daily_scores to authenticated;
grant insert, update on public.bloom_daily_scores to authenticated;

-- Definer helper avoids recursive member policies; identity always comes from JWT.
create function public.bloom_is_member(target bigint) returns boolean language sql stable
security definer set search_path = '' as $$
 select exists(select 1 from public.bloom_members where squad_id = target and user_id = (select auth.uid()));
$$;
revoke all on function public.bloom_is_member(bigint) from public;
grant execute on function public.bloom_is_member(bigint) to authenticated;
create policy squad_read on public.bloom_squads for select to authenticated using (public.bloom_is_member(id));
create policy member_read on public.bloom_members for select to authenticated using (public.bloom_is_member(squad_id));
create policy score_read on public.bloom_daily_scores for select to authenticated using (public.bloom_is_member(squad_id));
create policy score_insert on public.bloom_daily_scores for insert to authenticated
 with check (user_id = (select auth.uid()) and public.bloom_is_member(squad_id) and day between current_date - 7 and current_date + 1);
create policy score_update on public.bloom_daily_scores for update to authenticated
 using (user_id = (select auth.uid()) and public.bloom_is_member(squad_id))
 with check (user_id = (select auth.uid()) and public.bloom_is_member(squad_id) and day between current_date - 7 and current_date + 1);

create function public.bloom_create_squad(squad_name text, member_alias text) returns bigint
language plpgsql security definer set search_path = '' as $$
 declare result bigint;
 begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(auth.uid()::text, 0));
  if (select count(*) from public.bloom_squads where owner_id = auth.uid()) >= 5 then raise exception 'Squad limit reached'; end if;
  insert into public.bloom_squads(name, owner_id) values (trim(squad_name), auth.uid()) returning id into result;
  insert into public.bloom_members(squad_id,user_id,alias) values(result,auth.uid(),trim(member_alias));
  return result;
 end;
$$;
create function public.bloom_create_invite(target bigint) returns text
language plpgsql security definer set search_path = '' as $$
 declare token text;
 begin
  if not exists(select 1 from public.bloom_squads where id = target and owner_id = auth.uid()) then raise exception 'Owner required'; end if;
  delete from app_private.bloom_invites where squad_id = target;
  token := encode(extensions.gen_random_bytes(24),'hex');
  insert into app_private.bloom_invites(token_hash,squad_id) values(extensions.digest(token,'sha256'),target);
  return token;
 end;
$$;
create function public.bloom_join_squad(invite_token text, member_alias text) returns bigint
language plpgsql security definer set search_path = '' as $$
 declare invitation app_private.bloom_invites%rowtype;
 begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  if length(invite_token) <> 48 then raise exception 'Invalid or expired invitation'; end if;
  select * into invitation from app_private.bloom_invites where token_hash = extensions.digest(invite_token,'sha256') for update;
  if not found or invitation.expires_at <= now() or invitation.remaining_uses <= 0 then raise exception 'Invalid or expired invitation'; end if;
  if exists(select 1 from public.bloom_members where squad_id = invitation.squad_id and user_id = auth.uid()) then return invitation.squad_id; end if;
  if (select count(*) from public.bloom_members where squad_id = invitation.squad_id) >= 20 then raise exception 'Squad is full'; end if;
  insert into public.bloom_members(squad_id,user_id,alias) values(invitation.squad_id,auth.uid(),trim(member_alias));
  update app_private.bloom_invites set remaining_uses = remaining_uses - 1 where token_hash = invitation.token_hash;
  return invitation.squad_id;
 end;
$$;
create function public.bloom_leave_squad(target bigint) returns void language plpgsql security definer set search_path = '' as $$
 begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  if exists(select 1 from public.bloom_squads where id=target and owner_id=auth.uid()) then
   delete from public.bloom_squads where id=target and owner_id=auth.uid();
  else delete from public.bloom_members where squad_id=target and user_id=auth.uid(); end if;
 end;
$$;
revoke all on function public.bloom_create_squad(text,text), public.bloom_create_invite(bigint), public.bloom_join_squad(text,text), public.bloom_leave_squad(bigint) from public;
grant execute on function public.bloom_create_squad(text,text), public.bloom_create_invite(bigint), public.bloom_join_squad(text,text), public.bloom_leave_squad(bigint) to authenticated;
