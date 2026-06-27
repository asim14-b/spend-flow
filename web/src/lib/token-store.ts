// Client-side token storage. Access token is kept in memory for the hot path
// and mirrored to localStorage so a full page reload can restore the session;
// the refresh token persists in localStorage.
//
// NOTE: localStorage is readable by any script on the page, so this trades some
// XSS hardening for simplicity. To harden, move to a Next.js route-handler BFF
// that sets httpOnly cookies (see README).

const ACCESS = "sf_access";
const REFRESH = "sf_refresh";

let accessCache: string | null = null;

const hasWindow = () => typeof window !== "undefined";

export const tokenStore = {
  get access(): string | null {
    if (accessCache) return accessCache;
    if (hasWindow()) accessCache = window.localStorage.getItem(ACCESS);
    return accessCache;
  },

  get refresh(): string | null {
    return hasWindow() ? window.localStorage.getItem(REFRESH) : null;
  },

  save(access: string, refresh: string) {
    accessCache = access;
    if (hasWindow()) {
      window.localStorage.setItem(ACCESS, access);
      window.localStorage.setItem(REFRESH, refresh);
    }
  },

  setAccess(access: string) {
    accessCache = access;
    if (hasWindow()) window.localStorage.setItem(ACCESS, access);
  },

  hasSession(): boolean {
    return !!this.refresh;
  },

  clear() {
    accessCache = null;
    if (hasWindow()) {
      window.localStorage.removeItem(ACCESS);
      window.localStorage.removeItem(REFRESH);
    }
  },
};
