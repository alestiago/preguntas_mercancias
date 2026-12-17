import { connection } from "next/server";
import { fakeDirectory } from "../features/users/fakes";
import { Admin } from "../features/users/Admin";

export default async function Page() {
  await connection();
  // TODO(auth): Require a verified staff identity via IAP before reading live data.
  const now = Date.now();
  return <Admin accounts={fakeDirectory(now)} initialTime={now} />;
}
