-- Close a borrow on the server when its last item comes back (spec §6.2 step 4).
-- The phone closes it locally too; this keeps the server right even when two admins
-- return different items of the same borrow.

create function public.close_borrow_when_returned() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.returned_at is not null and not exists (
    select 1 from public.borrow_items where borrow_id = new.borrow_id and returned_at is null
  ) then
    update public.borrows set status = 'closed' where id = new.borrow_id and status = 'open';
  end if;
  return new;
end $$;

create trigger close_borrow_when_returned after update of returned_at on public.borrow_items
  for each row execute function public.close_borrow_when_returned();

revoke execute on function public.close_borrow_when_returned() from public, anon, authenticated;
