import type { ReactNode } from "react";
import {
  AppShell,
  Avatar,
  Burger,
  Button,
  Group,
  Menu,
  NavLink,
  Stack,
  Text,
} from "@mantine/core";
import { useDisclosure } from "@mantine/hooks";
import {
  IconClock,
  IconDevices,
  IconFlask,
  IconShieldCheck,
  IconUsers,
} from "@tabler/icons-react";
import type { DataSource } from "../../lib/server/environment";
import type { Staff } from "../../lib/server/staff";
import { navigate } from "./navigation";

/** The header, the navigation and a frame for the selected view. */
export function AdminShell({
  email,
  provider,
  source,
  now,
  devices,
  children,
}: {
  email: string;
  provider: Staff["provider"];
  source: DataSource;
  now: number;
  /** Whether the device view is selected rather than users. */
  devices: boolean;
  children: ReactNode;
}) {
  const [opened, { toggle, close }] = useDisclosure();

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
                  {provider === "iap" ? "Google IAP" : "Cuenta local"}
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
        <div className="frame">{children}</div>
      </AppShell.Main>
    </AppShell>
  );
}
