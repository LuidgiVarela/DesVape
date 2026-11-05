type Avatar = { id: string | null; name: string };

export async function removeAvatars(
  id: string,
  list: () => Promise<Avatar[]>,
  remove: (paths: string[]) => Promise<void>,
) {
  // Flat uid/ layout used by the app. Bounded work, re-list page zero after
  // removal; a failed/partial request can safely retry the remaining objects.
  for (let batch = 0; batch <= 100; batch++) {
    const objects = await list();
    if (!objects.length) return;
    if (batch === 100) throw new Error("Cleanup limit");
    if (objects.some((o) => !o.id || !o.name || o.name.includes("/") || o.name === "." || o.name === "..")) {
      throw new Error("Unexpected avatar layout");
    }
    await remove(objects.map((o) => `${id}/${o.name}`));
  }
}
