-- Run this once in Supabase: SQL Editor -> New query -> Run
create or replace function reduce_stock(lines jsonb)
returns void language plpgsql as $$
declare l jsonb; cur numeric;
begin
  for l in select * from jsonb_array_elements(lines) loop
    select (data->>'stock')::numeric into cur from docs
      where collection = 'items' and id = l->>'id' for update;
    if cur is not null then
      if cur < (l->>'qty')::numeric then
        raise exception 'Not enough stock for %', l->>'name';
      end if;
      update docs set data = jsonb_set(data, '{stock}', to_jsonb(cur - (l->>'qty')::numeric))
        where collection = 'items' and id = l->>'id';
    end if;
  end loop;
end $$;
grant execute on function reduce_stock(jsonb) to anon, authenticated;
