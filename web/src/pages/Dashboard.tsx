import { useAuth } from '../context/AuthContext';
import styles from './Dashboard.module.css';

export function Dashboard() {
  const { user } = useAuth();

  return (
    <div className={styles.dashboard}>
      <h1>Dashboard</h1>
      <p className={styles.welcome}>
        Welcome back{user?.displayName ? `, ${user.displayName}` : ''}.
      </p>
      <section className={styles.section}>
        <h2>League status</h2>
        <p className={styles.placeholder}>
          League stats, survivor count, and this week&apos;s results will appear here once the backend is connected.
        </p>
      </section>
    </div>
  );
}
