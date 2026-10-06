import { Link, Outlet } from 'react-router-dom';
import { useEffect, useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { profileApi } from '../api/profile';
import { Sidebar } from './Sidebar';
import { WelcomeDialog } from './WelcomeDialog';
import styles from './Layout.module.css';

export function Layout() {
  const { user } = useAuth();
  const [showWelcome, setShowWelcome] = useState(false);
  const [dontShowAgain, setDontShowAgain] = useState(false);

  useEffect(() => {
    if (!user) {
      setShowWelcome(false);
      setDontShowAgain(false);
      return;
    }

    let cancelled = false;
    profileApi
      .get()
      .then((profile) => {
        if (!cancelled && !profile.profileSet) {
          setShowWelcome(true);
        }
      })
      .catch(() => {});

    return () => {
      cancelled = true;
    };
  }, [user?.id]);

  async function handleWelcomeOk() {
    if (dontShowAgain) {
      try {
        await profileApi.dismissWelcome();
      } catch {
        // Still close dialog; user can see it again next time
      }
    }
    setShowWelcome(false);
    setDontShowAgain(false);
  }

  if (user) {
    return (
      <div className={styles.layoutWithSidebar}>
        <Sidebar />
        <main className={styles.mainWithSidebar}>
          <Outlet />
        </main>
        <WelcomeDialog
          open={showWelcome}
          dontShowAgain={dontShowAgain}
          onDontShowAgainChange={setDontShowAgain}
          onConfirm={handleWelcomeOk}
        />
      </div>
    );
  }

  return (
    <div className={styles.layout}>
      <header className={styles.header}>
        <Link to="/" className={styles.brand}>
          Survivor League
        </Link>
        <nav className={styles.nav}>
          <Link to="/login">Log in</Link>
          <Link to="/register">Register</Link>
        </nav>
      </header>
      <main className={styles.main}>
        <Outlet />
      </main>
    </div>
  );
}
