-- Ejecutar SOLAMENTE en un proyecto Supabase nuevo de la ferretería.
-- No ejecutar sobre otras aplicaciones. Requiere cuentas creadas por administrador.
create extension if not exists pgcrypto;

create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 code text not null unique check(length(trim(code))>0),
 name text not null check(length(trim(name))>0),
 category text not null default 'Otros',
 brand text not null default '',
 measure text not null default '',
 unit text not null default 'unidad',
 supplier text not null default '',
 cost numeric(14,2) not null default 0 check(cost>=0),
 price numeric(14,2) not null default 0 check(price>=0),
 min_stock integer not null default 0 check(min_stock>=0),
 stock integer not null default 0 check(stock>=0),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);

create table if not exists public.stock_movements (
 id uuid primary key default gen_random_uuid(),
 request_id uuid not null unique,
 product_id uuid not null references public.products(id) on delete restrict,
 type text not null check(type in ('ingreso','devolucion','ajuste_entrada','ajuste_salida')),
 quantity integer not null check(quantity>0),
 note text not null default '',
 actor_id uuid not null references auth.users(id),
 created_at timestamptz not null default now()
);
create index if not exists idx_movements_product_date on public.stock_movements(product_id,created_at desc);

create or replace function public.set_product_updated_at() returns trigger
language plpgsql set search_path='' as $$
begin new.updated_at=now();return new;end;$$;
drop trigger if exists trg_products_updated on public.products;
create trigger trg_products_updated before update on public.products for each row execute function public.set_product_updated_at();

-- Un movimiento es la única forma de variar el stock: operación atómica y auditada.
create or replace function public.apply_stock_movement() returns trigger
language plpgsql security definer set search_path='' as $$
declare delta integer;
begin
 if auth.uid() is null then raise exception 'No autorizado';end if;
 new.actor_id:=auth.uid();
 delta:=case when new.type in ('ingreso','devolucion','ajuste_entrada') then new.quantity else -new.quantity end;
 update public.products set stock=stock+delta where id=new.product_id and stock+delta>=0;
 if not found then raise exception 'Producto inexistente o existencias insuficientes';end if;
 return new;
end;$$;
drop trigger if exists trg_apply_stock_movement on public.stock_movements;
create trigger trg_apply_stock_movement before insert on public.stock_movements
for each row execute function public.apply_stock_movement();

alter table public.products enable row level security;
alter table public.stock_movements enable row level security;

drop policy if exists product_read on public.products;
create policy product_read on public.products for select to authenticated using(true);
drop policy if exists product_insert on public.products;
create policy product_insert on public.products for insert to authenticated with check(stock=0);
drop policy if exists product_update on public.products;
create policy product_update on public.products for update to authenticated using(true) with check(true);
drop policy if exists movement_read on public.stock_movements;
create policy movement_read on public.stock_movements for select to authenticated using(true);
drop policy if exists movement_insert on public.stock_movements;
create policy movement_insert on public.stock_movements for insert to authenticated with check(actor_id=auth.uid());

revoke all on public.products from anon,authenticated;
revoke all on public.stock_movements from anon,authenticated;
grant select,insert on public.products to authenticated;
grant update(code,name,category,brand,measure,unit,supplier,cost,price,min_stock) on public.products to authenticated;
grant select,insert(product_id,type,quantity,note,request_id) on public.stock_movements to authenticated;

-- El trigger completa actor_id. Como RLS WITH CHECK se evalúa después del trigger,
-- queda auditada la identidad real. No existen permisos de borrar movimientos.
-- En Supabase > Database > Publications habilitar Realtime para products y stock_movements.
