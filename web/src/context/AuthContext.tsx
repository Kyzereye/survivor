import {
  createContext,
  useCallback,
  useContext,
  useState,
  type ReactNode,
} from 'react';
import { authApi, type User, type RegisterResponse } from '../api/auth';

type AuthState = {
  user: User | null;
  token: string | null;
  loading: boolean;
};

type AuthContextValue = AuthState & {
  login: (email: string, password: string) => Promise<void>;
  register: (email: string, password: string, displayName?: string) => Promise<RegisterResponse>;
  logout: () => void;
  setUser: (user: User | null) => void;
};

const AuthContext = createContext<AuthContextValue | null>(null);

const tokenKey = 'token';
const userKey = 'user';

function loadStored(): Pick<AuthState, 'token' | 'user'> {
  try {
    const t = localStorage.getItem(tokenKey);
    const u = localStorage.getItem(userKey);
    return {
      token: t,
      user: u ? (JSON.parse(u) as User) : null,
    };
  } catch {
    return { token: null, user: null };
  }
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const stored = loadStored();
  const [user, setUserState] = useState<User | null>(stored.user);
  const [token, setToken] = useState<string | null>(stored.token);
  const [loading, setLoading] = useState(false);

  const login = useCallback(async (email: string, password: string) => {
    setLoading(true);
    try {
      const { user: u, token: t } = await authApi.login({ email, password });
      localStorage.setItem(tokenKey, t);
      localStorage.setItem(userKey, JSON.stringify(u));
      setUserState(u);
      setToken(t);
    } finally {
      setLoading(false);
    }
  }, []);

  const register = useCallback(
    async (email: string, password: string, displayName?: string) => {
      setLoading(true);
      try {
        const res = await authApi.register({ email, password, displayName });
        if ('token' in res && res.token) {
          localStorage.setItem(tokenKey, res.token);
          localStorage.setItem(userKey, JSON.stringify(res.user));
          setUserState(res.user);
          setToken(res.token);
        }
        return res;
      } finally {
        setLoading(false);
      }
    },
    []
  );

  const logout = useCallback(() => {
    localStorage.removeItem(tokenKey);
    localStorage.removeItem(userKey);
    for (let i = localStorage.length - 1; i >= 0; i--) {
      const key = localStorage.key(i);
      if (key?.startsWith('profile:')) {
        localStorage.removeItem(key);
      }
    }
    setUserState(null);
    setToken(null);
  }, []);

  const setUser = useCallback((u: User | null) => {
    setUserState(u);
    if (u) localStorage.setItem(userKey, JSON.stringify(u));
    else localStorage.removeItem(userKey);
  }, []);

  const value: AuthContextValue = {
    user,
    token,
    loading,
    login,
    register,
    logout,
    setUser,
  };

  return (
    <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
