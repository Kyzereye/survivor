import { api } from './client';

export type User = {
  id: string;
  email: string;
  displayName?: string;
  role: string;
};

export type LoginPayload = { email: string; password: string };
export type RegisterPayload = {
  email: string;
  password: string;
  displayName?: string;
};

export type AuthResponse = { user: User; token: string };
export type RegisterResponse = AuthResponse | { user: User; message: string };

export const authApi = {
  login: (payload: LoginPayload) =>
    api.post<AuthResponse>('/api/auth/login', payload),
  register: (payload: RegisterPayload) =>
    api.post<RegisterResponse>('/api/auth/register', payload),
  me: () => api.get<User>('/api/auth/me'),
  verifyEmail: (token: string) =>
    api.get<{ message: string }>(`/api/auth/verify-email?token=${encodeURIComponent(token)}`),
  resendVerification: (email: string) =>
    api.post<{ message: string }>('/api/auth/resend-verification', { email }),
  forgotPassword: (email: string) =>
    api.post<{ message: string }>('/api/auth/forgot-password', { email }),
  resetPassword: (token: string, newPassword: string) =>
    api.post<{ message: string }>('/api/auth/reset-password', { token, newPassword }),
};
