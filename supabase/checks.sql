-- Talaan security checks. Run in the SQL editor (or execute_sql); each block
-- raises an exception if a rule is broken. Everything is rolled back at the end.
begin;

-- 1. A non-BISU email cannot sign up.
do $$
begin
  begin
    insert into auth.users (id, email, aud, role)
    values ('00000000-0000-0000-0000-0000000000a1', 'x@gmail.com', 'authenticated', 'authenticated');
    raise exception 'CHECK FAILED: gmail sign-up was allowed';
  exception when others then
    if sqlerrm like 'CHECK FAILED%' then raise; end if;
  end;
end $$;

-- 2. A BISU email gets a pending borrower profile.
insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000b1', 'Borrower@BISU.edu.ph', 'authenticated', 'authenticated', '{"full_name":"Test Borrower"}'),
  ('00000000-0000-0000-0000-0000000000b2', 'other@bisu.edu.ph',   'authenticated', 'authenticated', '{"full_name":"Other Borrower"}'),
  ('00000000-0000-0000-0000-0000000000c1', 'admin@bisu.edu.ph',   'authenticated', 'authenticated', '{"full_name":"Test Admin"}');

do $$
begin
  if not exists (select 1 from profiles where id = '00000000-0000-0000-0000-0000000000b1'
                 and status = 'pending' and role = 'borrower' and full_name = 'Test Borrower') then
    raise exception 'CHECK FAILED: new BISU user did not get a pending borrower profile';
  end if;
end $$;

update profiles set status = 'approved' where id in ('00000000-0000-0000-0000-0000000000b1', '00000000-0000-0000-0000-0000000000b2');
update profiles set status = 'approved', role = 'admin' where id = '00000000-0000-0000-0000-0000000000c1';
insert into equipment (id, name, category) values ('00000000-0000-0000-0000-0000000000e1', 'Test Camera', 'Camera');
insert into borrows (id, borrower_id, title, requested_at, handed_over_by)
values ('00000000-0000-0000-0000-0000000000f1', '00000000-0000-0000-0000-0000000000b2', 'Other event', now(), '00000000-0000-0000-0000-0000000000c1');
insert into borrow_items (borrow_id, equipment_id) values ('00000000-0000-0000-0000-0000000000f1', '00000000-0000-0000-0000-0000000000e1');

-- Act as the approved borrower b1.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-0000000000b1","role":"authenticated"}', true);

-- 3. A borrower cannot insert a borrow.
do $$
begin
  begin
    insert into borrows (id, borrower_id, title, requested_at, handed_over_by)
    values (gen_random_uuid(), '00000000-0000-0000-0000-0000000000b1', 'Sneaky', now(), '00000000-0000-0000-0000-0000000000b1');
    raise exception 'CHECK FAILED: borrower inserted a borrow';
  exception when others then
    if sqlerrm like 'CHECK FAILED%' then raise; end if;
  end;
end $$;

-- 4. A borrower sees only their own borrows, but does see that the item is out.
do $$
begin
  if exists (select 1 from borrows) then
    raise exception 'CHECK FAILED: borrower can see someone else''s borrow';
  end if;
  if not exists (select 1 from out_equipment_ids() id where id = '00000000-0000-0000-0000-0000000000e1') then
    raise exception 'CHECK FAILED: borrower cannot see that the item is out';
  end if;
end $$;

-- 5. A borrower cannot make themselves admin.
do $$
begin
  begin
    update profiles set role = 'admin' where id = '00000000-0000-0000-0000-0000000000b1';
    raise exception 'CHECK FAILED: borrower changed own role';
  exception when others then
    if sqlerrm like 'CHECK FAILED%' then raise; end if;
  end;
end $$;

-- Act as the admin.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-0000000000c1","role":"authenticated"}', true);

-- 6. An admin sees every borrow and can approve users.
do $$
begin
  if not exists (select 1 from borrows where id = '00000000-0000-0000-0000-0000000000f1') then
    raise exception 'CHECK FAILED: admin cannot see borrows';
  end if;
  update profiles set status = 'deactivated' where id = '00000000-0000-0000-0000-0000000000b2';
  if not found then raise exception 'CHECK FAILED: admin cannot change a profile'; end if;
end $$;

-- 7. Returning the last item closes the borrow on the server (0005_close_borrow.sql).
do $$
begin
  update borrow_items set returned_at = now()
  where borrow_id = '00000000-0000-0000-0000-0000000000f1' and equipment_id = '00000000-0000-0000-0000-0000000000e1';
  if (select status from borrows where id = '00000000-0000-0000-0000-0000000000f1') <> 'closed' then
    raise exception 'CHECK FAILED: last return did not close the borrow';
  end if;
end $$;

select 'ALL CHECKS PASSED' as result;
rollback;
