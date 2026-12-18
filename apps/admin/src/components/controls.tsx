import { ActionIcon, Avatar, TextInput } from "@mantine/core";
import { IconSearch, IconX } from "@tabler/icons-react";
import type { Account } from "../features/users/model";

export function UserAvatar({
  user,
  size = 38,
}: {
  user: Account;
  size?: number;
}) {
  const colors = [
    "indigo",
    "orange",
    "grape",
    "teal",
    "pink",
    "blue",
    "violet",
  ];
  const color = colors[user.uid.charCodeAt(0) % colors.length];
  return (
    <Avatar
      size={size}
      radius="xl"
      color={color}
      name={user.name}
      aria-hidden
    />
  );
}

export function Search({
  value,
  onChange,
  placeholder,
}: {
  value: string;
  onChange: (value: string) => void;
  placeholder: string;
}) {
  return (
    <TextInput
      className="search"
      aria-label={placeholder}
      placeholder={placeholder}
      value={value}
      onChange={(event) => onChange(event.currentTarget.value)}
      leftSection={<IconSearch size={18} />}
      rightSection={
        value && (
          <ActionIcon
            variant="subtle"
            color="gray"
            aria-label="Borrar búsqueda"
            onClick={() => onChange("")}
          >
            <IconX size={15} />
          </ActionIcon>
        )
      }
    />
  );
}
