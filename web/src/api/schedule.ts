import { api } from './client';

export type ScheduleTeam = {
  name: string;
};

export type ScheduleGame = {
  awayName: string;
  homeName: string;
  kickoffAt: string | null;
  awayScore: number | null;
  homeScore: number | null;
  status: string;
  isTie: boolean;
};

export type ScheduleWeek = {
  week: number;
  label: string;
  byes: ScheduleTeam[];
  games: ScheduleGame[];
};

export type ScheduleResponse = {
  season: number;
  weeks: ScheduleWeek[];
};

export const scheduleApi = {
  get: (season = 2026) =>
    api.get<ScheduleResponse>(`/api/schedule?season=${season}`),
};
