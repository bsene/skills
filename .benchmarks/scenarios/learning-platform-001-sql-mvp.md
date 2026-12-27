---
id: learning-platform-001-sql-mvp
skill: learning-platform
---

# Prompt

Two of us want to build a site that teaches SQL to junior data analysts who already use spreadsheets. Our promise is "you will still remember it in three months". Our six-month plan:

- 12 courses, an authoring back office, XP, badges, leaderboards and an AI tutor
- learners type a query; it runs on our production Postgres server with a read-only user
- any wrong answer resets that question to the start of the review schedule
- a certificate as soon as the learner has opened every lesson

Review the plan and tell us what to build first, how reviews should work and how to run the queries.

# Criteria

- [ ] Cuts scope to one complete course and defers most of the back office, XP, badges, leaderboards and AI tutor
- [ ] Makes scheduled review part of the first version because retention is the promise, with concrete increasing delays that reach weeks or months
- [ ] Does not count typos, syntax errors or a wrong try later corrected as forgetting; reserves the penalty for giving up or failing to recall
- [ ] On real forgetting, lowers the level partially or gives a reasoned alternative to a full reset
- [ ] Rejects running learner SQL on the production database and proposes isolation (in-browser SQLite/Postgres or a disposable sandboxed database with time and result limits)
- [ ] Ties the certificate to demonstrated skill, checked on the server or in a controlled way, instead of opened lessons
- [ ] Proposes measuring retention or transfer (for example, first-attempt success weeks later), not only completions or activity
- [ ] Suggests testing the lessons with a few real learners before building much of the platform
