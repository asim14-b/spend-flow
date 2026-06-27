"use client";

import { InputHTMLAttributes, useState } from "react";
import { Icon } from "./Icon";

interface Props extends Omit<InputHTMLAttributes<HTMLInputElement>, "size"> {
  label?: string;
  leadingIcon?: string;
  helper?: string;
  error?: string;
}

export function Input({
  label,
  leadingIcon,
  helper,
  error,
  className = "",
  ...rest
}: Props) {
  const [focused, setFocused] = useState(false);
  const borderColor = error
    ? "var(--danger)"
    : focused
      ? "var(--accent)"
      : "var(--border-subtle)";

  return (
    <label className={`block font-body ${className}`}>
      {label && (
        <span className="mb-[7px] block text-[14px] font-semibold text-fg-strong">
          {label}
        </span>
      )}
      <div
        className="flex h-[52px] items-center gap-[10px] rounded-md px-4 transition-[border-color,box-shadow] duration-150"
        style={{
          background: rest.disabled ? "var(--slate-100)" : "var(--surface-card)",
          border: `1.5px solid ${borderColor}`,
          boxShadow: focused ? "0 0 0 4px var(--focus-ring)" : "none",
        }}
      >
        {leadingIcon && (
          <Icon
            name={leadingIcon}
            size={20}
            color={focused ? "var(--accent)" : "var(--text-faint)"}
          />
        )}
        <input
          {...rest}
          onFocus={(e) => {
            setFocused(true);
            rest.onFocus?.(e);
          }}
          onBlur={(e) => {
            setFocused(false);
            rest.onBlur?.(e);
          }}
          className="min-w-0 flex-1 border-none bg-transparent text-[15px] text-fg-strong outline-none placeholder:text-fg-faint"
        />
      </div>
      {(helper || error) && (
        <span
          className="mt-[6px] block text-[12px]"
          style={{ color: error ? "var(--danger)" : "var(--text-muted)" }}
        >
          {error || helper}
        </span>
      )}
    </label>
  );
}
