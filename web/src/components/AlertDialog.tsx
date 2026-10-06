import { useEffect } from 'react';
import { Button } from './Button';
import styles from './AlertDialog.module.css';

type Props = {
  open: boolean;
  message: string;
  title?: string;
  confirmLabel?: string;
  onClose: () => void;
};

export function AlertDialog({
  open,
  message,
  title = 'Notice',
  confirmLabel = 'OK',
  onClose,
}: Props) {
  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  return (
    <div className={styles.overlay} onClick={onClose} role="presentation">
      <div
        className={styles.dialog}
        role="alertdialog"
        aria-labelledby="alert-dialog-title"
        aria-describedby="alert-dialog-message"
        onClick={(e) => e.stopPropagation()}
      >
        <h2 id="alert-dialog-title" className={styles.title}>
          {title}
        </h2>
        <p id="alert-dialog-message" className={styles.message}>
          {message}
        </p>
        <div className={styles.actions}>
          <Button type="button" onClick={onClose}>
            {confirmLabel}
          </Button>
        </div>
      </div>
    </div>
  );
}
