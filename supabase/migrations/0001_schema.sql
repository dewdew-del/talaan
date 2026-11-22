-- Talaan tables (spec §9). IDs for borrows come from the phone, so no defaults there.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null unique,
  full_name text,
  avatar_path text,
  role text not null default 'borrower' check (role in ('borrower', 'admin')),
  status text not null default 'pending' check (status in ('pending', 'approved', 'deactivated')),
  approved_by uuid references public.profiles (id),
  approved_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.equipment (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text,
  photo_path text,
  status text not null default 'available' check (status in ('available', 'repair', 'retired')),
  created_at timestamptz not null default now()
);

create table public.borrows (
  id uuid primary key,
  borrower_id uuid not null references public.profiles (id),
  title text not null check (length(trim(title)) > 0),
  requested_at timestamptz not null,
  handed_over_at timestamptz not null default now(),
  handed_over_by uuid not null references public.profiles (id),
  photo_path text,
  status text not null default 'open' check (status in ('open', 'closed'))
);

create table public.borrow_items (
  borrow_id uuid not null references public.borrows (id) on delete cascade,
  equipment_id uuid not null references public.equipment (id),
  returned_at timestamptz,
  returned_to uuid references public.profiles (id),
  condition text check (condition in ('ok', 'damaged', 'missing_parts')),
  note text,
  primary key (borrow_id, equipment_id)
);

create index borrow_items_out_idx on public.borrow_items (equipment_id) where returned_at is null;
create index borrows_borrower_idx on public.borrows (borrower_id);
