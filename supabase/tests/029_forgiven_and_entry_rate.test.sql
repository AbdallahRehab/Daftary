-- 029: is_forgiven on money_transaction, rate_micros and rate_currency_code on
-- finance_entry. sync_push writes them, a payload without the keys leaves
-- them intact, half a rate is rejected, and sync_pull_v2 emits them.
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
  v := public.sync_push('d0d0d0d0-0000-4000-8000-000000000001', '1.4.0', 'android', p_ops);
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

-- A v1.0.1-shaped transaction payload: none of 029's keys. Money arrives as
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

create function pg_temp.entry(p_key text) returns jsonb language sql as $$
  select jsonb_build_object('category_id', 'c1', 'idempotency_key', p_key, 'type', 'expense',
    'amount_minor', '1000', 'currency_code', 'USD',
    'occurred_at', '2026-10-06T09:12:00.000Z', 'occurred_on', '2026-10-06', 'tz_offset_minutes', 180,
    'note', null, 'edited_at', null, 'deleted_at', null,
    'client_created_at', '2026-10-06T09:12:03.120Z', 'client_updated_at', '2026-10-06T09:12:03.120Z')
$$;

select pg_temp.login('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');

select pg_temp.push('create', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000001', 'person', 'upsert', 'p1', null, pg_temp.person('Ahmed')),
  pg_temp.op('00000000-0000-4000-8000-000000000002', 'finance_category', 'upsert', 'c1', null,
             '{"name": "Travel", "normalized_name": "travel", "type": "expense", "icon_key": "travel", "is_default": false, "is_archived": false}'),
  pg_temp.op('00000000-0000-4000-8000-000000000003', 'money_transaction', 'upsert', 't1', null,
             pg_temp.tx('k1', '1000') || '{"kind": "repayment", "direction": "received", "is_forgiven": true}'),
  pg_temp.op('00000000-0000-4000-8000-000000000004', 'money_transaction', 'upsert', 't2', null, pg_temp.tx('k2', '1000')),
  pg_temp.op('00000000-0000-4000-8000-000000000005', 'finance_entry', 'upsert', 'e1', null,
             pg_temp.entry('ek1') || '{"rate_micros": 48500000, "rate_currency_code": "EGP"}'),
  pg_temp.op('00000000-0000-4000-8000-000000000006', 'finance_entry', 'upsert', 'e2', null, pg_temp.entry('ek2'))));

select is(pg_temp.res('create', 2) ->> 'result', 'applied', 'a forgiven repayment: applied');
select is((select is_forgiven from public.money_transactions where id = 't1'), true, 'the mark is stored');
select is((select is_forgiven from public.money_transactions where id = 't2'), null, 'no key reads null');
select is(pg_temp.res('create', 4) ->> 'result', 'applied', 'an entry with its rate: applied');
select is((select rate_micros from public.finance_entries where id = 'e1'), 48500000::bigint, 'the rate is stored');
select is(pg_temp.res('create', 5) ->> 'result', 'applied', 'an entry without the keys: applied');

select pg_temp.push('old_edit', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000007', 'finance_entry', 'upsert', 'e1',
             (pg_temp.res('create', 4) ->> 'revision')::bigint,
             pg_temp.entry('ek1') || '{"edited_at": "2026-10-07T10:00:00Z"}')));
select is(pg_temp.res('old_edit') ->> 'result', 'applied', 'an edit without the keys: applied');
select is((select rate_currency_code from public.finance_entries where id = 'e1'), 'EGP', 'the rate is kept');

select ok(pg_temp.pulled(public.sync_pull_v2(0, 500), 'finance_entry', 'e1') ? 'rate_micros', 'sync_pull_v2 emits the rate');
select ok(pg_temp.pulled(public.sync_pull_v2(0, 500), 'money_transaction', 't1') ? 'is_forgiven', 'sync_pull_v2 emits the mark');

select pg_temp.push('clear', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000008', 'finance_entry', 'upsert', 'e1',
             (pg_temp.res('old_edit') ->> 'revision')::bigint,
             pg_temp.entry('ek1') || '{"currency_code": "EGP", "edited_at": "2026-10-08T10:00:00Z", "rate_micros": null, "rate_currency_code": null}')));
select is(pg_temp.res('clear') ->> 'result', 'applied', 'dropping the rate: applied');
select is((select rate_micros from public.finance_entries where id = 'e1'), null, 'the rate is gone');

select pg_temp.push('half', jsonb_build_array(
  pg_temp.op('00000000-0000-4000-8000-000000000009', 'finance_entry', 'upsert', 'e3', null,
             pg_temp.entry('ek3') || '{"rate_micros": 48500000}')));
select is(pg_temp.res('half') ->> 'result', 'rejected', 'a rate without its currency is rejected');

select * from finish();
rollback;
