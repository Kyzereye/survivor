import { Link, useSearchParams } from 'react-router-dom';
import { PasswordResetForm } from '../components/PasswordResetForm';
import styles from './ResetPassword.module.css';

export function ResetPassword() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token');

  if (!token) {
    return (
      <div className={styles.wrapper}>
        <div className={styles.card}>
          <h1>Reset password</h1>
          <p className={styles.error}>
            This link is invalid or missing. Request a new reset link from the login page.
          </p>
          <Link to="/forgot-password" className={styles.link}>
            Forgot password
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className={styles.wrapper}>
      <div className={styles.card}>
        <h1>Set new password</h1>
        <p className={styles.instructions}>
          Choose a new password. Use at least 8 characters with uppercase, lowercase, and a number.
        </p>
        <PasswordResetForm token={token} />
        <p className={styles.footer}>
          <Link to="/login">Back to log in</Link>
        </p>
      </div>
    </div>
  );
}
