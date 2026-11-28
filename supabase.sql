-- Pega esto en Supabase > SQL Editor > New query > Run

create table if not exists public.reservas (
  gift_id    text primary key,          -- único: si se repite, la API responde 409
  created_at timestamptz not null default now()
);

alter table public.reservas enable row level security;

-- Cualquiera puede ver qué está reservado
create policy "ver reservas" on public.reservas
  for select to anon using (true);

-- Cualquiera puede reservar, pero solo ids de tu lista.
-- Si agregas un regalo nuevo en el HTML, añade aquí su id.
create policy "reservar" on public.reservas
  for insert to anon
  with check (gift_id in ('audifonos','teclado','lampara','powerbank',
                          'mousepad','hoodie','libro','planetario'));

-- Sin políticas de update ni delete: nadie puede deshacer una reserva desde la web.
-- Tú sí puedes desde el panel de Supabase (Table Editor > reservas).

grant select, insert on public.reservas to anon;
