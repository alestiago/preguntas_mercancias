import { useState } from "react";
import { Select } from "@mantine/core";
import { IconFilter } from "@tabler/icons-react";
import { Search } from "../../components/controls";
import { sessionLabels } from "../users/format";
import { type Account, matches, normalize } from "../users/model";
import { DeviceTable } from "./DeviceTable";

export function DeviceDirectory({
  accounts,
  now,
  openAccount,
}: {
  accounts: Account[];
  now: number;
  openAccount: (account: Account) => void;
}) {
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("all");
  const rows = accounts
    .flatMap((owner) => owner.devices.map((device) => ({ owner, device })))
    .filter(
      ({ owner, device }) =>
        (status === "all" || status === device.session) &&
        (matches(owner, search) ||
          normalize(device.name + " " + device.platform).includes(
            normalize(search.trim()),
          )),
    );
  return (
    <section className="panel">
      <div className="filters">
        <Search
          value={search}
          onChange={setSearch}
          placeholder="Buscar por dispositivo o usuario"
        />
        <Select
          aria-label="Filtrar por sesión"
          leftSection={<IconFilter size={16} />}
          value={status}
          allowDeselect={false}
          onChange={(value) => setStatus(value ?? "all")}
          data={[
            { value: "all", label: "Todas las sesiones" },
            ...Object.entries(sessionLabels).map(([value, label]) => ({
              value,
              label,
            })),
          ]}
        />
      </div>
      <DeviceTable rows={rows} now={now} openAccount={openAccount} />
    </section>
  );
}
