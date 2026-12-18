import { useState } from "react";
import { IconArrowDown, IconArrowUp, IconDevices } from "@tabler/icons-react";
import { UserAvatar } from "../../components/controls";
import {
  formatDate,
  productLabel,
  relativeTime,
  sessionLabels,
} from "../users/format";
import {
  type Account,
  type Device,
  mostRecentFirst,
  recentlyActive,
} from "../users/model";
import { Hardware } from "./Hardware";

export type DeviceRow = { device: Device; owner: Account };

/** With `openAccount`, rows show their owner and link to the profile. */
export function DeviceTable({
  rows,
  now,
  openAccount,
}: {
  rows: DeviceRow[];
  now: number;
  openAccount?: (account: Account) => void;
}) {
  const [newest, setNewest] = useState(true);
  const Arrow = newest ? IconArrowDown : IconArrowUp;
  const sorted = rows.toSorted(
    (a, b) => mostRecentFirst(a.device, b.device) * (newest ? 1 : -1),
  );

  if (!rows.length)
    return (
      <div className="empty" role="status">
        <IconDevices size={32} />
        No hay dispositivos que mostrar.
      </div>
    );
  return (
    <table className="devices">
      <thead>
        <tr>
          <th>Dispositivo</th>
          {openAccount && <th>Usuario</th>}
          <th>Primer uso</th>
          <th aria-sort={newest ? "descending" : "ascending"}>
            <button onClick={() => setNewest(!newest)}>
              Última actividad <Arrow size={14} />
            </button>
          </th>
          <th>Sesión</th>
        </tr>
      </thead>
      <tbody>
        {sorted.map(({ device, owner }) => (
          <tr key={owner.uid + device.key}>
            <td>
              <div className="machine">
                <Hardware kind={device.kind} />
                <div>
                  <strong>{device.name}</strong>
                  <small>
                    {device.platform} · {productLabel(device.bankId)}
                  </small>
                </div>
              </div>
            </td>
            {openAccount && (
              <td className="owner">
                <button onClick={() => openAccount(owner)}>
                  <UserAvatar user={owner} size={29} />
                  {owner.name}
                </button>
              </td>
            )}
            <td className="first" data-label="Primer uso">
              {formatDate(device.firstSeen)}
            </td>
            <td className="activity" data-label="Última actividad">
              <div>
                <span
                  className={recentlyActive(device, now) ? "recent" : undefined}
                >
                  {relativeTime(device.lastActive, now)}
                </span>
                <small>{formatDate(device.lastActive, true)}</small>
              </div>
            </td>
            <td className="status">
              <span className={"pill " + device.session}>
                {sessionLabels[device.session]}
              </span>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
