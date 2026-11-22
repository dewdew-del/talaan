-- Security advisor fixes.

-- Replace the owner-rights view with a function that returns only the IDs of items that
-- are out, so borrowers can grey out taken gear without seeing who has it.
drop view public.equipment_status;

create function public.out_equipment_ids() returns setof uuid
language sql stable security definer set search_path = '' as $$
  select distinct bi.equipment_id
  from public.borrow_items bi join public.borrows b on b.id = bi.borrow_id
  where bi.returned_at is null and b.status = 'open' and public.is_approved();
$$;

-- Trigger functions are never called directly.
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.guard_profile_update() from public, anon, authenticated;

-- Signed-out callers get nothing; signed-in users need these for the RLS policies.
revoke execute on function public.is_approved() from public, anon;
revoke execute on function public.is_admin() from public, anon;
revoke execute on function public.out_equipment_ids() from public, anon;
grant execute on function public.is_approved() to authenticated;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.out_equipment_ids() to authenticated;
