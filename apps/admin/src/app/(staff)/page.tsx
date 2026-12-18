import { Admin } from "../../features/admin/Admin";
import { loadDirectory } from "../../features/users/directory";
import { dataSource } from "../../lib/server/environment";
import { requireCurrentUser } from "../../lib/server/iap";

export default async function Page({ searchParams }: PageProps<"/">) {
  const staff = await requireCurrentUser();
  const { user } = await searchParams;
  const now = Date.now();
  const directory = await loadDirectory(now, {
    profile: typeof user === "string" ? user : undefined,
  });
  return (
    <Admin
      directory={directory}
      initialTime={now}
      email={staff.email}
      provider={staff.provider}
      source={dataSource(process.env)}
    />
  );
}
