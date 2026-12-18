"use client";

import { useEffect, useState, useTransition } from "react";
import { useSearchParams } from "next/navigation";
import {
  Anchor,
  AppShell,
  Avatar,
  Button,
  Menu,
  Breadcrumbs,
  Burger,
  Group,
  NavLink,
  Stack,
  Tabs,
  Text,
  Title,
} from "@mantine/core";
import { useDisclosure } from "@mantine/hooks";
import {
  IconChartLine,
  IconChevronRight,
  IconClock,
  IconDevices,
  IconFlask,
  IconShieldCheck,
  IconUser,
  IconUsers,
} from "@tabler/icons-react";
import { UserAvatar } from "./controls";
import { AccountDetails, DeviceDirectory } from "./Devices";
import { UsersDirectory } from "./UsersDirectory";
import { nextAccounts, findAccount } from "./actions";
import type { Directory } from "./directory";
import type { Staff } from "../../lib/server/staff";
import { type Account } from "./model";

function navigate(query: string) {
  if (query === window.location.search) return;
  window.history.pushState(null, "", query || "/");
  window.scrollTo(0, 0);
}

function openAccount(user: Account) {
  navigate("?" + new URLSearchParams({ user: user.uid }));
}

export function Admin({
  directory,
  initialTime,
  email,
  source,
}: {
  directory: Directory;
  initialTime: number;
  email: string;
  source: Staff["source"];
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
  const [opened, { toggle, close }] = useDisclosure();
  const params = useSearchParams();
  const user = accounts.find((account) => account.uid === params.get("user"));
  const devices = !user && params.get("view") === "devices";

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), 15000);
    return () => clearInterval(timer);
  }, []);

  function visit(query: string) {
    close();
    navigate(query);
  }

  return (
    <AppShell
      header={{ height: 64 }}
      navbar={{ width: 230, breakpoint: "md", collapsed: { mobile: !opened } }}
      padding={{ base: "md", sm: "xl" }}
    >
      <AppShell.Header>
        <Group
          justify="space-between"
          h="100%"
          px={{ base: "md", sm: "lg" }}
          wrap="nowrap"
        >
          <Group gap="sm" wrap="nowrap">
            <Burger
              hiddenFrom="md"
              size="sm"
              opened={opened}
              onClick={toggle}
              aria-label={opened ? "Cerrar navegación" : "Abrir navegación"}
              aria-expanded={opened}
              aria-controls="navigation"
            />
            <div className="brand">
              <img alt="" width="32" height="32" src="/icon.svg" />
              Repasar
            </div>
          </Group>
          <Group gap="xs" wrap="nowrap">
            <span className="clock">
              <IconClock size={16} />
              {new Date(now).toISOString().slice(11, 16)} UTC
            </span>
            {source !== "firebase" && (
              <span
                className="demo"
                title={
                  source === "emulator"
                    ? "Emuladores locales"
                    : "Datos de prueba"
                }
              >
                <IconFlask size={16} />
                <span className="sourceLabel">
                  {source === "emulator"
                    ? "Emuladores locales"
                    : "Datos de prueba"}
                </span>
              </span>
            )}
            <Menu position="bottom-end">
              <Menu.Target>
                <Button
                  aria-label={"Cuenta del personal · " + email}
                  variant="subtle"
                  color="gray"
                  px={4}
                  h={40}
                >
                  <Group gap="xs" wrap="nowrap">
                    <Text visibleFrom="sm" size="sm" truncate maw={240}>
                      {email}
                    </Text>
                    <Avatar size={32} radius="xl" color="indigo">
                      {email[0].toUpperCase()}
                    </Avatar>
                  </Group>
                </Button>
              </Menu.Target>
              <Menu.Dropdown>
                <Menu.Label>
                  {source === "firebase" ? "Google IAP" : "Cuenta local"}
                </Menu.Label>
                <Group px="sm" pb="xs" gap="xs">
                  <IconShieldCheck size={16} />
                  <Text size="sm">{email}</Text>
                </Group>
              </Menu.Dropdown>
            </Menu>
          </Group>
        </Group>
      </AppShell.Header>
      <AppShell.Navbar id="navigation" aria-label="Administración" p="md">
        <Stack gap={5}>
          <Text size="xs" fw={600} c="dimmed" tt="uppercase" mx="sm" my="xs">
            Administración
          </Text>
          <NavLink
            component="button"
            label="Usuarios"
            leftSection={<IconUsers size={19} />}
            active={!devices}
            aria-current={!devices ? "page" : undefined}
            onClick={() => visit("")}
          />
          <NavLink
            component="button"
            label="Dispositivos"
            leftSection={<IconDevices size={19} />}
            active={devices}
            aria-current={devices ? "page" : undefined}
            onClick={() => visit("?view=devices")}
          />
        </Stack>
      </AppShell.Navbar>
      <AppShell.Main>
        <div className="frame">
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
        </div>
      </AppShell.Main>
    </AppShell>
  );
}

function UserProfile({
  user,
  now,
  progress,
}: {
  user: Account;
  now: number;
  progress: boolean;
}) {
  function switchTab(value: string | null) {
    const query = new URLSearchParams({ user: user.uid });
    if (value === "progress") query.set("tab", "progress");
    navigate("?" + query);
  }

  return (
    <Stack gap="lg">
      <Breadcrumbs separator={<IconChevronRight size={14} />} fz="sm">
        <Anchor component="button" size="sm" onClick={() => navigate("")}>
          Usuarios
        </Anchor>
        <Text size="sm" c="dimmed">
          {user.name}
        </Text>
      </Breadcrumbs>
      <Group wrap="nowrap">
        <UserAvatar user={user} size={56} />
        <div className="profileHeading">
          <Title order={1}>{user.name}</Title>
          <Text size="sm" c="dimmed">
            {user.email ?? "Sin correo vinculado"}
          </Text>
        </div>
      </Group>
      <Tabs
        value={progress ? "progress" : "account"}
        onChange={switchTab}
        keepMounted={false}
      >
        <Tabs.List aria-label="Detalle de usuario">
          <Tabs.Tab value="account" leftSection={<IconUser size={17} />}>
            Cuenta
          </Tabs.Tab>
          <Tabs.Tab value="progress" leftSection={<IconChartLine size={17} />}>
            Progreso
          </Tabs.Tab>
        </Tabs.List>
        <Tabs.Panel value="account" pt="lg">
          <AccountDetails user={user} now={now} />
        </Tabs.Panel>
        <Tabs.Panel value="progress" pt="lg">
          {/* TODO(progress): Load the selected learner's study progress when it is available. */}
          <div className="panel empty">
            <IconChartLine size={30} />
            Sin datos de progreso.
          </div>
        </Tabs.Panel>
      </Tabs>
    </Stack>
  );
}
