-- ============================================
-- MRKTFOX Client Portal — database schema
-- Supabase SQL Editor mein paste karke Run karna hai
-- ============================================

-- 1. Client profiles (login karne wale clients)
create table if not exists profiles (
  id uuid primary key references auth.users on delete cascade,
  email text,
  name text,
  company text,
  created_at timestamptz not null default now()
);
alter table profiles enable row level security;
create policy "read own profile"   on profiles for select using (auth.uid() = id);
create policy "insert own profile" on profiles for insert with check (auth.uid() = id);
create policy "update own profile" on profiles for update using (auth.uid() = id);

-- 2. Reports (aapki team har client ke liye monthly report publish karegi)
create table if not exists reports (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references profiles on delete cascade,
  title text not null,
  summary text,
  file_url text,
  published_at timestamptz not null default now()
);
alter table reports enable row level security;
create policy "clients read own reports" on reports for select using (auth.uid() = client_id);

-- 3. Messages (account manager <-> client)
create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references profiles on delete cascade,
  sender text not null check (sender in ('client','team')),
  body text not null,
  created_at timestamptz not null default now()
);
alter table messages enable row level security;
create policy "clients read own messages"   on messages for select using (auth.uid() = client_id);
create policy "clients send own messages"   on messages for insert with check (auth.uid() = client_id and sender = 'client');

-- 4. Campaign status (dashboard stat cards ke liye)
create table if not exists campaign_status (
  client_id uuid primary key references profiles on delete cascade,
  status text not null default 'Active',
  leads_this_month int not null default 0,
  next_review_date date,
  updated_at timestamptz not null default now()
);
alter table campaign_status enable row level security;
create policy "clients read own status" on campaign_status for select using (auth.uid() = client_id);
