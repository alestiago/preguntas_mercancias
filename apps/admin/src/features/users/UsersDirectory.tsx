import { useState } from "react";
import {
  Button,
  Group,
  Pagination,
  Stack,
  Table,
  Title,
  UnstyledButton,
} from "@mantine/core";
import { IconChevronRight, IconUserSearch } from "@tabler/icons-react";
import { Search, UserAvatar } from "../../components/controls";
import { AccountKindIcon, SessionCount } from "./AccountDetails";
import { accountKindLabels, formatDate, relativeTime } from "./format";
import {
  type Account,
  matches,
  recentlyActive,
  mostRecentFirst,
} from "./model";

const pageSize = 7;

export function UsersDirectory({
  accounts,
  now,
  openAccount,
  onLookup,
  pending,
}: {
  accounts: Account[];
  onLookup?: (query: string) => void;
  pending: boolean;
  now: number;
  openAccount: (user: Account) => void;
}) {
  const [search, setSearch] = useState("");
  const [page, setPage] = useState(1);
  const results = accounts.filter((account) => matches(account, search));
  const offset = (page - 1) * pageSize;
  const visible = results.slice(offset, offset + pageSize);

  return (
    <Stack gap="lg">
      <Title order={1}>
        Usuarios <span className="count">{results.length}</span>
      </Title>
      <section className="panel directory" aria-label="Directorio de usuarios">
        <div className="filters">
          <Search
            value={search}
            onChange={(value) => {
              setSearch(value);
              setPage(1);
            }}
            placeholder="Buscar por nombre, correo o UID"
          />
          {onLookup && search.trim() && (
            <Button
              variant="light"
              loading={pending}
              onClick={() => onLookup(search)}
            >
              Buscar correo o UID exacto
            </Button>
          )}
        </div>
        {visible.length ? (
          <Table highlightOnHover className="people" verticalSpacing="md">
            <Table.Thead>
              <Table.Tr>
                <Table.Th>Usuario</Table.Th>
                <Table.Th className="method">Acceso</Table.Th>
                <Table.Th className="created">Fecha de registro</Table.Th>
                <Table.Th className="sessions">Sesiones activas</Table.Th>
                <Table.Th className="last">Última actividad</Table.Th>
                <Table.Th aria-label="Abrir perfil" />
              </Table.Tr>
            </Table.Thead>
            <Table.Tbody>
              {visible.map((user) => {
                const latest = user.devices.toSorted(mostRecentFirst)[0];
                return (
                  <Table.Tr key={user.uid} onClick={() => openAccount(user)}>
                    <Table.Td>
                      <UnstyledButton
                        className="person"
                        aria-label={`Ver perfil de ${user.name}`}
                      >
                        <UserAvatar user={user} />
                        <span className="identity">
                          <strong>{user.name}</strong>
                          <small>{user.email ?? user.uid}</small>
                        </span>
                      </UnstyledButton>
                    </Table.Td>
                    <Table.Td className="method">
                      <Group gap="xs" wrap="nowrap">
                        <AccountKindIcon kind={user.kind} />
                        {accountKindLabels[user.kind]}
                      </Group>
                    </Table.Td>
                    <Table.Td className="created">
                      {formatDate(user.created)}
                    </Table.Td>
                    <Table.Td className="sessions">
                      <SessionCount user={user} compact />
                    </Table.Td>
                    <Table.Td className="last">
                      {latest ? (
                        <span
                          className={
                            recentlyActive(latest, now) ? "recent" : undefined
                          }
                        >
                          {relativeTime(latest.lastActive, now)}
                        </span>
                      ) : (
                        "Sin actividad"
                      )}
                    </Table.Td>
                    <Table.Td>
                      <IconChevronRight
                        size={17}
                        color="var(--muted)"
                        aria-hidden
                      />
                    </Table.Td>
                  </Table.Tr>
                );
              })}
            </Table.Tbody>
          </Table>
        ) : (
          <div className="empty" role="status">
            <IconUserSearch />
            <strong>Sin resultados</strong>Prueba con otro nombre, correo o UID.
          </div>
        )}
        {results.length > pageSize && (
          <div className="pages">
            <span>
              {offset + 1}–{offset + visible.length} de {results.length}
            </span>
            <Pagination
              size="sm"
              value={page}
              total={Math.ceil(results.length / pageSize)}
              onChange={setPage}
              getControlProps={(control) => ({
                "aria-label":
                  control === "next" ? "Página siguiente" : "Página anterior",
              })}
            />
          </div>
        )}
      </section>
    </Stack>
  );
}
