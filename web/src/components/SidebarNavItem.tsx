import { NavLink } from 'react-router-dom';
import styles from './SidebarNavItem.module.css';

type Props = {
  to: string;
  label: string;
  end?: boolean;
};

export function SidebarNavItem({ to, label, end }: Props) {
  return (
    <NavLink
      to={to}
      end={end}
      className={({ isActive }) =>
        `${styles.link} ${isActive ? styles.active : ''}`.trim()
      }
    >
      {label}
    </NavLink>
  );
}
