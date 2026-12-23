-- API公開対象外のスキーマに置き、アプリから直接読めないようにする。
create schema recipe_private;
revoke all on schema recipe_private from public;

-- IPアドレスを直接保存しないための、ハッシュ用の秘密の値。
create table recipe_private.secret (
  id boolean primary key default true check (id),
  salt text not null
);
insert into recipe_private.secret (salt) values (gen_random_uuid()::text || gen_random_uuid()::text);

create table recipe_private.usage (
  day date not null,
  client text not null,
  count integer not null,
  primary key (day, client)
);
alter table recipe_private.secret enable row level security;
alter table recipe_private.usage enable row level security;

create function recipe_private.consume(p_ip text, p_client_limit integer, p_total_limit integer)
returns boolean language plpgsql set search_path = '' as $$
declare
  today date := (now() at time zone 'utc')::date;
  hashed text;
begin
  select encode(sha256(convert_to(s.salt || '|' || today::text || '|' || p_ip, 'UTF8')), 'hex')
    into strict hashed from recipe_private.secret s;

  -- 全体の行を先に更新して順番待ちにし、同時アクセスでも上限を超えないようにする。
  insert into recipe_private.usage as u values (today, '*', 1)
    on conflict (day, client) do update set count = u.count + 1 where u.count < p_total_limit;
  if not found then return false; end if;

  insert into recipe_private.usage as u values (today, hashed, 1)
    on conflict (day, client) do update set count = u.count + 1 where u.count < p_client_limit;
  if not found then
    update recipe_private.usage set count = count - 1 where day = today and client = '*';
    return false;
  end if;

  delete from recipe_private.usage where day < today - 1;
  return true;
end;
$$;
revoke all on function recipe_private.consume(text, integer, integer) from public;
