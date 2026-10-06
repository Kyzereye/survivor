import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { SidebarNavItem } from './SidebarNavItem';
import styles from './Sidebar.module.css';

export function Sidebar() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = () => {
    logout();
    navigate('/');
  };

  if (!user) {
    return null;
  }

  return (
    <aside className={styles.sidebar}>
      <Link to="/dashboard" className={styles.brand}>
        Survivor League
      </Link>
      <nav className={styles.nav} aria-label="Main">
        <SidebarNavItem to="/dashboard" label="Dashboard" end />
        <SidebarNavItem to="/profile" label="Profile" />
        {user.role === 'admin' && (
          <SidebarNavItem to="/admin" label="Admin" />
        )}
        <SidebarNavItem to="/about" label="About" />
        <SidebarNavItem to="/rules" label="Rules" />
        <SidebarNavItem to="/schedule" label="Schedule" />
        <SidebarNavItem to="/standings" label="Standings" />
        <SidebarNavItem to="/picks" label="Picks" />
      </nav>
      <div className={styles.footer}>
        <button type="button" onClick={handleLogout} className={styles.logoutBtn}>
          Log out
        </button>
      </div>
    </aside>
  );
}
