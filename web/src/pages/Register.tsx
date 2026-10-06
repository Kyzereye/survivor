import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Button } from '../components/Button';
import { PasswordInput } from '../components/PasswordInput';
import { PasswordRequirements } from '../components/PasswordRequirements';
import { getPasswordWithConfirmError, isPasswordValid } from '../services/password';
import styles from './Auth.module.css';

export function Register() {
  const [email, setEmail] = useState('kyzereye@gmail.com');
  const [password, setPassword] = useState('1qazxsw2!QAZ');
  const [confirmPassword, setConfirmPassword] = useState('1qazxsw2!QAZ');
  const [displayName, setDisplayName] = useState('kyzereye');
  const [error, setError] = useState('');
  const [emailSentTo, setEmailSentTo] = useState<string | null>(null);
  const { register, loading } = useAuth();
  const navigate = useNavigate();

  const passwordValid = isPasswordValid(password);
  const confirmMatch = password.length > 0 && password === confirmPassword;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    const pwError = getPasswordWithConfirmError(password, confirmPassword);
    if (pwError) {
      setError(pwError.message);
      return;
    }
    try {
      const res = await register(email, password, displayName || undefined);
      if ('message' in res && res.message && !('token' in res && res.token)) {
        setError('');
        setEmailSentTo(email);
        return;
      }
      if ('token' in res && res.token) {
        navigate('/dashboard');
      }
    } catch (err: unknown) {
      const msg = err && typeof err === 'object' && 'message' in err
        ? String((err as { message: string }).message)
        : 'Registration failed';
      setError(msg);
    }
  };

  if (emailSentTo) {
    return (
      <div className={styles.wrapper}>
        <div className={styles.card}>
          <h1>Check your email</h1>
          <p className={styles.emailSentMessage}>
            We sent a verification link to <strong>{emailSentTo}</strong>.
          </p>
          <p className={styles.emailSentInstructions}>
            Open your inbox and click the link in that email to verify your account. Then you can log in.
          </p>
          <p className={styles.emailSentNote}>
            Didn’t get it? Check your spam folder, or try logging in and use “Resend verification email.”
          </p>
          <Link to="/login">
            <Button>Go to log in</Button>
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div className={styles.wrapper}>
      <div className={styles.card}>
        <h1>Register</h1>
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
            />
          </label>
          <label>
            Display name (optional)
            <input
              type="text"
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value)}
              autoComplete="name"
              placeholder="How you'll appear in the league"
            />
          </label>
          <label>
            Password
            <PasswordInput
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
              autoComplete="new-password"
            />
            <PasswordRequirements password={password} />
          </label>
          <label>
            Confirm password
            <PasswordInput
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              required
              autoComplete="new-password"
              placeholder="Re-enter password"
            />
            {confirmPassword.length > 0 && (
              <span className={confirmMatch ? styles.confirmMatch : styles.confirmNoMatch}>
                {confirmMatch ? '✓ Passwords match' : '○ Passwords do not match'}
              </span>
            )}
          </label>
          <Button
            type="submit"
            disabled={loading || !passwordValid || password !== confirmPassword}
          >
            {loading ? 'Creating account…' : 'Register'}
          </Button>
        </form>
        <p className={styles.footer}>
          Already have an account? <Link to="/login">Log in</Link>
        </p>
      </div>
    </div>
  );
}
