import { useEffect, useState } from 'react';
import { scheduleApi, type ScheduleWeek } from '../api/schedule';
import styles from './Schedule.module.css';
import pageStyles from './Page.module.css';

function formatKickoff(value: string | null) {
  if (!value) return null;
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return null;
  return date.toLocaleString(undefined, {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
  });
}

export function Schedule() {
  const [season, setSeason] = useState(2026);
  const [weeks, setWeeks] = useState<ScheduleWeek[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError('');
    scheduleApi
      .get(2026)
      .then((data) => {
        if (!cancelled) {
          setSeason(data.season);
          setWeeks(data.weeks);
        }
      })
      .catch((err: { message?: string }) => {
        if (!cancelled) {
          setError(err?.message ?? 'Failed to load schedule.');
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  return (
    <div className={pageStyles.centeredPage}>
      <div className={styles.scheduleContent}>
        <h1>Schedule</h1>
        <p className={styles.subtitle}>{season} NFL regular season</p>

        {loading && <p className={styles.status}>Loading…</p>}
        {error && <p className={styles.error}>{error}</p>}

        {!loading &&
          !error &&
          weeks.map((week) => (
            <section key={week.week} className={pageStyles.card}>
              <h2 className={styles.weekTitle}>{week.label}</h2>

              {week.byes.length > 0 && (
                <p className={styles.byes}>
                  <span className={styles.byesLabel}>Bye week:</span>{' '}
                  {week.byes.map((team) => team.name).join(', ')}
                </p>
              )}

              <ul className={styles.games}>
                {week.games.map((game) => {
                  const kickoff = formatKickoff(game.kickoffAt);
                  return (
                    <li key={`${week.week}-${game.awayName}-${game.homeName}`}>
                      {kickoff && <span className={styles.gameDate}>{kickoff}</span>}
                      <span className={styles.matchup}>
                        {game.awayName} @ {game.homeName}
                        {game.status === 'final' &&
                          game.awayScore != null &&
                          game.homeScore != null &&
                          ` — ${game.awayScore}-${game.homeScore}`}
                      </span>
                    </li>
                  );
                })}
              </ul>
            </section>
          ))}
      </div>
    </div>
  );
}
