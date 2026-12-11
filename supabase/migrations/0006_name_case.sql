-- Google returns some BISU names in ALL CAPS ("WENDELL JOTOJOT"). Store names in
-- Title Case so every screen shows "Wendell Jotojot" without per-screen fixes.

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if lower(coalesce(new.email, '')) not like '%@bisu.edu.ph' then
    raise exception 'Use your BISU account (@bisu.edu.ph)';
  end if;
  insert into public.profiles (id, email, full_name)
  values (new.id, lower(new.email),
          initcap(coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name')));
  return new;
end $$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

update public.profiles set full_name = initcap(full_name) where full_name is not null;
