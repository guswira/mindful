-- Mindful — full Supabase schema. Run in the SQL editor of a new project.
-- Existing projects: see "Migrations" at the bottom.

-- Journal ---------------------------------------------------------------
create table journal_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  date date not null, title text, body text not null,
  mood text, photo_urls text[],
  type text not null default 'review',  -- 'review' | 'plan' | 'gratitude'
  sync_status text default 'synced',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Routines (habits) -----------------------------------------------------
create table habits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  name text not null, icon text not null, color text not null,
  reminder_days int[], reminder_time time, actions jsonb,
  tags jsonb,                    -- [{id, label}], e.g. Heavy / Easy
  created_at timestamptz default now(), archived boolean default false
);
create table habit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  habit_id uuid references habits not null,  -- no cascade: app deletes logs first
  date date not null, completed_action_id text, note text,
  tags jsonb,                    -- {tagId: count}, e.g. {"<easy>": 3}
  sync_status text default 'synced',
  created_at timestamptz default now(),
  unique(habit_id, date)
);

-- Tasks -----------------------------------------------------------------
create table tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  name text not null, is_completed boolean default false,
  due_date date, reminder_at timestamptz, checkboxes jsonb,
  sync_status text default 'synced',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Money -----------------------------------------------------------------
create table budget_settings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  budget_type text not null default 'monthly',  -- daily|weekly|monthly|yearly
  amount numeric(12,2) not null default 0,
  currency text not null default 'USD',
  updated_at timestamptz default now(),
  unique(user_id, budget_type)
);
create table money_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  type text not null,            -- 'spending' | 'income'
  amount numeric(12,2) not null,
  category text not null,
  note text,
  budget_period text,            -- null (everyday) | weekly | monthly | yearly
  date date not null default current_date,
  visibility text not null default 'private',  -- 'shared' | 'private'
  sync_status text default 'synced',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Linked partner. Written only by the security-definer functions below.
create table money_links (       -- one row per side: A→B and B→A
  user_id uuid primary key references auth.users on delete cascade,
  partner_id uuid not null references auth.users on delete cascade,
  partner_name text,
  partner_email text,
  created_at timestamptz default now()
);
create table money_link_invites (
  code text primary key,         -- 8 hex chars, shown as A1B2-C3D4
  user_id uuid not null references auth.users on delete cascade,
  expires_at timestamptz not null
);

-- AI Lab ----------------------------------------------------------------
create table food_scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  food_name text, calories int,
  protein numeric(6,1), carbs numeric(6,1), fat numeric(6,1), fiber numeric(6,1),
  confidence text, note text, raw_response text,
  scanned_at timestamptz default now()
);

-- Exercise --------------------------------------------------------------
create table breathing_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  exercise text not null,          -- BreathingExercise JsonValue
  started_at timestamptz not null,
  duration_seconds int not null,
  cycles int not null default 0,
  best_hold_seconds int,           -- hold test only
  sync_status text default 'synced',
  created_at timestamptz default now()
);

-- Row level security ----------------------------------------------------
alter table journal_entries enable row level security;
alter table habits enable row level security;
alter table habit_logs enable row level security;
alter table tasks enable row level security;
alter table budget_settings enable row level security;
alter table money_entries enable row level security;
alter table money_links enable row level security;
alter table money_link_invites enable row level security;
alter table food_scans enable row level security;
alter table breathing_sessions enable row level security;

create policy "own" on journal_entries for all using (auth.uid()=user_id);
create policy "own" on habits for all using (auth.uid()=user_id);
create policy "own" on habit_logs for all using (auth.uid()=user_id);
create policy "own" on tasks for all using (auth.uid()=user_id);
create policy "own" on budget_settings for all using (auth.uid()=user_id);
create policy "own" on money_entries for all using (auth.uid()=user_id);
create policy "own" on breathing_sessions for all using (auth.uid()=user_id);
create policy "users own food scans" on food_scans for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own link" on money_links for select using (auth.uid()=user_id);

-- The partner may read shared spending created since the link was made
-- (so a later partner never sees what was shared with an earlier one).
create policy "partner shared spending" on money_entries for select using (
  visibility = 'shared' and type = 'spending' and exists (
    select 1 from money_links l
    where l.user_id = auth.uid() and l.partner_id = money_entries.user_id
      and money_entries.created_at >= l.created_at));

-- Partner link functions ------------------------------------------------
create or replace function create_money_link_invite() returns json
language plpgsql security definer set search_path = public as $$
declare new_code text := upper(substr(md5(gen_random_uuid()::text), 1, 8));
        expires timestamptz := now() + interval '10 minutes';
