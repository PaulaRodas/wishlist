-- Pega esto en Supabase > SQL Editor > New query > Run

create table if not exists public.reservas (
  gift_id    text primary key,
  token      text,
  created_at timestamptz not null default now()
);

alter table public.reservas add column if not exists token text;
alter table public.reservas enable row level security;

drop policy if exists "ver reservas" on public.reservas;
create policy "ver reservas" on public.reservas
  for select to anon using (true);

drop policy if exists "reservar" on public.reservas;
create policy "reservar" on public.reservas
  for insert to anon
  with check (
    gift_id in (
      'kit-barba','organizador-viaje','pijama','pesa-rusa','gafas-natacion','billetera',
      'tenis-crossfit','toyota-txl','iphone-18-pro-max','oura-ring','kit-renacer','tonico-romero__1',
      'tonico-romero__2','duo-rizos','navaja-barbera','perfume-maharjan','tenis-velez','libro-linux',
      'bolsas-vacio__1','bolsas-vacio__2','cuadro-magnetico'
    )
  );

create or replace function public.liberar_regalo(p_gift_id text, p_token text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  deleted_count integer;
begin
  delete from public.reservas
  where gift_id = p_gift_id and token = p_token;
  get diagnostics deleted_count = row_count;
  return deleted_count > 0;
end;
$$;

revoke all on function public.liberar_regalo(text, text) from public;
grant execute on function public.liberar_regalo(text, text) to anon;

grant select, insert on public.reservas to anon;
