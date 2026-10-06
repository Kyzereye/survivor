import { getPasswordRequirements } from '../services/password';
import styles from './PasswordRequirements.module.css';

type Props = {
  password: string;
};

/** Renders the password requirements checklist (used on Register, ResetPassword, Profile). */
export function PasswordRequirements({ password }: Props) {
  if (!password) return null;
  const req = getPasswordRequirements(password);
  return (
    <div className={styles.requirements}>
      <div className={`${styles.requirement} ${req.minLength ? styles.met : ''}`}>
        <span className={styles.icon}>{req.minLength ? '✓' : '○'}</span>
        <span>At least 8 characters</span>
      </div>
      <div className={`${styles.requirement} ${req.hasUpperCase ? styles.met : ''}`}>
        <span className={styles.icon}>{req.hasUpperCase ? '✓' : '○'}</span>
        <span>At least one uppercase letter</span>
      </div>
      <div className={`${styles.requirement} ${req.hasLowerCase ? styles.met : ''}`}>
        <span className={styles.icon}>{req.hasLowerCase ? '✓' : '○'}</span>
        <span>At least one lowercase letter</span>
      </div>
      <div className={`${styles.requirement} ${req.hasNumber ? styles.met : ''}`}>
        <span className={styles.icon}>{req.hasNumber ? '✓' : '○'}</span>
        <span>At least one number</span>
      </div>
    </div>
  );
}
