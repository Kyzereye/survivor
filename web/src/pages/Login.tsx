import { useState, useEffect } from 'react';
import { Link, useNavigate, useLocation } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Button } from '../components/Button';
import { PasswordInput } from '../components/PasswordInput';
import { authApi } from '../api/auth';
import styles from './Auth.module.css';

const DEFAULT_EMAIL = 'kyzereye@gmail.com';
const DEFAULT_PASSWORD = '1qazxsw2!QAZ';

export function Login() {
  const [email, setEmail] = useState(DEFAULT_EMAIL);
  const [password, setPassword] = useState(DEFAULT_PASSWORD);
  const [error, setError] = useState('');
  const [successMessage, setSuccessMessage] = useState('');
  const [emailNotVerified, setEmailNotVerified] = useState(false);
  const [resendLoading, setResendLoading] = useState(false);
  const [resendSent, setResendSent] = useState(false);
  const { login, loading } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();

  useEffect(() => {
    const stateMessage = (location.state as { message?: string })?.message;
    if (stateMessage) {
      setSuccessMessage(stateMessage);
      setError('');
      window.history.replaceState({}, document.title, location.pathname);
    }
  }, [location.state, location.pathname]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setSuccessMessage('');
    setEmailNotVerified(false);
    try {
      await login(email, password);
      navigate('/dashboard');
    } catch (err: unknown) {
      const apiErr = err as { message?: string; code?: string };
      const msg = apiErr?.message ?? 'Login failed';
      setError(msg);
      if (apiErr?.code === 'EMAIL_NOT_VERIFIED') {
        setEmailNotVerified(true);
      }
    }
  };

  const handleResendVerification = async () => {
    if (!email?.trim()) return;
    setResendLoading(true);
    setResendSent(false);
    setError('');
    try {
      await authApi.resendVerification(email.trim());
      setResendSent(true);
    } catch {
      setError('Failed to resend verification email.');
    } finally {
      setResendLoading(false);
    }
  };

  return (
    <div className={styles.wrapper}>
      <div className={styles.card}>
        <h1>Log in</h1>
        <form onSubmit={handleSubmit} className={styles.form}>
          {successMessage && <p className={styles.success}>{successMessage}</p>}
          {error && <p className={styles.error}>{error}</p>}
          {emailNotVerified && (
            <div className={styles.resendBlock}>
              <Button
                type="button"
                variant="secondary"
                disabled={resendLoading || !email?.trim()}
                onClick={handleResendVerification}
              >
                {resendLoading ? 'Sending…' : 'Resend verification email'}
              </Button>
              {resendSent && <p className={styles.success}>Check your inbox for a new link.</p>}
            </div>
          )}
          <label>
            Email
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              autoComplete="email"
            />
          </label>
          <label>
            Password
            <PasswordInput
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
              autoComplete="current-password"
            />
          </label>
          <Button type="submit" disabled={loading}>
            {loading ? 'Logging in…' : 'Log in'}
          </Button>
          <p className={styles.forgotLink}>
            <Link to="/forgot-password">Forgot password?</Link>
          </p>
        </form>
        <p className={styles.footer}>
          Don&apos;t have an account? <Link to="/register">Register</Link>
        </p>
      </div>
    </div>
  );
}
