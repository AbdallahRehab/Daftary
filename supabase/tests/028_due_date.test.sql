-- 028: due_on on money_transaction. sync_push writes it, a payload without
-- the key leaves it intact, an explicit null clears it, a malformed day is
-- rejected, and sync_pull_v2 emits it.
begin;
create extension if not exists pgtap with schema extensions;
select * from no_plan();

insert into auth.users (id, aud, role, email) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'authenticated', 'authenticated', 'a@example.test'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'authenticated', 'authenticated', 'b@example.test');

-- Push responses are kept here so later assertions can reference them.
create temp table r (k text primary key, v jsonb);
grant all on r to public;

create function pg_temp.login(p_uid uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_uid::text, 'role', 'authenticated')::text, true);
  perform set_config('role', 'authenticated', true);
end $$;

-- One operation envelope.
create function pg_temp.op(p_op_id text, p_type text, p_op text, p_id text, p_base bigint, p_payload jsonb)
returns jsonb language sql as $$
  select jsonb_build_object('op_id', p_op_id, 'entity_type', p_type, 'op_type', p_op,
                            'entity_id', p_id, 'base_revision', p_base, 'payload', p_payload)
$$;

-- Push a batch, store the response under p_key, return it.
create function pg_temp.push(p_key text, p_ops jsonb) returns jsonb language plpgsql as $$
declare v jsonb;
begin
  v := public.sync_push('d0d0d0d0-0000-4000-8000-000000000001', '1.2.0', 'android', p_ops);
  insert into r values (p_key, v) on conflict (k) do update set v = excluded.v;
  return v;
end $$;

create function pg_temp.res(p_key text, p_i int default 0) returns jsonb language sql as $$
  select v -> 'results' -> p_i from r where k = p_key
$$;

create function pg_temp.person(p_name text) returns jsonb language sql as $$
  select jsonb_build_object('name', p_name, 'normalized_name', lower(p_name),
    'phone_number', null, 'relationship_tag', null, 'notes', null, 'is_archived', false)
$$;

-- A v1.0.1-shaped transaction payload: no due_on key. Money arrives as
-- a STRING, as every client sends it.
create function pg_temp.tx(p_key text, p_amount text) returns jsonb language sql as $$
  select jsonb_build_object('person_id', 'p1', 'idempotency_key', p_key,
    'amount_minor', p_amount, 'currency_code', 'EGP', 'direction', 'given', 'kind', 'initialExchange',
    'occurred_at', '2026-10-06T09:12:00.000Z', 'occurred_on', '2026-10-06', 'tz_offset_minutes', 180,
    'note', null, 'edited_at', null, 'deleted_at', null,
    'occasion_id', null, 'counts_toward_balance', true, 'source', 'manual', 'ocr_scan_id', null,
    'client_created_at', '2026-10-06T09:12:03.120Z', 'client_updated_at', '2026-10-06T09:12:03.120Z')
$$;

-- The pulled row of one record, from sync_pull or sync_pull_v2 output.
create function pg_temp.pulled(p_page jsonb, p_type text, p_id text) returns jsonb language sql as $$
  select c -> 'row' from jsonb_array_elements(p_page -> 'changes') c
   where c ->> 'entity_type' = p_type and c -> 'row' ->> 'id' = p_id
$$;

select has_column('public', 'money_transactions', 'due_on', 'money_transactions.due_on exists');
select col_type_is('public', 'money_transactions', 'due_on', 'date', 'due_on is a date');
select col_is_null('public', 'money_transactions', 'due_on', 'due_on is nullable');
select col_hasnt_default('public', 'money_transactions', 'due_on', 'due_on has no default');

select pg_temp.login('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');

select pg_temp.push('create', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000001', 'person', 'upsert', 'p1', null, pg_temp.person('Ahmed')),
  pg_temp.op('00000000-0000-4000-8000-000000000002', 'money_transaction', 'upsert', 't1', null,
             pg_temp.tx('k1', '1000') || '{"due_on": "2026-11-01"}'),
  pg_temp.op('00000000-0000-4000-8000-000000000003', 'money_transaction', 'upsert', 't2', null,
             pg_temp.tx('k2', '1000'))));
select is(pg_temp.res('create', 1) ->> 'result', 'applied', 'a loan with a payback date: applied');
select is((select due_on from public.money_transactions where id = 't1'), '2026-11-01'::date, 'the date is stored');
select is((select due_on from public.money_transactions where id = 't2'), null, 'no key reads null');

select pg_temp.push('old_edit', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000004', 'money_transaction', 'upsert', 't1',
             (pg_temp.res('create', 1) ->> 'revision')::bigint,
             pg_temp.tx('k1', '1200') || '{"edited_at": "2026-10-07T10:00:00Z"}')));
select is(pg_temp.res('old_edit') ->> 'result', 'applied', 'an edit without the key: applied');
select is((select due_on from public.money_transactions where id = 't1'), '2026-11-01'::date, 'the date is kept');

select ok(pg_temp.pulled(public.sync_pull_v2(0, 500), 'money_transaction', 't1') ? 'due_on', 'sync_pull_v2 emits due_on');

select pg_temp.push('clear', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000005', 'money_transaction', 'upsert', 't1',
             (pg_temp.res('old_edit') ->> 'revision')::bigint,
             pg_temp.tx('k1', '1200') || '{"edited_at": "2026-10-08T10:00:00Z", "due_on": null}')));
select is(pg_temp.res('clear') ->> 'result', 'applied', 'clearing the date: applied');
select is((select due_on from public.money_transactions where id = 't1'), null, 'the date is cleared');

select pg_temp.push('bad', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000006', 'money_transaction', 'upsert', 't3', null,
             pg_temp.tx('k3', '1000') || '{"due_on": "soon"}')));
select is(pg_temp.res('bad') ->> 'result', 'rejected', 'a malformed day is rejected');

select * from finish();
rollback;
