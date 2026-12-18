-- =============================================================================
-- 0001 · Initial schema: enums, tables, constraints, indexes, updated_at triggers
-- Validation here is the SOURCE OF TRUTH; lib/core/utils/validators.dart mirrors
-- it for instant UI feedback (keep both in sync).
-- =============================================================================

create type public.user_role as enum ('admin', 'shop_owner');
create type public.shop_status as enum ('pending', 'approved', 'rejected');

-- Generic updated_at maintenance ----------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- profiles: one row per auth user, carries the ROLE ----------------------------
create table public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  role       public.user_role not null default 'shop_owner',
  email      text,
  created_at timestamptz not null default now()
);

comment on table public.profiles is
  'App-level user record. role is server-assigned (see handle_new_user); clients cannot write here.';

-- shops ----------------------------------------------------------------------
create table public.shops (
  id               uuid primary key default gen_random_uuid(),
  -- null for shops created by an admin on behalf of a business (no owner login)
  owner_id         uuid unique references public.profiles (id) on delete set null,
  owner_name       text not null check (char_length(btrim(owner_name)) between 2 and 80),
  shop_name        text not null check (char_length(btrim(shop_name)) between 2 and 100),
  -- Indian mobile in E.164: +91 followed by 10 digits starting 6-9
  mobile           text not null check (mobile ~ '^\+91[6-9][0-9]{9}$'),
  email            text not null check (
                     char_length(email) <= 254
                     and email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'
                   ),
  category         text not null check (category in (
                     'grocery', 'fruits_vegetables', 'meat_fish', 'bakery',
                     'dairy', 'restaurant', 'pharmacy', 'general_store'
                   )),
  address          text not null check (char_length(btrim(address)) between 10 and 300),
  zone             smallint not null check (zone between 1 and 6),
  photo_url        text check (photo_url is null or char_length(photo_url) <= 1024),
  latitude         double precision not null check (latitude between -90 and 90),
  longitude        double precision not null check (longitude between -180 and 180),
  status           public.shop_status not null default 'pending',
  is_active        boolean not null default false,
  rejection_reason text check (rejection_reason is null or char_length(rejection_reason) <= 300),
  reviewed_at      timestamptz,
  reviewed_by      uuid references public.profiles (id) on delete set null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  -- a shop can only be active once approved
  constraint shops_active_requires_approval check (not is_active or status = 'approved')
);

comment on column public.shops.is_active is
  'Admin on/off switch for an APPROVED shop. Active shop = status approved AND is_active.';

create index shops_status_idx        on public.shops (status);
create index shops_category_zone_idx on public.shops (category, zone);
create index shops_created_at_idx    on public.shops (created_at desc);

create trigger shops_set_updated_at
  before update on public.shops
  for each row execute function public.set_updated_at();

-- products -------------------------------------------------------------------
create table public.products (
  id            uuid primary key default gen_random_uuid(),
  shop_id       uuid not null references public.shops (id) on delete cascade,
  name          text not null check (char_length(btrim(name)) between 2 and 100),
  image_url     text check (image_url is null or char_length(image_url) <= 1024),
  category      text not null check (category in (
                  'vegetables', 'fruits', 'dairy_eggs', 'meat_fish', 'bakery',
                  'beverages', 'snacks', 'staples', 'personal_care',
                  'household', 'medicines', 'other'
                )),
  selling_price numeric(10, 2) not null check (selling_price > 0 and selling_price <= 1000000),
  -- optional discounted price; never above the selling price
  offer_price   numeric(10, 2) check (
                  offer_price is null or (offer_price > 0 and offer_price <= selling_price)
                ),
  unit          text not null check (unit in ('kg', 'gram', 'litre', 'ml', 'piece', 'dozen', 'packet')),
  quantity      numeric(10, 2) not null check (quantity >= 0 and quantity <= 1000000),
  description   text check (description is null or char_length(description) <= 1000),
  is_available  boolean not null default true,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create index products_shop_id_idx on public.products (shop_id);

create trigger products_set_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();
