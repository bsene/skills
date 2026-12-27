# Platform Teardowns

What each platform does, what to borrow, and where it stops working. Checked in December 2026 from
public pages, without accounts, so paid and signed-in features may be missing. Prices and counts
change; recheck before quoting them. Marketing figures are the platforms' own claims.

## Execute Program — remember what you learned

For professional developers. Courses such as regular expressions, SQL and TypeScript.

- **Lesson**: a sentence or two, then a code example whose result the learner supplies, repeated.
  About 5 minutes. No multiple choice. The regex course has 30 lessons and 242 examples.
- **Structure**: a graph of lessons with prerequisites, shown as levels, with quizzes in between.
- **Review**: each example is its own review item. Delays are 2 days, 1 week, 3 weeks, 2 months.
- **Grading**: automatic. Some syntax errors are not penalized. According to Andy Matuschak's notes,
  retries are free and only "give up" counts as forgetting, a change made after correct SQL answers
  were too often rejected.
- **Pacing**: suggests stopping for the day, but does not force it.
- **Quality**: every example is checked by two separate automated systems, then again in the browser.

**Borrow**: executable prompts as both practice and review; dependencies between lessons; CI on
content. **Limits**: ideas that cannot be written as a short expression, such as design judgment, fit
poorly. Matuschak also notes that a lesson counts as learned after one review, so learners feel
finished while intervals are still short.

Sources: [spaced repetition](https://www.executeprogram.com/spaced-repetition),
[FAQ](https://www.executeprogram.com/faq),
[regex course](https://www.executeprogram.com/courses/regexes),
Matuschak on [review failures](https://notes.andymatuschak.org/zX7RdiHGbHYnkFznUr9VZx7) and
[lesson states](https://notes.andymatuschak.org/zHJBriKPXFC2VtF8MVCdj7K).

## Codecademy — a guided path for beginners

- **Course**: ordered modules combining lessons, quizzes and projects. Learn Python 3 lists 14
  lessons, 14 projects and 13 quizzes, about 24 hours.
- **Workspace**: instructions beside an editor and output, all in the browser. Terms link to a glossary
  on hover. An AI assistant explains code and errors.
- **Practice**: an algorithm picks what to review. The first version took 20 seconds per learner and
  was brought under two. The team first blocked practice during the week after learning, then
  removed the block because learners wanted the choice.
- **Quiz feedback**: a short message at once, then a fuller review at the end. In testing, learners
  wanted explanations for correct answers too.
- **Testing the algorithm**: engineers answered too well to exercise it, so they scripted synthetic
  learners with weak histories.

**Borrow**: immediate plus delayed feedback, projects after lessons, synthetic learners in tests.
**Limits**: heavily guided steps let learners complete tasks without understanding them. Fade the
scaffolding and add tasks with no instructions. One
[dissertation](https://faculty.washington.edu/ajko/dissertations/Nelson2021Dissertation.pdf)
compares it with a tutor that teaches code reading first; treat it as a prompt to teach tracing, not
as a verdict.

Sources: [personalized practice](https://www.codecademy.com/resources/blog/behind-the-build-smart-practice/),
[post-quiz review](https://www.codecademy.com/resources/blog/behind-the-build-designing-post-quiz-review),
[learning environment](https://www.codecademy.com/resources/blog/new-learning-environment-platform-features),
[Learn Python 3](https://www.codecademy.com/learn/learn-python-3).

## Exercism — fluency through practice and mentors

Not-for-profit and open source. Its builder documentation is the best public reference here.

- **Two exercise types**: _concept_ exercises teach one idea and should take a fluent developer 5-10
  minutes; _practice_ exercises combine concepts without prompting.
- **Unlocking**: exercises list prerequisite concepts. Learners can switch from Learning Mode to
  Practice Mode, where everything is open.
- **Automation in three parts**: a _test runner_ says whether it works, an _analyzer_ comments on
  style, and a _representer_ normalizes solutions so one piece of feedback serves many learners.
- **Feedback types**: essential (soft block), actionable, informative, celebratory.
- **Comment style**: recommendation first, about the code rather than the person, no "just" or "simply".
- **Mentors**: optional, helped by notes with sample solutions and common pitfalls. These live in a
  separate repository so mentors can edit them without track maintainers.

**Borrow**: the concept/practice split, the tool contract, feedback types, writing rules.
**Limits**: each language needs its own runner, analyzer and content; mentoring depends on volunteers.

Licences differ: the Python track is MIT, the website is AGPL-3.0. Check each repository.

Sources: [concept exercises](https://github.com/exercism/docs/blob/main/building/product/concept-exercises.md),
[unlocking](https://github.com/exercism/docs/blob/main/building/product/unlocking-exercises.md),
[representers](https://github.com/exercism/docs/blob/main/building/product/representers.md),
[analyzer interface](https://github.com/exercism/docs/blob/main/building/tooling/analyzers/interface.md),
[comment guidance](https://github.com/exercism/docs/blob/main/building/tooling/analyzers/comments.md),
[mentoring notes](https://github.com/exercism/docs/blob/main/building/product/mentoring-notes.md).

## Scrimba — take over the teacher's screen

- **Format**: a "scrim" records editor events (edit, cursor move, open file) plus the teacher's voice,
  not pixels. The learner pauses and edits the same code. Scrimba says a scrim is about 1% of the
  size of a video.
- **Teaching style**: the teacher writes as little as possible, sets a challenge, and shows the
  solution afterwards. Learn JavaScript has 140+ challenges built around small apps.
- **Back-end code**: runs in the browser with WebContainers. They rejected remote containers for cost
  and latency, and their own WebAssembly runtime for effort.
- **Hard part**: applying events in the right order so the timeline can be scrubbed both ways.
- **Business**: free courses drove growth; the first paid course came in 2019 and proved demand.

**Borrow**: pause-and-edit, challenge before solution, projects from the first module.
**Limits**: building the player is a product in itself. Embedding a playground beside a normal video
gives much of the benefit first.

Sources: [how scrims work](https://dev.to/scrimba/introducing-scrimba-fullstack-m5p),
[company history](https://scrimba.com/articles/how-scrimba-came-to-be/),
[teaching approach](https://scrimba.com/articles/the-quality-of-a-coding-bootcamp-at-the-price-of-a-gym-membership/),
[Learn JavaScript](https://scrimba.com/learn-javascript-c0v).

## Docstring — a small, supported school

French-language, Python and Django only. A useful model for a small team with teaching skill and little
engineering capacity.

- **Content**: over 100 hours of video, exercises with ready-to-run unit tests, quizzes, glossary.
- **Exercise catalog**: browsable by theme, level and access (free or premium), with ready-made
  selections such as "easy exercises". Free and paid items sit side by side.
- **Support**: weekly group mentoring, recorded for replay; a private Discord where mentors usually
  answer within 24 hours.
- **Proof**: completion certificates, badges, and preparation for the external TOSA certification. It
  displays a Qualiopi training-quality certification, and customer reviews mention CPF funding.
- **Claims**: 500+ learners supported and a 3% drop-out rate, self-reported with no method given.

**Borrow**: narrow niche in the learner's language; group sessions whose recordings become content;
an outside certification as the goal. **Limits**: support cost grows with learners, and video-first
lessons delay practice.

Sources: [home page and FAQ](https://www.docstring.fr/),
[exercise catalog](https://www.docstring.fr/formations/exercices/),
[plans and reviews](https://www.docstring.fr/formules/).
