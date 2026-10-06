import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { profileApi, type Profile as ApiProfile } from '../api/profile';
import { Button } from '../components/Button';
import { AlertDialog } from '../components/AlertDialog';
import { DeleteAccountDialog } from '../components/DeleteAccountDialog';
import {
  formatUSPhone,
  isValidUSPhone,
  normalizePhoneDigits,
  US_PHONE_PLACEHOLDER,
} from '../services/phone';
import styles from './Profile.module.css';

type ProfileData = {
  email: string;
  displayName: string;
  phone: string;
  emailOptIn: boolean;
  smsOptIn: boolean;
  role: string;
};

function fromApi(p: ApiProfile): ProfileData {
  return {
    email: p.email,
    displayName: p.displayName ?? '',
    phone: p.phone ?? '',
    emailOptIn: p.emailOptIn,
    smsOptIn: p.smsOptIn,
    role: p.role,
  };
}

function yesNo(value: boolean) {
  return value ? 'On' : 'Off';
}

export function Profile() {
  const { user, setUser, logout } = useAuth();
  const navigate = useNavigate();
  const [editing, setEditing] = useState(false);
  const [saved, setSaved] = useState<ProfileData | null>(null);
  const [draft, setDraft] = useState<ProfileData | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [alertMessage, setAlertMessage] = useState<string | null>(null);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [deleteError, setDeleteError] = useState('');

  useEffect(() => {
    if (!user) {
      setSaved(null);
      setLoading(false);
      return;
    }
    let cancelled = false;
    setLoading(true);
    setEditing(false);
    setDraft(null);
    setError('');
    setSuccess('');
    profileApi
      .get()
      .then((p) => {
        if (!cancelled) setSaved(fromApi(p));
      })
      .catch((err: { message?: string }) => {
        if (!cancelled) {
          setError(err?.message ?? 'Failed to load profile.');
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [user?.id]);

  if (!user) {
    return null;
  }

  if (loading) {
    return (
      <div className={styles.profile}>
        <div className={styles.profileContent}>
          <p className={styles.loading}>Loading…</p>
        </div>
      </div>
    );
  }

  if (!saved) {
    return (
      <div className={styles.profile}>
        <div className={styles.profileContent}>
          <p className={styles.error}>{error || 'Failed to load profile.'}</p>
        </div>
      </div>
    );
  }

  const startEdit = () => {
    setDraft({ ...saved });
    setError('');
    setSuccess('');
    setEditing(true);
  };

  const cancelEdit = () => {
    setDraft(null);
    setError('');
    setEditing(false);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!draft) return;

    const email = draft.email.trim();
    if (!email) {
      setError('Email is required.');
      return;
    }
    const phone = normalizePhoneDigits(draft.phone);
    if (draft.smsOptIn && !phone) {
      setAlertMessage('You must enter a phone number to receive text messages.');
      return;
    }
    if (phone && !isValidUSPhone(phone)) {
      setAlertMessage('Enter a valid 10-digit phone number.');
      return;
    }

    setSaving(true);
    setError('');
    try {
      const updated = await profileApi.update({
        email,
        displayName: draft.displayName.trim() || null,
        phone: phone || null,
        emailOptIn: draft.emailOptIn,
        smsOptIn: draft.smsOptIn,
      });
      const next = fromApi(updated);
      setSaved(next);
      setUser({
        ...user,
        email: updated.email,
        displayName: updated.displayName ?? undefined,
        role: updated.role,
      });
      setDraft(null);
      setEditing(false);
      setSuccess('Profile saved.');
    } catch (err: unknown) {
      const msg =
        err && typeof err === 'object' && 'message' in err
          ? String((err as { message: string }).message)
          : 'Failed to save profile.';
      setError(msg);
    } finally {
      setSaving(false);
    }
  };

  const openDeleteDialog = () => {
    setDeleteError('');
    setDeleteOpen(true);
  };

  const closeDeleteDialog = () => {
    if (deleting) return;
    setDeleteError('');
    setDeleteOpen(false);
  };

  const handleDeleteAccount = async (email: string) => {
    setDeleting(true);
    setDeleteError('');
    try {
      await profileApi.deleteAccount(email);
      logout();
      navigate('/');
    } catch (err: unknown) {
      const msg =
        err && typeof err === 'object' && 'message' in err
          ? String((err as { message: string }).message)
          : 'Failed to delete account.';
      setDeleteError(msg);
    } finally {
      setDeleting(false);
    }
  };

  const data = editing && draft ? draft : saved;

  return (
    <div className={styles.profile}>
      <div className={styles.profileContent}>
      <DeleteAccountDialog
        open={deleteOpen}
        accountEmail={saved.email}
        deleting={deleting}
        error={deleteError}
        onClose={closeDeleteDialog}
        onConfirm={handleDeleteAccount}
      />
      <AlertDialog
        open={alertMessage !== null}
        title="Phone number"
        message={alertMessage ?? ''}
        onClose={() => setAlertMessage(null)}
      />
      <div className={styles.pageHeader}>
        <h1>Profile</h1>
        {!editing && (
          <Button type="button" variant="secondary" onClick={startEdit}>
            Edit
          </Button>
        )}
      </div>

      {success && !editing && <p className={styles.success}>{success}</p>}

      <form onSubmit={handleSave} className={styles.form}>
        <section className={styles.section}>
          <h2>Account</h2>
          {editing ? (
            <>
              <label>
                Email
                <input
                  type="email"
                  value={data.email}
                  onChange={(e) => setDraft((d) => d && { ...d, email: e.target.value })}
                  required
                  autoComplete="email"
                />
              </label>
              <label>
                Display name
                <input
                  type="text"
                  value={data.displayName}
                  onChange={(e) =>
                    setDraft((d) => d && { ...d, displayName: e.target.value })
                  }
                  autoComplete="name"
                  placeholder="How you'll appear in the league"
                />
              </label>
              <label>
                Phone
                <input
                  type="tel"
                  inputMode="numeric"
                  value={formatUSPhone(data.phone)}
                  onChange={(e) => {
                    const phone = normalizePhoneDigits(e.target.value);
                    setDraft((d) => {
                      if (!d) return d;
                      const next = { ...d, phone };
                      if (phone) {
                        next.smsOptIn = true;
                      }
                      return next;
                    });
                  }}
                  autoComplete="tel"
                  placeholder={US_PHONE_PLACEHOLDER}
                />
                <span className={styles.hint}>10-digit US number for text notifications</span>
              </label>
            </>
          ) : (
            <dl className={styles.dl}>
              <dt>Email</dt>
              <dd>{saved.email}</dd>
              <dt>Display name</dt>
              <dd>{saved.displayName || '—'}</dd>
              <dt>Phone</dt>
              <dd>{saved.phone ? formatUSPhone(saved.phone) : '—'}</dd>
              <dt>Role</dt>
              <dd>{saved.role}</dd>
            </dl>
          )}
        </section>

        <section className={styles.section}>
          <h2>Notifications</h2>
          {editing ? (
            <div className={styles.checkboxes}>
              <label className={styles.checkboxRow}>
                <input
                  type="checkbox"
                  checked={data.emailOptIn}
                  onChange={(e) =>
                    setDraft((d) => d && { ...d, emailOptIn: e.target.checked })
                  }
                />
                Email updates
              </label>
              <label className={styles.checkboxRow}>
                <input
                  type="checkbox"
                  checked={data.smsOptIn}
                  onChange={(e) =>
                    setDraft((d) => d && { ...d, smsOptIn: e.target.checked })
                  }
                />
                Text messages
              </label>
            </div>
          ) : (
            <dl className={styles.dl}>
              <dt>Email updates</dt>
              <dd>{yesNo(saved.emailOptIn)}</dd>
              <dt>Text messages</dt>
              <dd>{yesNo(saved.smsOptIn)}</dd>
            </dl>
          )}
        </section>

        {editing && (
          <div className={styles.actions}>
            {error && <p className={styles.error}>{error}</p>}
            <div className={styles.actionButtons}>
              <Button type="submit" disabled={saving}>
                {saving ? 'Saving…' : 'Save changes'}
              </Button>
              <Button type="button" variant="secondary" onClick={cancelEdit} disabled={saving}>
                Cancel
              </Button>
            </div>
          </div>
        )}
      </form>

      {!editing && (
        <section className={styles.section}>
          <h2>Delete account</h2>
          <p className={styles.dangerHint}>
            Permanently delete your account and all profile data. This cannot be undone.
          </p>
          <Button type="button" variant="danger" onClick={openDeleteDialog}>
            Delete account
          </Button>
        </section>
      )}
      </div>
    </div>
  );
}
