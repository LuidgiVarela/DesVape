import { test } from "node:test";
import assert from "node:assert/strict";
import { privateAvatar } from "./handler.ts";

const config = { url: "https://example.test", anon: "public", service: "internal" };
const id = "00000000-0000-4000-8000-000000000001";
const path = id + "/123.png";

async function invoke({ expected = path, before = path, after = before,
    auth = 200, storage = 200, method = "POST", token = "Bearer owner" } = {}) {
  const calls = [];
  let reads = 0;
  const request = new Request("https://example.test/private-avatar", {
    method, headers: { Authorization: token, "X-Avatar-Path": expected },
  });
  const result = await privateAvatar(request, config, async (url, options) => {
    calls.push({ url: new URL(url), ...options });
    if (url.includes("/auth/")) return Response.json({ id }, { status: auth });
    if (url.includes("/rest/")) {
      const avatar = reads++ === 0 ? before : after;
      return Response.json(avatar ? [{ avatar_path: avatar }] : []);
    }
    return new Response("private image", { status: storage });
  });
  assert.equal(result.headers.get("cache-control"), "private, no-store");
  assert.equal(result.headers.get("cdn-cache-control"), "no-store");
  assert.equal(result.headers.has("location"), false);
  if (!result.ok) assert.deepEqual(await result.json(), { code: "avatar_unavailable" });
  return { calls, result };
}

test("an owner gets bytes, with separate credentials and a fresh Storage request", async () => {
  const { calls, result } = await invoke();
  assert.equal(result.status, 200);
  assert.equal(await result.text(), "private image");
  assert.deepEqual(calls.map(c => c.url.pathname), [
    "/auth/v1/user", "/rest/v1/profiles", "/storage/v1/object/avatars/" + path, "/rest/v1/profiles",
  ]);
  for (const [index, c] of calls.entries()) {
    assert.equal(c.redirect, "error");
    assert.equal(c.cache, "no-store");
    assert.deepEqual(c.headers, index === 2
      ? { apikey: "internal", Authorization: "Bearer internal" }
      : { apikey: "public", Authorization: "Bearer owner" });
    if (index === 1 || index === 3) assert.equal(c.url.searchParams.get("id"), "eq." + id);
  }
  assert.ok(calls[2].url.searchParams.get("cacheNonce"));
  assert.notEqual((await invoke()).calls[2].url.href, calls[2].url.href);
});

test("invalid credentials, absent or foreign profiles and stale paths never reach Storage", async () => {
  for (const [params, status] of [
    [{ method: "GET" }, 405], [{ token: "" }, 401], [{ auth: 403 }, 401],
    [{ before: null }, 404], [{ before: "someone/123.png" }, 404],
    [{ before: id + "/../123.png" }, 404], [{ before: id + "/123.png?x" }, 404],
    [{ expected: id + "/old.png" }, 409],
  ]) {
    const { result, calls } = await invoke(params);
    assert.equal(result.status, status);
    assert.ok(calls.every(c => c.headers.apikey === "public"));
  }
});

test("revocation, deletion, replacement or a Storage error withhold the bytes", async () => {
  assert.equal((await invoke({ after: null })).result.status, 403);
  assert.equal((await invoke({ after: id + "/new.png" })).result.status, 403);
  assert.equal((await invoke({ storage: 500 })).result.status, 502);
});
