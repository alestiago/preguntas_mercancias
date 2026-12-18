import { requireCurrentUser } from "../../lib/server/iap";

export default async function StaffLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  await requireCurrentUser();
  return children;
}
