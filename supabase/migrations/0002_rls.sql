-- Row Level Security (spec §9, Security).

create function public.is_approved() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and status = 'approved');
$$;

create function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and status = 'approved' and role = 'admin');
$$;

alter table public.profiles enable row level security;
alter table public.equipment enable row level security;
alter table public.borrows enable row level security;
alter table public.borrow_items enable row level security;

-- profiles: everyone reads their own row (needed for the pending screen); admins read and edit all.
create policy profiles_select on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));
create policy profiles_update on public.profiles for update to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()))
  with check (id = (select auth.uid()) or (select public.is_admin()));

-- Users may edit their own name and photo, never their own role or status.
create function public.guard_profile_update() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null and not public.is_admin()
     and (new.role is distinct from old.role or new.status is distinct from old.status
          or new.approved_by is distinct from old.approved_by or new.email is distinct from old.email) then
    raise exception 'Only an admin can change role or status';
  end if;
  return new;
end $$;
create trigger guard_profile_update before update on public.profiles
  for each row execute function public.guard_profile_update();

-- equipment: approved users read; admins write.
create policy equipment_select on public.equipment for select to authenticated
  using ((select public.is_approved()));
create policy equipment_write on public.equipment for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

-- borrows: borrowers read their own; admins read and write all.
create policy borrows_select on public.borrows for select to authenticated
  using ((select public.is_admin()) or (borrower_id = (select auth.uid()) and (select public.is_approved())));
create policy borrows_write on public.borrows for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy borrow_items_select on public.borrow_items for select to authenticated
  using ((select public.is_admin()) or exists (
    select 1 from public.borrows b
    where b.id = borrow_id and b.borrower_id = (select auth.uid()) and (select public.is_approved())));
create policy borrow_items_write on public.borrow_items for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

-- Which items are out, without saying who has them, so borrowers can grey out taken gear.
create view public.equipment_status with (security_barrier) as
  select e.id as equipment_id,
         exists (select 1 from public.borrow_items bi join public.borrows b on b.id = bi.borrow_id
                 where bi.equipment_id = e.id and bi.returned_at is null and b.status = 'open') as is_out
  from public.equipment e
  where public.is_approved();
revoke all on public.equipment_status from anon;
grant select on public.equipment_status to authenticated;

-- Storage: three private buckets.
insert into storage.buckets (id, name, public) values
  ('equipment-photos', 'equipment-photos', false),
  ('borrow-photos', 'borrow-photos', false),
  ('avatars', 'avatars', false);

create policy equipment_photos_read on storage.objects for select to authenticated
  using (bucket_id = 'equipment-photos' and (select public.is_approved()));
create policy equipment_photos_write on storage.objects for all to authenticated
  using (bucket_id = 'equipment-photos' and (select public.is_admin()))
  with check (bucket_id = 'equipment-photos' and (select public.is_admin()));

create policy borrow_photos_read on storage.objects for select to authenticated
  using (bucket_id = 'borrow-photos' and ((select public.is_admin()) or exists (
    select 1 from public.borrows b where b.photo_path = name and b.borrower_id = (select auth.uid()))));
create policy borrow_photos_write on storage.objects for all to authenticated
  using (bucket_id = 'borrow-photos' and (select public.is_admin()))
  with check (bucket_id = 'borrow-photos' and (select public.is_admin()));

-- Avatars: approved users see everyone's; each user writes only <their id>.jpg.
create policy avatars_read on storage.objects for select to authenticated
  using (bucket_id = 'avatars' and (select public.is_approved()));
create policy avatars_write on storage.objects for all to authenticated
  using (bucket_id = 'avatars' and name = (select auth.uid())::text || '.jpg')
  with check (bucket_id = 'avatars' and name = (select auth.uid())::text || '.jpg');
