import { useState } from 'react';
import { Button } from './Button';
import { PasswordInput } from './PasswordInput';
import { PasswordRequirements } from './PasswordRequirements';
import {
  getPasswordWithConfirmError,
  isPasswordValid,
} from '../services/password';
import styles from './PasswordResetForm.module.css';

export type PasswordResetFormProps = {
  /** Reset token (e.g. from email link). Required for token-based reset. */
  token: string;
  /** Called after successful reset. */
  onSuccess?: () => void;
  /** Optional submit button label. */
  submitLabel?: string;
};

/**
 * Reusable password reset form: new password + confirm, requirements, submit.
 * Use with a token from the reset-password email link, or pass token from parent.
 */
export function PasswordResetForm({
  token,
  onSuccess,
  submitLabel = 'Update password',
}: PasswordResetFormProps) {
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const [done, setDone] = useState(false);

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
    setLoading(true);
    try {
      const { authApi } = await import('../api/auth');
      await authApi.resetPassword(token, password);
      setDone(true);
      onSuccess?.();
    } catch (err: unknown) {
      const msg =
        err && typeof err === 'object' && 'message' in err
          ? String((err as { message: string }).message)
          : 'Failed to update password';
      setError(msg);
    } finally {
      setLoading(false);
    }
  };

  if (done) {
    return (
      <div className={styles.done}>
        <p className={styles.success}>Your password has been updated. You can now log in.</p>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit} className={styles.form}>
      {error && <p className={styles.error}>{error}</p>}
      <label>
        New password
        <PasswordInput
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
          autoComplete="new-password"
        />
        <PasswordRequirements password={password} />
      </label>
      <label>
        Confirm new password
        <PasswordInput
          value={confirmPassword}
          onChange={(e) => setConfirmPassword(e.target.value)}
          required
          autoComplete="new-password"
          placeholder="Re-enter password"
        />
        {confirmPassword.length > 0 && (
          <span
            className={
              confirmMatch ? styles.confirmMatch : styles.confirmNoMatch
            }
          >
            {confirmMatch ? '✓ Passwords match' : '○ Passwords do not match'}
          </span>
        )}
      </label>
      <Button
        type="submit"
        disabled={loading || !passwordValid || password !== confirmPassword}
      >
        {loading ? 'Updating…' : submitLabel}
      </Button>
    </form>
  );
}
