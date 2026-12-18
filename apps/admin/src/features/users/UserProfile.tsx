import {
  Anchor,
  Breadcrumbs,
  Group,
  Stack,
  Tabs,
  Text,
  Title,
} from "@mantine/core";
import { IconChartLine, IconChevronRight, IconUser } from "@tabler/icons-react";
import { UserAvatar } from "../../components/controls";
import { navigate } from "../admin/navigation";
import { AccountDetails } from "./AccountDetails";
import type { Account } from "./model";

export function UserProfile({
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