begin
  if auth.uid() is null then raise exception 'not_signed_in'; end if;
  delete from money_link_invites i
    where i.user_id = auth.uid() or i.expires_at < now();
  insert into money_link_invites (code, user_id, expires_at)
    values (new_code, auth.uid(), expires);
  return json_build_object('code', new_code, 'expires_at', expires);
end $$;

create or replace function accept_money_link(invite_code text) returns json
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); inviter uuid;
        my_name text; my_email text; their_name text; their_email text;
begin
  if me is null then raise exception 'not_signed_in'; end if;
  select i.user_id into inviter from money_link_invites i
    where i.code = upper(replace(invite_code, '-', ''))
      and i.expires_at > now();
  if inviter is null then raise exception 'invite_invalid'; end if;
  if inviter = me then raise exception 'invite_own'; end if;
  if exists (select 1 from money_links where user_id in (me, inviter)) then
    raise exception 'already_linked';
  end if;
  select coalesce(u.raw_user_meta_data->>'full_name',
                  u.raw_user_meta_data->>'name', u.email), u.email
    into my_name, my_email from auth.users u where u.id = me;
  select coalesce(u.raw_user_meta_data->>'full_name',
                  u.raw_user_meta_data->>'name', u.email), u.email
    into their_name, their_email from auth.users u where u.id = inviter;
  insert into money_links (user_id, partner_id, partner_name, partner_email)
    values (me, inviter, their_name, their_email),
           (inviter, me, my_name, my_email);
  delete from money_link_invites i where i.user_id = inviter;
  return json_build_object('partner_id', inviter);
end $$;

create or replace function unlink_money_partner() returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); other uuid;
begin
  select l.partner_id into other from money_links l where l.user_id = me;
  delete from money_links l where l.user_id = me or l.user_id = other;
end $$;

revoke execute on function create_money_link_invite() from public, anon;
revoke execute on function accept_money_link(text) from public, anon;
revoke execute on function unlink_money_partner() from public, anon;
grant execute on function create_money_link_invite() to authenticated;
grant execute on function accept_money_link(text) to authenticated;
grant execute on function unlink_money_partner() to authenticated;

-- Migrations (existing projects) ----------------------------------------
-- alter table journal_entries add column type text not null default 'review';
-- alter table habits add column tags jsonb;
-- alter table habit_logs add column tags jsonb;
-- alter table money_entries add column budget_period text;
-- alter table money_entries add column visibility text not null default 'private';
-- drop any check constraint on budget_settings.budget_type that only allows
--   'monthly' | 'daily'; then create money_links / money_link_invites, the
--   partner policy and functions above.

-- Mindful moments (SPEC.md) ----------------------------------------------
-- Migration for an existing project: run this block on its own.
create table if not exists mood_checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  weather text not null,           -- InnerWeather json name
  tags text[] not null default '{}',
  note text,
  checked_at timestamptz not null,
  sync_status text default 'synced',
  created_at timestamptz default now()
);

create table if not exists daily_intentions (
  user_id uuid references auth.users not null,
  day date not null,               -- local date the word is for
  word text not null,
  reflection text,                 -- lived | partly | not_today
  sync_status text default 'synced',
  updated_at timestamptz default now(),
  primary key (user_id, day)
);

alter table mood_checkins enable row level security;
alter table daily_intentions enable row level security;
create policy "own" on mood_checkins for all using (auth.uid()=user_id);
create policy "own" on daily_intentions for all using (auth.uid()=user_id);

-- Mindful spending (SPEC.md Money) — run on its own for an existing
-- project. One row per tagged spending entry; goes with the entry.
create table if not exists spending_moods (
  entry_id uuid primary key references money_entries(id) on delete cascade,
  user_id uuid references auth.users not null,
  need text,                       -- need | want | impulse
  weather text,                    -- InnerWeather json name
  sync_status text default 'synced',
  updated_at timestamptz default now()
);
alter table spending_moods enable row level security;
create policy "own" on spending_moods for all using (auth.uid()=user_id);

-- Mindful eating (SPEC.md AI Lab) — run on its own for an existing
-- project. "How hungry were you?" per saved scan; goes with the scan.
create table if not exists meal_hunger (
  scan_id uuid primary key references food_scans(id) on delete cascade,
  user_id uuid references auth.users not null,
  hunger text not null,            -- starving | hungry | peckish | not_hungry
  created_at timestamptz default now()
);
alter table meal_hunger enable row level security;
create policy "own" on meal_hunger for all using (auth.uid()=user_id);
