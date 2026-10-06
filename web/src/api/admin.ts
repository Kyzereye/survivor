import { api } from './client';

export type AdminPlayer = {
  userId: string;
  email: string;
  displayName: string | null;
  entryNumbers: number[];
  paid: boolean;
  status: string;
};

export type AddPlayerPayload = {
  email: string;
  entryCount: number;
  paid?: boolean;
  sendInviteEmail?: boolean;
};

export type AddPlayerResult = {
  displayName: string;
  email: string;
  entryNumbers: number[];
  emailSent: boolean;
};

export const adminApi = {
  listPlayers: () => api.get<{ players: AdminPlayer[] }>('/api/admin/players'),
  previewEntries: (count: number) =>
    api.get<{ entryNumbers: number[] }>(`/api/admin/entry-preview?count=${count}`),
  addPlayer: (payload: AddPlayerPayload) =>
    api.post<AddPlayerResult>('/api/admin/players', payload),
};
