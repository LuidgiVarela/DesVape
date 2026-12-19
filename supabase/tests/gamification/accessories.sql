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
    ('rainbow_scarf', 'neck', 150),
    ('mirrored_glasses', 'face', 150),
    ('sport_glasses', 'face', 100),
    ('gold_chain', 'neck', 200),
    ('silver_chain', 'neck', 120),
    ('black_flat_cap', 'head', 75),
    ('red_backward_cap', 'head', 90),
    ('brazil_bucket_hat', 'head', 100),
    ('black_beanie', 'head', 30),
    ('dark_plaid_scarf', 'neck', 60),
    ('santa_hat', 'head', 45),
    ('reindeer_antlers', 'head', 75),
    ('santa_beard', 'beard', 60),
    ('cowboy_hat', 'head', 90),
    ('gamer_headset', 'head', 150),
    ('futuristic_visor', 'face', 225),
    ('wizard_hat', 'head', 300),
    ('iced_chain', 'neck', 450),
    ('space_helmet', 'head', 450)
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
  if jsonb_array_length(snapshot->'inventory') <> 33 or
     jsonb_array_length(snapshot->'catalog') <> 33 then
    raise exception 'Inventory or catalog count';
  end if;
  perform public.gamification_equip(gen_random_uuid(), 'head', 'santa_hat');
  snapshot := public.gamification_sync();
  if not (snapshot->'equipped') @> '{"head":"santa_hat","beard":"santa_beard"}' then
    raise exception 'Santa hat and beard must coexist';
  end if;
  begin
    perform public.gamification_equip(gen_random_uuid(), 'face', 'santa_beard');
    raise exception 'Beard in wrong slot';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'item_not_owned_or_wrong_category' then raise; end if;
  end;
  perform public.gamification_equip(gen_random_uuid(), 'beard', null);
  if not ((public.gamification_sync()->'equipped') @> '{"head":"santa_hat"}') or
     (public.gamification_sync()->'equipped') ? 'beard' then
    raise exception 'Unequipping the beard changed a different slot';
  end if;
end;
$$;
rollback;
