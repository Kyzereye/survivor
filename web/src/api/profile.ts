import { api } from './client';

export type Profile = {
  email: string;
  displayName: string | null;
  phone: string | null;
  emailOptIn: boolean;
  smsOptIn: boolean;
  role: string;
  profileSet: boolean;
};

export type UpdateProfilePayload = {
  email: string;
  displayName?: string | null;
  phone?: string | null;
  emailOptIn: boolean;
  smsOptIn: boolean;
};

export const profileApi = {
  get: () => api.get<Profile>('/api/profile'),
  update: (payload: UpdateProfilePayload) => api.patch<Profile>('/api/profile', payload),
  dismissWelcome: () => api.post<Profile>('/api/profile/dismiss-welcome', {}),
  deleteAccount: (email: string) =>
    api.post<{ message: string }>('/api/profile/delete-account', { email }),
};
