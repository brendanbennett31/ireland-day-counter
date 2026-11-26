-- Ireland Day Counter: run this once in Supabase > SQL Editor.
-- BEFORE RUNNING: change the passcode on the last line to your own.
-- Use something long and hard to guess, e.g. four random words: "kettle-harbour-violet-ninety".

create table if not exists public.ireland_tracker (
  id          text primary key,          -- sha-256 of the passcode, never the passcode itself
  data        jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now()
);

-- Lock the table: nobody can read or write it directly from the website.
alter table public.ireland_tracker enable row level security;
revoke all on public.ireland_tracker from anon, authenticated;

-- Read the saved days for a passcode. Returns null if the passcode is wrong.
create or replace function public.tracker_get(p_code text)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select data from public.ireland_tracker
  where id = encode(sha256(convert_to(p_code, 'UTF8')), 'hex');
$$;

-- Save days for an existing passcode. Returns false if the passcode is wrong.
-- It can't create new passcodes, so only you (via this script) can.
create or replace function public.tracker_save(p_code text, p_data jsonb)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare n int;
begin
  if octet_length(p_data::text) > 200000 then
    raise exception 'too large';
  end if;
  update public.ireland_tracker
     set data = p_data, updated_at = now()
   where id = encode(sha256(convert_to(p_code, 'UTF8')), 'hex');
  get diagnostics n = row_count;
  return n > 0;
end;
$$;

-- Tiny call the GitHub keep-awake job uses so the free project isn't paused.
create or replace function public.tracker_ping()
returns boolean language sql security definer set search_path = public
as $$ select true; $$;

revoke all on function public.tracker_get(text)        from public;
revoke all on function public.tracker_save(text, jsonb) from public;
revoke all on function public.tracker_ping()           from public;
grant execute on function public.tracker_get(text)        to anon;
grant execute on function public.tracker_save(text, jsonb) to anon;
grant execute on function public.tracker_ping()           to anon;

-- Create the calendar. CHANGE THE PASSCODE HERE:
insert into public.ireland_tracker (id)
values (encode(sha256(convert_to('CHANGE-ME-to-your-passcode', 'UTF8')), 'hex'))
on conflict (id) do nothing;
