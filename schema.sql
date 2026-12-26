-- T. S chat database setup for Supabase
-- Run this whole file in Supabase Dashboard > SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  created_at timestamptz not null default now(),
  constraint username_format check (username ~ '^[A-Za-z0-9_]{3,20}$')
);
create table if not exists public.friend_requests (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted')),
  created_at timestamptz not null default now(),
  constraint no_self_request check (sender_id <> receiver_id),
  constraint unique_friend_request unique(sender_id, receiver_id)
);
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index if not exists friend_requests_receiver_idx on public.friend_requests(receiver_id,status);
create index if not exists messages_pair_idx on public.messages(sender_id,receiver_id,created_at);

create or replace function public.create_profile_for_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare chosen text;
begin
  chosen := coalesce(new.raw_user_meta_data->>'username','user_'||substr(new.id::text,1,8));
  insert into public.profiles(id,username) values(new.id,chosen);
  return new;
end; $$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users
for each row execute procedure public.create_profile_for_new_user();

alter table public.profiles enable row level security;
alter table public.friend_requests enable row level security;
alter table public.messages enable row level security;

drop policy if exists "Signed-in users can search usernames" on public.profiles;
create policy "Signed-in users can search usernames" on public.profiles for select to authenticated using (true);
drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles for update to authenticated using (auth.uid()=id) with check (auth.uid()=id);

drop policy if exists "Participants can view requests" on public.friend_requests;
create policy "Participants can view requests" on public.friend_requests for select to authenticated using (auth.uid()=sender_id or auth.uid()=receiver_id);
drop policy if exists "Users can send requests" on public.friend_requests;
create policy "Users can send requests" on public.friend_requests for insert to authenticated with check (auth.uid()=sender_id and sender_id<>receiver_id);
drop policy if exists "Receiver can accept request" on public.friend_requests;
create policy "Receiver can accept request" on public.friend_requests for update to authenticated using (auth.uid()=receiver_id and status='pending') with check (auth.uid()=receiver_id and status='accepted');

create or replace function public.are_friends(a uuid,b uuid)
returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.friend_requests f where f.status='accepted'
 and ((f.sender_id=a and f.receiver_id=b) or (f.sender_id=b and f.receiver_id=a)));
$$;
drop policy if exists "Friends can read their messages" on public.messages;
create policy "Friends can read their messages" on public.messages for select to authenticated
using ((auth.uid()=sender_id or auth.uid()=receiver_id) and public.are_friends(sender_id,receiver_id));
drop policy if exists "Friends can send messages" on public.messages;
create policy "Friends can send messages" on public.messages for insert to authenticated
with check (auth.uid()=sender_id and public.are_friends(sender_id,receiver_id));

-- Enable Realtime for incoming messages.
do $$ begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null;
when undefined_object then null;
end $$;
