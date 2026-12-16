begin;
select 'gamification_test_sandbox'::regnamespace;
set local plpgsql.check_asserts = on;
insert into auth.users(id) values ('00000000-0000-4000-8000-000000000011');
insert into storage.objects values ('unrelated','other');
grant insert,delete on storage.objects to authenticated;
create policy mock_insert on storage.objects for insert to authenticated
  with check (split_part(name,'/',1)=auth.uid()::text);
create policy mock_delete on storage.objects for delete to authenticated
  using (split_part(name,'/',1)=auth.uid()::text);
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-4000-8000-000000000011';
do $$
declare
  op text;
  path text := auth.uid()::text || '/123.png';
begin
  perform set_config('storage.operation','storage.object.upload',true);
  insert into storage.objects values ('avatars',path);
  begin
    insert into storage.objects values ('avatars',auth.uid()::text || '/nested/avatar.png');
    raise exception 'unexpected folder';
  exception when insufficient_privilege then null; end;
  perform set_config('storage.operation','storage.object.sign_upload_url',true);
  begin
    insert into storage.objects values ('avatars',path);
    raise exception 'signed upload allowed';
  exception when insufficient_privilege then null; end;
  foreach op in array array['','storage.object.get_authenticated','storage.object.sign',
    'storage.object.sign_many','storage.object.list','storage.s3.object.get'] loop
    perform set_config('storage.operation',op,true);
    assert (select array_agg(bucket_id) from storage.objects)=array['unrelated'];
  end loop;
  perform set_config('storage.operation','storage.object.delete_many',true);
  assert (select count(*) from storage.objects where name=path)=1;
  perform set_config('test.session_id','',true);
  assert not exists (select from storage.objects where name=path);
  perform set_config('test.session_id',auth.uid()::text,true);
  delete from storage.objects where name=path;
  assert found;
end;
$$;
rollback;
