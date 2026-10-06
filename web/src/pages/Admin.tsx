import { useEffect, useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { adminApi, type AddPlayerResult, type AdminPlayer } from '../api/admin';
import { Button } from '../components/Button';
import styles from './Admin.module.css';
import pageStyles from './Page.module.css';

export function Admin() {
  const { user } = useAuth();
  const [players, setPlayers] = useState<AdminPlayer[]>([]);
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');
  const [listError, setListError] = useState('');
  const [success, setSuccess] = useState<AddPlayerResult | null>(null);

  const [email, setEmail] = useState('');
  const [entryCount, setEntryCount] = useState(1);
  const [entryPreview, setEntryPreview] = useState<number[]>([]);
  const [paid, setPaid] = useState(false);
  const [sendInviteEmail, setSendInviteEmail] = useState(true);

  function loadPlayers() {
    setLoading(true);
    setListError('');
    adminApi
      .listPlayers()
      .then((data) => setPlayers(data.players))
      .catch((err: { message?: string }) => setListError(err?.message ?? 'Failed to load players.'))
      .finally(() => setLoading(false));
  }

  useEffect(() => {
    if (user?.role === 'admin') {
      loadPlayers();
    }
  }, [user?.role]);

  useEffect(() => {
    if (user?.role !== 'admin') return;
    adminApi
      .previewEntries(entryCount)
      .then((data) => setEntryPreview(data.entryNumbers))
      .catch(() => setEntryPreview([]));
  }, [entryCount, user?.role, success]);

  if (user?.role !== 'admin') {
    return (
      <div className={styles.forbidden}>
        <p>You don’t have permission to view this page.</p>
      </div>
    );
  }

  function resetForm() {
    setEmail('');
    setEntryCount(1);
    setPaid(false);
    setSendInviteEmail(true);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setFormError('');
    setSuccess(null);
    setSubmitting(true);
    try {
      const result = await adminApi.addPlayer({
        email,
        entryCount,
        paid,
        sendInviteEmail,
      });
      setSuccess(result);
      resetForm();
      loadPlayers();
    } catch (err: unknown) {
      const message = err && typeof err === 'object' && 'message' in err
        ? String((err as { message: string }).message)
        : 'Failed to add player.';
      setFormError(message);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className={pageStyles.centeredPage}>
      <div className={styles.adminContent}>
        <h1>Admin</h1>

        {success && (
          <div className={styles.success}>
            <p><strong>{success.displayName}</strong> added ({success.email})</p>
            <p>Entries: {success.entryNumbers.map((n) => `#${n}`).join(', ')}</p>
            <p>
              Invite email:{' '}
              {success.emailSent
                ? 'sent with a temporary password'
                : 'not sent — check SMTP settings'}
            </p>
          </div>
        )}

        <section className={styles.section}>
          <h2>Add player</h2>
          {formError && <p className={styles.error}>{formError}</p>}
          <form className={styles.form} onSubmit={handleSubmit}>
            <label>
              Email
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
            </label>
            <label>
              Number of entries
              <div className={styles.entryCountRow}>
                {[1, 2, 3, 4].map((n) => (
                  <button
                    key={n}
                    type="button"
                    className={`${styles.entryCountBtn} ${entryCount === n ? styles.entryCountBtnActive : ''}`}
                    onClick={() => setEntryCount(n)}
                  >
                    {n}
                  </button>
                ))}
              </div>
            </label>
            {entryPreview.length > 0 && (
              <p className={styles.preview}>
                Will assign entry numbers: {entryPreview.map((n) => `#${n}`).join(', ')}
              </p>
            )}
            <p className={styles.note}>
              A random temporary password will be created automatically and included in the invite email.
            </p>
            <div className={styles.checkboxRow}>
              <label>
                <input type="checkbox" checked={paid} onChange={(e) => setPaid(e.target.checked)} />
                Paid
              </label>
              <label>
                <input
                  type="checkbox"
                  checked={sendInviteEmail}
                  onChange={(e) => setSendInviteEmail(e.target.checked)}
                />
                Send invite email
              </label>
            </div>
            <Button type="submit" disabled={submitting}>
              {submitting ? 'Adding…' : 'Add player'}
            </Button>
          </form>
        </section>

        <section className={styles.section}>
          <h2>Players in league</h2>
          {listError && <p className={styles.error}>{listError}</p>}
          {loading && <p className={styles.empty}>Loading…</p>}
          {!loading && players.length === 0 && (
            <p className={styles.empty}>No players yet.</p>
          )}
          {!loading && players.length > 0 && (
            <table className={styles.table}>
              <thead>
                <tr>
                  <th>Name</th>
                  <th>Email</th>
                  <th>Entries</th>
                  <th>Paid</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {players.map((p) => (
                  <tr key={p.userId}>
                    <td>{p.displayName ?? '—'}</td>
                    <td>{p.email}</td>
                    <td>{p.entryNumbers.map((n) => `#${n}`).join(', ')}</td>
                    <td>{p.paid ? 'Yes' : 'No'}</td>
                    <td>{p.status === 'active' ? 'Active' : 'Eliminated'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </section>
      </div>
    </div>
  );
}
