type Config = { url: string; anon: string; service: string };

const headers = {
  "Cache-Control": "private, no-store",
  "CDN-Cache-Control": "no-store",
  "X-Content-Type-Options": "nosniff",
};

function failure(status: number) {
  return Response.json({ code: "avatar_unavailable" }, { status, headers });
}

// Resolve the path under the caller's RLS, including the active-session check.
// Never use caller-supplied paths or credentials for the privileged download.
export async function privateAvatar(
  request: Request,
  config: Config,
  send: typeof fetch = fetch,
) {
  if (request.method !== "POST") return failure(405);
  const authorization = request.headers.get("Authorization");
  if (!authorization || !/^Bearer \S+$/i.test(authorization)) return failure(401);
  if (!config.url || !config.anon || !config.service) return failure(503);
  const userHeaders = { apikey: config.anon, Authorization: authorization };
  const options = { redirect: "error", cache: "no-store" } as const;
  try {
    const user = await send(config.url + "/auth/v1/user", {
      ...options, headers: userHeaders,
    });
    if (!user.ok) return failure(user.status >= 500 ? 503 : 401);
    const { id } = await user.json();
    if (typeof id !== "string" || !/^[a-f0-9-]{36}$/.test(id)) return failure(401);
    const profile = async () => {
      const result = await send(
        config.url + "/rest/v1/profiles?select=avatar_path&id=eq." + id,
        { ...options, headers: userHeaders },
      );
      if (!result.ok) throw new Error("profile lookup failed");
      const rows = await result.json();
      return rows[0]?.avatar_path;
    };
    const path = await profile();
    if (typeof path !== "string" || !path.startsWith(id + "/") ||
        !/^[A-Za-z0-9_-]+\.png$/.test(path.slice(id.length + 1))) {
      return failure(404);
    }
    if (request.headers.get("X-Avatar-Path") !== path) return failure(409);
    const object = await send(
      config.url + "/storage/v1/object/avatars/" + path + "?cacheNonce=" + crypto.randomUUID(),
      {
        ...options,
        headers: { apikey: config.service, Authorization: "Bearer " + config.service },
      },
    );
    if (!object.ok) return failure(object.status === 404 ? 404 : 502);
    const bytes = await object.arrayBuffer();
    if (!bytes.byteLength || bytes.byteLength > 2097152) return failure(502);
    // Logout, deletion or replacement may have raced the Storage request.
    if (await profile() !== path) return failure(403);
    return new Response(bytes, {
      headers: { ...headers, "Content-Type": "application/octet-stream" },
    });
  } catch {
    return failure(503);
  }
}
