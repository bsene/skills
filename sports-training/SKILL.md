---
name: sports-training
description: >
  Build or review a personal fitness training plan: getting back into sport, beginner
  running (walk/run, 30 minutes, 10 km), strength and bodyweight circuits, fat loss, muscle
  gain, return after a knee injury. Sets intensity with Karvonen heart-rate reserve, VMA
  (maximal aerobic speed) and %1RM, and uses field tests (Cooper, Ruffier-Dickson) to track
  progress. Triggers: "programme sportif", "plan d'entraînement", "reprendre le sport",
  "commencer à courir", "plan 10 km", "VMA", "fréquence cardiaque d'entraînement",
  "Karvonen", "1RM", "charge maximale", "test de Cooper", "Ruffier", "perdre du poids sport",
  "prise de masse", "surentraînement", "training plan", "heart rate zones". Not medical
  advice: route pain, cardiac symptoms and competition clearance to a doctor.
---

# Sports Training

Distilled from entrainement-sportif.fr (<https://entrainement-sportif.fr/>), summarised and
filtered: the site's weaker claims (fasted running, amino-acid cures, spot fat loss) are
left out.

## Non-negotiables

1. **Goal first, one priority.** Fat loss, general fitness, strength/mass, a race, or
   return from injury. After an injury, regaining sensation and confidence comes before
   weight loss.
2. **Test, then dose.** Base intensity on measured values (resting/max HR, VMA, 1RM), not
   on "% of 220 − age" alone. Re-test every 2–4 weeks and recalibrate.
3. **Progressive overload, never jumps.** Volume rises gradually. Beginners alternate walk
   and slow running. "More is better" is a myth: the right dose beats the maximum.
4. **Rest days are part of the plan.** At least one day between hard sessions. Training
   gains fade fast: a 2-week stop takes about 4 weeks to recover, and 12 weeks off loses
   almost all gains.
5. **Overtraining check.** Unusual fatigue, insomnia, irritability, joint or muscle pain,
   loss of appetite, or performance dropping for no reason: **cut volume first**, then
   intensity, then check nutrition.
6. **Pain is information.** Don't mask it with painkillers to keep training, and don't
   rely on over-protective gear. Persistent pain or any chest symptom → see a doctor.
   Field tests (Ruffier, Cooper) **do not** clear anyone for competition; Cooper is
   unsafe for untrained people.
7. **Adapt the plan to life and sensations**, not life to the plan. Log every session.

## Minimum effective dose

| Goal                 | Weekly baseline                                                                                                                      |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Heart health / shape | ≥3 × 30–45 min at ≥60% intensity, using activities that work two-thirds of your muscles (run, row, bike, swim, Nordic walk)          |
| Beginner running     | 3 sessions, walk/slow-run intervals, 8 weeks (see [plans](references/plans.md))                                                      |
| 10 km                | Able to run 30 min non-stop first; then 2 × 1 h/week: one easy run + one interval session at 85–95% VMA                              |
| Fat loss             | Moderate calorie deficit (whole foods, cut sodas and ultra-processed food) + intervals + keep strength work to hold basal metabolism |
| Muscle gain          | Progressive loads by %1RM, protein 1.6–2.2 g/kg/day                                                                                  |

Spot reduction doesn't work: crunches don't burn belly fat. Sweat belts only lose water.

## Intensity tools

- **Heart rate (Karvonen):** target = rest + % × (max − rest). Using % of max alone
  underestimates the target (e.g. 167 vs 156 bpm at 80%).
- **Running pace:** % of VMA. Easy endurance ≈ 70% max HR, conversational. Intervals at
  85–100% VMA.
- **Strength:** % of 1RM; estimate 1RM from a hard set of ≤15 reps instead of maxing out.

Formulas, norms and test protocols: [references/tests-and-formulas.md](references/tests-and-formulas.md).
Plan templates (walk/run, 10 km, 10-20-30, circuits, knee return, strength goals):
[references/plans.md](references/plans.md).

## Session anatomy

1. **Warm-up:** easy cardio with a few short accelerations, then active stretching
   (contract-relax), muscle activation, joint mobilisation.
2. **Main set** at the planned intensity; one quality focus per session.
3. **Cool-down:** easy cardio. Save **passive stretching** (hold 30 s to 2–3 min) for
   later at home: it lowers explosive output, so never do it before speed, strength or
   jumping work.
4. **Log:** what was done, HR and pace, how it felt, one positive point.

## Staying consistent

Low first step ("just an easy jog, speed up if I feel good"), a fixed meeting with a
partner, announce the plan to others, notice delaying tactics ("after I check my phone"),
and distrust the false fatigue you feel on waking. Pick one trick and keep the rest in
reserve.

## Output template

When asked for a plan, give: goal and assumptions, starting tests to run, weekly table
(day, session, duration, intensity in HR/VMA/%1RM), progression rule, deload/overtraining
rule, re-test date, and a one-line safety note.

## Benchmark

Scenario: `.benchmarks/scenarios/sports-training-001-comeback-10k.md` · Run: 2026-12-08 · Log: `.benchmarks/runs/2026-12-07/out/sports-training-001-comeback-10k.*`

| Model      | Without | With | Delta |
| ---------- | ------- | ---- | ----- |
| opus-5.5   | 57%     | 100% | +43%  |
| sonnet-5.5 | 57%     | 100% | +43%  |
| haiku-5.5  | 57%     | 85%  | +28%  |

> **PASS (run 2026-12-08)**. Baselines miss Karvonen, the 30-min gate before VMA intervals, and the deload rule. Open: haiku skips the 30-min gate. Criterion 6 was reworded once (it wrongly required intervals for a deconditioned runner) and the whole scenario re-run.
