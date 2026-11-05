import { createClient } from "npm:@supabase/supabase-js@2";
import { deleteAccount } from "./handler.ts";
import { removeAvatars } from "./avatar_cleanup.ts";

// Deploy with JWT gateway verification disabled ONLY because getUser below
// validates the bearer token online (also supports asymmetric signing keys).
// Never accept a user ID from the request body or expose admin credentials.
Deno.serve(async (request) => {
  const response = (status: number, code: string) =>
    Response.json({ code }, { status });
  const url = Deno.env.get("SUPABASE_URL");
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !key) return response(503, "unavailable");
  const admin = createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  return deleteAccount(request, {
    user: async (token) => {
      const { data, error } = await admin.auth.getUser(token);
      if (error || !data.user) return null;
      return { id: data.user.id, apple: data.user.identities?.some((i) => i.provider === "apple") ?? false };
    },
    avatars: async (id) => {
      await removeAvatars(id, async () => {
        const { data, error } = await admin.storage.from("avatars").list(id, { limit: 100 });
        if (error) throw error;
        if (!data) throw new Error("Missing storage response");
        return data;
      }, async (paths) => {
        const { error } = await admin.storage.from("avatars").remove(paths);
        if (error) throw error;
      });
    },
    account: async (id) => {
      // profiles.id references auth.users ON DELETE CASCADE.
      const { error: deleteError } = await admin.auth.admin.deleteUser(id, false);
      if (deleteError) throw deleteError;
    },
  });
});
