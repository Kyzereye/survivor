import styles from './Page.module.css';

export function Rules() {
  return (
    <div className={styles.centeredPage}>
      <div className={styles.centeredContent}>
        <h1>Rules</h1>
        <section className={styles.card}>
          <p className={styles.intro}>Rules for the pool are as follows:</p>
          <ol className={styles.rulesList}>
            <li>Entry fee for the pool will be $25. This is a winner take all event.</li>
            <li>
              When you agree to join and pay your entry fee, you will be assigned a
              number. This is the number you will use to identify your team when
              submitting your picks via email.
            </li>
            <li>
              A maximum of four (4) entries per person will be allowed (you must pay
              the $25 entry fee for each team number you wish to receive).
            </li>
            <li>All weekly NFL games are eligible for you to select from.</li>
            <li>
              You will select one team each week that you think will win. There is no
              requirement to pick a different team that you have not previously
              selected. If the team wins or ties, you advance. If they lose you are
              eliminated.
            </li>
            <li>
              Weekly submissions are to be emailed to{' '}
              <a href="mailto:bmdsurvivorpool@gmail.com">bmdsurvivorpool@gmail.com</a>{' '}
              and are due no later than 5pm Mountain time on Thursday each week.
              Emails just need to state your team number and selection.
            </li>
            <li>
              Selections will be posted no later than 6pm Mountain time on Thursday
              before the first weekly game.
            </li>
            <li>If you do not make a week one submission, you will be eliminated.</li>
            <li>If you select a team that has a bye that week, you will be eliminated.</li>
            <li>
              After week 1, if you do not make a selection by the required deadline,
              your team from the prior week will automatically be your selection for
              the week. If that team is on a bye you will be eliminated.
            </li>
            <li>
              The winner of the pool will be the last person standing. That person
              will receive 100% of all entries received for the season.
            </li>
            <li>
              During the first 13 weeks of the season, if there is a week when all
              remaining players are eliminated, everyone will be back in. Beginning
              week 14, if there is a week that all remaining players are eliminated,
              only the players that were still alive at the beginning of Week 14 will
              be reinstated.
            </li>
            <li>
              If at the end of week 18 there has not been a winner and 2 or more
              people are still active, we will move to the playoffs to determine the
              winner.
            </li>
            <li>
              If all players are eliminated during the playoffs, ONLY those teams that
              were eligible for the playoffs will be reinstated.
            </li>
            <li>
              If there are multiple teams still alive after the AFC and NFC
              Championship games have been completed, the prize pool will be
              distributed among all remaining players.
            </li>
            <li>
              Payment for the pool can be made by cash, check, PayPal (
              <a href="mailto:stlth2@aol.com">stlth2@aol.com</a>
              ) or Venmo (@Brian-Deavenport).
            </li>
            <li>Deadline to register for the pool will be Wednesday, Sept 2nd.</li>
          </ol>
        </section>
      </div>
    </div>
  );
}
