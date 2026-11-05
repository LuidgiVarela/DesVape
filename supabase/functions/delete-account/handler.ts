export interface DeletionBackend {
  user(token: string): Promise<{ id: string; apple: boolean } | null>;
  avatars(id: string): Promise<void>;
  account(id: string): Promise<void>;
}

// No ID is accepted from the body: identity always comes from validated Auth.
export async function deleteAccount(request: Request, backend: DeletionBackend) {
  const reply = (status: number, code: string) => Response.json({ code }, {
    status, headers: { "Cache-Control": "no-store" },
  });
  if (request.method !== "POST") return reply(405, "method_not_allowed");
  const match = /^Bearer\s+(\S+)$/i.exec(request.headers.get("Authorization") ?? "");
  if (!match) return reply(401, "unauthorized");
  let user;
  try { user = await backend.user(match[1]); }
  catch { return reply(503, "unavailable"); }
  if (!user) return reply(401, "unauthorized");
  const body = await request.json().catch(() => null);
  if (body?.confirmation !== "DELETE") return reply(400, "confirmation_required");
  if (user.apple) return reply(409, "apple_revocation_required");
  try { await backend.avatars(user.id); }
  catch { return reply(503, "avatar_cleanup_failed"); }
  try { await backend.account(user.id); }
  catch { return reply(503, "account_delete_failed"); }
  return reply(200, "deleted");
}
