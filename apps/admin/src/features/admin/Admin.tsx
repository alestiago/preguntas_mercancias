"use client";

import { useEffect, useState, useTransition } from "react";
import { useSearchParams } from "next/navigation";
import { Button, Group, Stack, Text, Title } from "@mantine/core";
import type { DataSource } from "../../lib/server/environment";
import type { Staff } from "../../lib/server/staff";
import { DeviceDirectory } from "../devices/DeviceDirectory";
import { findAccount, nextAccounts } from "../users/actions";
import type { Directory } from "../users/directory";
import { UserProfile } from "../users/UserProfile";
import { UsersDirectory } from "../users/UsersDirectory";
import { AdminShell } from "./AdminShell";
import { openAccount } from "./navigation";

/** Holds the loaded accounts and picks the view from the URL. */
export function Admin({
  directory,
  initialTime,
  email,
  provider,
  source,
}: {
  directory: Directory;
  initialTime: number;
  email: string;
  provider: Staff["provider"];
  source: DataSource;
}) {
  const [{ accounts, next }, setDirectory] = useState(directory);
  const [pending, startTransition] = useTransition();
  const [message, setMessage] = useState("");

  function append(page: Directory) {
    setDirectory((previous) => {
      const known = new Set(previous.accounts.map((account) => account.uid));
      return {
        accounts: [
          ...previous.accounts,
          ...page.accounts.filter((account) => !known.has(account.uid)),
        ],
        next: page.next,
      };
    });
  }

  function lookup(query: string) {
    setMessage("");
    startTransition(async () => {
      try {
        const account = await findAccount(query);
        if (!account) return setMessage("No se encontró la cuenta.");
        append({ accounts: [account], next });
        openAccount(account);
      } catch {
        setMessage(
          "No se pudo consultar la cuenta. Comprueba el correo o UID y vuelve a intentarlo.",
        );
      }
    });
  }

  const [now, setNow] = useState(initialTime);
  const params = useSearchParams();
  const user = accounts.find((account) => account.uid === params.get("user"));
  const devices = !user && params.get("view") === "devices";

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 15000);
    return () => clearInterval(timer);
  }, []);

  return (
    <AdminShell
      email={email}
      provider={provider}
      source={source}
      now={now}
      devices={devices}
    >
      {user ? (
        <UserProfile
          key={user.uid}
          user={user}
          now={now}
          progress={params.get("tab") === "progress"}
        />
      ) : devices ? (
        <Stack gap="lg">
          <Title order={1}>
            Dispositivos{" "}
            <span className="count">
              {accounts.reduce(
                (count, account) => count + account.devices.length,
                0,
              )}
            </span>
          </Title>
          <DeviceDirectory
            accounts={accounts}
            now={now}
            openAccount={openAccount}
          />
        </Stack>
      ) : null}
      {/* Keep the current search and page when staff return from a profile. */}
      <div hidden={!!user || devices}>
        <UsersDirectory
          onLookup={source !== "fixtures" ? lookup : undefined}
          pending={pending}
          accounts={accounts}
          now={now}
          openAccount={openAccount}
        />
      </div>
      {!user && message && (
        <Text role="status" mt="sm">
          {message}
        </Text>
      )}
      {!user && next && (
        <Group mt="md" justify="center">
          <Text size="sm" c="dimmed">
            Mostrando datos de {accounts.length} usuarios cargados
          </Text>
          <Button
            variant="light"
            loading={pending}
            onClick={() =>
              startTransition(async () => {
                setMessage("");
                try {
                  append(await nextAccounts(next));
                } catch {
                  setMessage("No se pudieron cargar más usuarios.");
                }
              })
            }
          >
            Cargar más usuarios
          </Button>
        </Group>
      )}
    </AdminShell>
  );
}
