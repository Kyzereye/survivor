import { useEffect } from 'react';
import { Link } from 'react-router-dom';
import { Button } from './Button';
import styles from './AlertDialog.module.css';

type Props = {
  open: boolean;
  dontShowAgain: boolean;
  onDontShowAgainChange: (checked: boolean) => void;
  onConfirm: () => void;
};

export function WelcomeDialog({
  open,
  dontShowAgain,
  onDontShowAgainChange,
  onConfirm,
}: Props) {
  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onConfirm();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onConfirm]);

  if (!open) return null;

  return (
    <div className={styles.overlay} role="presentation">
      <div
        className={styles.dialog}
        role="alertdialog"
        aria-labelledby="welcome-dialog-title"
        aria-describedby="welcome-dialog-message"
        onClick={(e) => e.stopPropagation()}
      >
        <h2 id="welcome-dialog-title" className={styles.title}>
          Welcome to Survivor League!
        </h2>
        <p id="welcome-dialog-message" className={styles.message}>
          We&apos;re glad you&apos;re here. Head to the{' '}
          <Link to="/profile">Profile</Link> page to set your display name, phone
          number, and notification preferences.
        </p>
        <label className={styles.checkboxRow}>
          <input
            type="checkbox"
            checked={dontShowAgain}
            onChange={(e) => onDontShowAgainChange(e.target.checked)}
          />
          Don&apos;t show this again
        </label>
        <div className={styles.actions}>
          <Button type="button" onClick={onConfirm}>
            OK
          </Button>
        </div>
      </div>
    </div>
  );
}
