/**
 * Where accounts come from. Real mode always reads the deployed project.
 * Fake mode uses in-memory fixtures, or the local emulators when asked.
 * Callers authenticate staff first, which refuses fake mode outside development.
 */
export type DataSource = "fixtures" | "emulator" | "firebase";

export function dataSource(
  env: Record<string, string | undefined>,
): DataSource {
  if (env.REPASAR_ADMIN_MODE === "real") return "firebase";
  return env.REPASAR_ADMIN_DATA === "emulator" ? "emulator" : "fixtures";
}
