import { CSSProperties } from "react";

/** Material Symbols Rounded icon, referenced by ligature name (e.g. "restaurant"). */
export function Icon({
  name,
  size = 22,
  color,
  fill = false,
  className,
  style,
}: {
  name: string;
  size?: number;
  color?: string;
  fill?: boolean;
  className?: string;
  style?: CSSProperties;
}) {
  return (
    <span
      className={`material-symbols-rounded${className ? ` ${className}` : ""}`}
      aria-hidden
      style={{
        fontSize: size,
        color,
        lineHeight: 1,
        fontVariationSettings: `'FILL' ${fill ? 1 : 0}, 'wght' 400, 'GRAD' 0, 'opsz' ${size}`,
        ...style,
      }}
    >
      {name}
    </span>
  );
}
