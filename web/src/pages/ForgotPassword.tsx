import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Button } from '../components/Button';
import { authApi } from '../api/auth';
import styles from './Auth.module.css';

export function ForgotPassword() {
  const [email, setEmail] = useState('');
  const [error, setError] = useState('');
  const [sent, setSent] = useState(false);
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      await authApi.forgotPassword(email.trim());
      setSent(true);
    } catch (err: unknown) {
      const msg =
        err && typeof err === 'object' && 'message' in err
          ? String((err as { message: string }).message)
          : 'Something went wrong';
      setError(msg);
    } finally {
      setLoading(false);
    }
  };

  if (sent) {
    return (
      <div className={styles.wrapper}>
        <div className={styles.card}>
          <h1>Check your email</h1>
          <p className={styles.emailSentMessage}>
            If an account exists for <strong>{email}</strong>, we sent a link to reset your password.
          </p>
          <p className={styles.emailSentInstructions}>
            Open your inbox and click the link. The link expires in 1 hour. If you don’t see it, check your spam folder.
          </p>
          <Link to="/login">
            <Button variant="secondary">Back to log in</Button>
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className={styles.wrapper}>
      <div className={styles.card}>
        <h1>Forgot password</h1>
        <p className={styles.emailSentInstructions}>
          Enter your email and we’ll send you a link to reset your password.
        </p>
        <form onSubmit={handleSubmit} className={styles.form}>
          {error && <p className={styles.error}>{error}</p>}
          <label>
            Email
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              autoComplete="email"
              placeholder="you@example.com"
            />
          </label>
          <Button type="submit" disabled={loading}>
            {loading ? 'Sending…' : 'Send reset link'}
          </Button>
        </form>
        <p className={styles.footer}>
          <Link to="/login">Back to log in</Link>
        </p>
      </div>
    </div>
  );
}
