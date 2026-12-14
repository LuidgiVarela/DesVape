begin;
select 'gamification_test_sandbox'::regnamespace;
insert into auth.users (id) values ('00000000-0000-4000-8000-000000000055');
insert into gamification.wallets (user_id, balance)
values ('00000000-0000-4000-8000-000000000055', 5000);
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-4000-8000-000000000055';

do $$
declare
  item record;
  snapshot jsonb;
  remaining integer := 5000;
begin
  for item in select * from (values
    ('pink_beanie', 'head', 30), ('sunglasses', 'face', 45), ('scarf', 'neck', 60),
    ('lilac_beanie', 'head', 30),
    ('blue_cap', 'head', 60),
    ('duck_hat', 'head', 100),
    ('pink_bow', 'head', 45),
    ('gold_crown', 'head', 300),
    ('heart_glasses', 'face', 75),
    ('round_glasses', 'face', 60),
    ('pink_scarf', 'neck', 60),
    ('lilac_scarf', 'neck', 60),
    ('bow_tie', 'neck', 75),
    ('heart_necklace', 'neck', 120),
    ('rainbow_scarf', 'neck', 150)
  ) as expected(id, category, price) loop
    perform public.gamification_purchase(gen_random_uuid(), item.id, item.price);
    perform public.gamification_equip(gen_random_uuid(), item.category, item.id);
    remaining := remaining - item.price;
    snapshot := public.gamification_sync();
    if snapshot->'equipped'->>item.category is distinct from item.id or
       (snapshot->>'balance')::integer <> remaining then
      raise exception 'Unexpected purchase or equipment for %', item.id;
    end if;
  end loop;
  if jsonb_array_length(snapshot->'inventory') <> 15 then raise exception 'Inventory'; end if;
end;
$$;
rollback;
