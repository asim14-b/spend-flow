"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";
import { api, setOnSessionExpired } from "@/lib/api";
import { tokenStore } from "@/lib/token-store";
import { AppUser } from "@/lib/types";

type Status = "unknown" | "authenticated" | "unauthenticated";

interface AuthValue {
  status: Status;
  user: AppUser | null;
  login: (email: string, pin: string) => Promise<void>;
  logout: () => void;
  setUser: (u: AppUser) => void;
}

const AuthContext = createContext<AuthValue | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [status, setStatus] = useState<Status>("unknown");
  const [user, setUserState] = useState<AppUser | null>(null);

  const logout = useCallback(() => {
    tokenStore.clear();
    setUserState(null);
    setStatus("unauthenticated");
  }, []);

  useEffect(() => {
    setOnSessionExpired(logout);
    return () => setOnSessionExpired(null);
  }, [logout]);

  useEffect(() => {
    let active = true;
    (async () => {
      if (!tokenStore.hasSession()) {
        if (active) setStatus("unauthenticated");
        return;
      }
      try {
        const me = await api.me();
        if (!active) return;
        setUserState(me);
        setStatus("authenticated");
      } catch {
        tokenStore.clear();
        if (active) setStatus("unauthenticated");
      }
    })();
    return () => {
      active = false;
    };
  }, []);

  const login = useCallback(async (email: string, pin: string) => {
    await api.login(email, pin);
    const me = await api.me();
    setUserState(me);
    setStatus("authenticated");
  }, []);

  const setUser = useCallback((u: AppUser) => setUserState(u), []);

  const value = useMemo<AuthValue>(
    () => ({ status, user, login, logout, setUser }),
    [status, user, login, logout, setUser]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}
