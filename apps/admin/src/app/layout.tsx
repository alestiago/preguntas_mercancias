import "@mantine/core/styles.css";
import "./styles.css";
import { MantineProvider } from "@mantine/core";
import localFont from "next/font/local";

const inter = localFont({
  src: [
    {
      path: "../../../../packages/ui_kit/assets/fonts/inter/Inter-Regular.ttf",
      weight: "400",
    },
    {
      path: "../../../../packages/ui_kit/assets/fonts/inter/Inter-Medium.ttf",
      weight: "500",
    },
    {
      path: "../../../../packages/ui_kit/assets/fonts/inter/Inter-SemiBold.ttf",
      weight: "600",
    },
  ],
});

export const metadata = { title: "Administración · Repasar" };

export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es">
      <body>
        <MantineProvider
          forceColorScheme="light"
          theme={{
            fontFamily: inter.style.fontFamily,
            defaultRadius: "md",
            primaryColor: "indigo",
          }}
        >
          {children}
        </MantineProvider>
      </body>
    </html>
  );
}
