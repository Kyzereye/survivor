import { useState, useEffect } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { authApi } from '../api/auth';
import styles from './VerifyEmail.module.css';

export function VerifyEmail() {
  const [searchParams] = useSearchParams();
  const token = searchParams.get('token');
  const [status, setStatus] = useState<'loading' | 'success' | 'error'>('loading');
  const [message, setMessage] = useState('');

  useEffect(() => {
    if (!token) {
      setStatus('error');
      setMessage('Missing verification link.');
      return;
    }
    authApi
      .verifyEmail(token)
      .then((res) => {
        setStatus('success');
        setMessage(res.message);
      })
      .catch((err: { message?: string }) => {
        setStatus('error');
        setMessage(err?.message ?? 'Verification failed.');
      });
  }, [token]);

  return (
    <div className={styles.wrapper}>
      <div className={styles.card}>
        <h1>Verify email</h1>
        {status === 'loading' && <p className={styles.message}>Verifying…</p>}
        {status === 'success' && (
          <>
            <p className={styles.success}>{message}</p>
            <Link to="/login" className={styles.link}>
              Go to log in
            </Link>
          </>
        )}
        {status === 'error' && (
          <>
            <p className={styles.error}>{message}</p>
            <Link to="/login" className={styles.link}>
              Back to log in
            </Link>
          </>
        )}
      </div>
    </div>
  );
}
