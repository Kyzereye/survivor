import { useEffect, useState } from 'react';
import { Button } from './Button';
import styles from './AlertDialog.module.css';

type Props = {
  open: boolean;
  accountEmail: string;
  deleting: boolean;
  error?: string;
  onClose: () => void;
  onConfirm: (email: string) => void;
};

export function DeleteAccountDialog({
  open,
  accountEmail,
  deleting,
  error,
  onClose,
  onConfirm,
}: Props) {
  const [email, setEmail] = useState('');

  useEffect(() => {
    if (!open) {
      setEmail('');
    }
  }, [open]);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && !deleting) onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, deleting, onClose]);

  if (!open) return null;

  const emailMatches =
    email.trim().toLowerCase() === accountEmail.trim().toLowerCase();

  return (
    <div className={styles.overlay} role="presentation">
      <div
        className={styles.dialog}
        role="alertdialog"
        aria-labelledby="delete-account-title"
        aria-describedby="delete-account-message"
        onClick={(e) => e.stopPropagation()}
      >
        <h2 id="delete-account-title" className={styles.title}>
          Delete account
        </h2>
        <p id="delete-account-message" className={styles.message}>
          Deleting your account cannot be undone. All of your profile data will be
          permanently removed.
        </p>
        <label className={styles.fieldLabel}>
          Type your email address to confirm
          <input
            type="email"
            className={styles.fieldInput}
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            placeholder={accountEmail}
            autoComplete="off"
            disabled={deleting}
          />
        </label>
        {error && <p className={styles.error}>{error}</p>}
        <div className={styles.actionRow}>
          <Button type="button" variant="secondary" onClick={onClose} disabled={deleting}>
            Cancel
          </Button>
          <Button
            type="button"
            variant="danger"
            onClick={() => onConfirm(email.trim())}
            disabled={deleting || !emailMatches}
          >
            {deleting ? 'Deleting…' : 'Delete account'}
          </Button>
        </div>
      </div>
    </div>
  );
}
