import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Button } from '../components/Button';
import styles from './Home.module.css';

export function Home() {
  const { user } = useAuth();

  return (
    <div className={styles.home}>
      <h1 className={styles.title}>Survivor League</h1>
      <p className={styles.tagline}>
        Pick one team each week. If they lose, you&apos;re out. Last one standing wins.
      </p>
      {user ? (
        <div className={styles.actions}>
          <Link to="/dashboard">
            <Button>Go to Dashboard</Button>
          </Link>
        </div>
      ) : (
        <div className={styles.actions}>
          <Link to="/login">
            <Button variant="secondary">Log in</Button>
          </Link>
          <Link to="/register">
            <Button>Register</Button>
          </Link>
        </div>
      )}
    </div>
  );
}
