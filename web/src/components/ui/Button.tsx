"use client";

import { ButtonHTMLAttributes } from "react";
import { Icon } from "./Icon";

type Variant = "primary" | "secondary" | "ghost" | "danger";
type Size = "sm" | "md" | "lg";

interface Props extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
  size?: Size;
  fullWidth?: boolean;
  loading?: boolean;
  leadingIcon?: string;
  trailingIcon?: string;
}

const sizeCls: Record<Size, string> = {
  sm: "h-[38px] px-[14px] text-[13px] rounded-md",
  md: "h-12 px-5 text-[15px] rounded-md",
  lg: "h-14 px-[26px] text-base rounded-lg",
};

const iconSize: Record<Size, number> = { sm: 18, md: 20, lg: 22 };

export function Button({
  variant = "primary",
  size = "md",
  fullWidth = false,
  loading = false,
  leadingIcon,
  trailingIcon,
  children,
  className = "",
  disabled,
  ...rest
}: Props) {
  const isDisabled = disabled || loading;

  const variantCls: Record<Variant, string> = {
    primary: `bg-brand-gradient text-white ${isDisabled ? "" : "shadow-brand"}`,
    secondary: "bg-brand-50 text-brand-600 border-[1.5px] border-brand-100",
    ghost: "bg-transparent text-brand-600",
    danger: "bg-danger text-white",
  };

  return (
    <button
      disabled={isDisabled}
      className={[
        "inline-flex items-center justify-center gap-2 font-body font-semibold leading-none",
        "transition-transform duration-100 active:scale-[0.97] disabled:opacity-50 disabled:cursor-not-allowed",
        "outline-none",
        sizeCls[size],
        variantCls[variant],
        fullWidth ? "w-full" : "",
        className,
      ].join(" ")}
      {...rest}
    >
      {loading ? (
        <Spinner />
      ) : (
        <>
          {leadingIcon && <Icon name={leadingIcon} size={iconSize[size]} />}
          {children}
          {trailingIcon && <Icon name={trailingIcon} size={iconSize[size]} />}
        </>
      )}
    </button>
  );
}

function Spinner() {
  return (
    <span
      className="inline-block h-[18px] w-[18px] animate-spin rounded-full border-2 border-current border-t-transparent"
      aria-label="Loading"
    />
  );
}
