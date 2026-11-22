-- BISU-only sign-in, enforced on the server (spec §9). Every new auth user must be
-- @bisu.edu.ph; they get a pending borrower profile until an admin approves them.

create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if lower(coalesce(new.email, '')) not like '%@bisu.edu.ph' then
    raise exception 'Use your BISU account (@bisu.edu.ph)';
  end if;
  insert into public.profiles (id, email, full_name)
  values (new.id, lower(new.email), coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'));
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();
