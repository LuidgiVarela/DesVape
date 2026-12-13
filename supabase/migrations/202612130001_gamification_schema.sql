-- Private, RPC-only data. The migration owner also owns the definer functions.
create schema gamification;
revoke all on schema gamification from public, anon, authenticated, service_role;

create table gamification.economy (
  singleton boolean primary key default true check (singleton),
  daily_coin_limit integer not null check (daily_coin_limit >= 0)
);

-- Each accepted step pays once. A puzzle step represents a distinct game per UTC day.
create table gamification.reward_rules (
  mission text primary key check (mission in ('puzzle_completed', 'pause_completed')),
  coins integer not null check (coins > 0),
  daily_steps integer not null check (daily_steps between 1 and
    case mission when 'pause_completed' then 1 else 4 end),
  enabled boolean not null default true
);

insert into gamification.economy (daily_coin_limit) values (15);
insert into gamification.reward_rules (mission, coins, daily_steps) values
  ('puzzle_completed', 5, 2),
  ('pause_completed', 5, 1);

-- Stable asset identifiers. Delisting stops sales but preserves owned items.
create table gamification.catalog (
  item_id text primary key check (item_id ~ '^[a-z][a-z0-9_]{0,63}$'),
  category text not null check (category ~ '^[a-z][a-z0-9_]{0,31}$'),
  display_name text not null check (char_length(btrim(display_name)) between 1 and 80),
  price integer not null check (price > 0),
  listed boolean not null default false,
  unique (item_id, category)
);

create table gamification.wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance integer not null default 0 check (balance >= 0),
  revision bigint not null default 0 check (revision >= 0)
);

-- Append-only for RPCs. Zero-delta equipment changes share the same replay namespace.
create table gamification.transactions (
  user_id uuid not null references gamification.wallets on delete cascade,
  request_id uuid not null,
  revision bigint not null check (revision > 0),
  operation text not null,
  arguments jsonb not null,
  delta integer not null,
  balance_after integer not null check (balance_after >= 0),
  occurred_at timestamptz not null,
  utc_day date generated always as ((occurred_at at time zone 'UTC')::date) stored,
  primary key (user_id, request_id),
  unique (user_id, revision),
  check ((operation = 'reward' and delta > 0)
      or (operation = 'purchase' and delta < 0)
      or (operation = 'equip' and delta = 0))
);

create unique index reward_step_once on gamification.transactions
  (user_id, utc_day, (arguments->>'mission'), (coalesce(arguments->>'game', '')))
  where operation = 'reward';
create unique index purchase_once on gamification.transactions
  (user_id, (arguments->>'item_id')) where operation = 'purchase';

create table gamification.inventory (
  user_id uuid not null references gamification.wallets on delete cascade,
  item_id text not null references gamification.catalog,
  acquired_at timestamptz not null,
  primary key (user_id, item_id)
);

create table gamification.equipped (
  user_id uuid not null,
  category text not null,
  item_id text not null,
  primary key (user_id, category),
  foreign key (user_id, item_id) references gamification.inventory on delete cascade,
  foreign key (item_id, category) references gamification.catalog(item_id, category)
);

create table gamification.daily_progress (
  user_id uuid not null references gamification.wallets on delete cascade,
  utc_day date not null,
  mission text not null references gamification.reward_rules,
  steps integer not null check (steps > 0),
  earned integer not null check (earned > 0),
  primary key (user_id, utc_day, mission)
);

-- No client policies: even accidental table grants must not open direct access.
alter table gamification.economy enable row level security;
alter table gamification.reward_rules enable row level security;
alter table gamification.catalog enable row level security;
alter table gamification.wallets enable row level security;
alter table gamification.transactions enable row level security;
alter table gamification.inventory enable row level security;
alter table gamification.equipped enable row level security;
alter table gamification.daily_progress enable row level security;
revoke all on all tables in schema gamification from public, anon, authenticated, service_role;
