import { useId } from "react";
import type { Device } from "../users/model";

// Small screen illustrations keep device types distinct even with long labels.
export function Hardware({ kind }: { kind: Device["kind"] }) {
  const id = useId();
  const [x, y, width, height, radius, base, accent] = {
    laptop: [7, 5, 38, 25, 3, "#3049ba", "#8cbaff"],
    desktop: [4, 2, 44, 27, 3, "#286067", "#67d8c6"],
    phone: [17, 1, 18, 35, 4, "#693eab", "#d4a9ff"],
    tablet: [13, 1, 26, 34, 3, "#bf5144", "#ffcb7c"],
  }[kind] as [number, number, number, number, number, string, string];
  return (
    <svg className="hardware" viewBox="0 0 52 38" aria-hidden>
      <defs>
        <linearGradient id={id} x2="0.8" y2="1">
          <stop stopColor={base} />
          <stop offset="1" stopColor={accent} />
        </linearGradient>
        <clipPath id={id + "clip"}>
          <rect width="100" height="100" rx="6" />
        </clipPath>
      </defs>
      {kind === "desktop" && (
        <path d="M22 28h8l1 6h6v2H15v-2h6z" fill="#9ea8b5" />
      )}
      <rect
        x={x}
        y={y}
        width={width}
        height={height}
        rx={radius}
        fill="#202738"
        stroke="#828b98"
        strokeWidth=".8"
      />
      <svg
        x={x + 1.6}
        y={y + 1.6}
        width={width - 3.2}
        height={height - 3.2}
        viewBox="0 0 100 100"
        preserveAspectRatio="none"
      >
        <g clipPath={`url(#${id}clip)`}>
          <rect width="100" height="100" fill={`url(#${id})`} />
          <path d="M0 64Q30 78 52 44T100 18V100H0" fill={accent} />
          <path d="M0 100Q28 64 58 74T100 48V100" fill={base} />
          <path d="M0 83Q37 42 100 76V100H0" fill="white" opacity=".19" />
        </g>
      </svg>
      {kind === "laptop" && (
        <path d="M2 30h48q-1 3-5 3H7q-4 0-5-3" fill="#a2adbc" />
      )}
      {kind === "phone" && (
        <rect x={23} y={3.5} width={6} height={1.6} rx={1} fill="#181926" />
      )}
    </svg>
  );
}
