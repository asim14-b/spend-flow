"use client";

import { createContext, useCallback, useContext, useMemo, useState } from "react";

interface RefreshValue {
  key: number;
  refresh: () => void;
}

const RefreshContext = createContext<RefreshValue | null>(null);

export function RefreshProvider({ children }: { children: React.ReactNode }) {
  const [key, setKey] = useState(0);
  const refresh = useCallback(() => setKey((k) => k + 1), []);
  const value = useMemo(() => ({ key, refresh }), [key, refresh]);
  return <RefreshContext.Provider value={value}>{children}</RefreshContext.Provider>;
}

export function useRefresh(): RefreshValue {
  const ctx = useContext(RefreshContext);
  if (!ctx) throw new Error("useRefresh must be used within RefreshProvider");
  return ctx;
}
