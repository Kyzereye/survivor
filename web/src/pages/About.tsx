import { Link } from 'react-router-dom';
import styles from './Page.module.css';

export function About() {
  return (
    <div className={styles.centeredPage}>
      <div className={styles.centeredContent}>
        <h1>About</h1>
        <section className={styles.card}>
          <div className={styles.prose}>
            <p>
              This group is to show the rules and also monitor week to week picks for
              this NFL survivor pool. Please read the{' '}
              <Link to="/rules">rules</Link> closely to make sure there is a full
              understanding of how this works. For the initial season these rules will
              be enforced. At a later date we can look at evolving/changing the rules
              if it will make it a better experience.
            </p>
          </div>
        </section>
      </div>
    </div>
  );
}
