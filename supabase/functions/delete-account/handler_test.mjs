import { test } from 'node:test';
import assert from 'node:assert/strict';
import { deleteAccount } from './handler.ts';
import { removeAvatars } from './avatar_cleanup.ts';

function setup({ apple = false, failure, valid = true } = {}) {
  const calls = [];
  return { calls, backend: {
    async user(token) { assert.equal(token, 'fixture'); return valid ? { id: 'owner', apple } : null; },
    async avatars(id) { calls.push(['avatars', id]); if (failure === 'avatars') throw Error('private details'); },
    async account(id) { calls.push(['account', id]); if (failure === 'account') throw Error('private details'); },
  } };
}
const request = (body = { confirmation: 'DELETE', id: 'other-account' }) => new Request('https://example.test/delete', {
  method: 'POST', headers: { Authorization: 'Bearer fixture' }, body: JSON.stringify(body),
});

test('no avatar is a valid account deletion case', async () => {
  await removeAvatars('owner', async () => [], async () => assert.fail('nothing to remove'));
});
test('multiple batches and retries remove only owned flat paths', async () => {
  const pages = [[{ id: 'a', name: 'a.jpg' }], [{ id: 'b', name: 'b.jpg' }], []];
  const removed = [];
  await removeAvatars('owner', async () => pages.shift(), async (paths) => removed.push(...paths));
  assert.deepEqual(removed, ['owner/a.jpg', 'owner/b.jpg']);
});
test('unexpected nested folders and storage failures stop cleanup', async () => {
  await assert.rejects(removeAvatars('owner', async () => [{ id: null, name: 'folder' }], async () => assert.fail()));
  await assert.rejects(removeAvatars('owner', async () => [{ id: 'a', name: 'a.jpg' }], async () => { throw Error('storage'); }));
});

test('validated UID only, avatar before hard deletion/cascade', async () => {
  const { backend, calls } = setup();
  const response = await deleteAccount(request(), backend);
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { code: 'deleted' });
  assert.deepEqual(calls, [['avatars', 'owner'], ['account', 'owner']]);
});
test('method/token/confirmation are required and never erase', async () => {
  const { backend, calls } = setup();
  assert.equal((await deleteAccount(new Request('https://example.test'), backend)).status, 405);
  assert.equal((await deleteAccount(new Request('https://example.test', { method: 'POST' }), backend)).status, 401);
  assert.equal((await deleteAccount(request({}), backend)).status, 400);
  assert.deepEqual(calls, []);
});
test('invalid session never erases', async () => {
  const { backend, calls } = setup({ valid: false });
  assert.equal((await deleteAccount(request(), backend)).status, 401);
  assert.deepEqual(calls, []);
});
test('Apple is blocked before any destructive call', async () => {
  const { backend, calls } = setup({ apple: true });
  const response = await deleteAccount(request(), backend);
  assert.equal(response.status, 409);
  assert.deepEqual(await response.json(), { code: 'apple_revocation_required' });
  assert.deepEqual(calls, []);
});
for (const failure of ['avatars', 'account']) {
  test(`partial ${failure} error never reports success or leaks details`, async () => {
    const { backend, calls } = setup({ failure });
    const response = await deleteAccount(request(), backend);
    assert.equal(response.status, 503);
    assert.deepEqual(await response.json(), { code: failure === 'avatars' ? 'avatar_cleanup_failed' : 'account_delete_failed' });
    assert.equal(calls.length, failure === 'avatars' ? 1 : 2);
  });
}
