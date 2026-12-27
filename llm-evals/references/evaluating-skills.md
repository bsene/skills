# Evaluating an Agent Skill

A skill can help, do nothing, or make answers worse, and reading it will not tell you which. Run the same task **with and
without** it. Figures are the speakers' own.

## Two questions, two sets of cases

| Question            | Case                                                                | Pass when                              |
| ------------------- | ------------------------------------------------------------------- | -------------------------------------- |
| Does it trigger?    | A natural prompt that never names the skill                         | The skill loads                        |
| Does it stay quiet? | A nearby request it should ignore                                   | The skill does not load                |
| Does it help?       | A task where the skill is loaded on purpose, compared with no skill | The result is right more often with it |

Google DeepMind traced about half of its failures to triggering, not content
([Schmid](https://www.youtube.com/watch?v=0vphxNt4wyk)). Start with five prompts that should trigger and five that should not,
with the other installed skills present, on each model and tool your users have.

## Choose cases that can show a difference

- **Keep a case only if the no-skill arm sometimes fails.** Otherwise it is a regression check, not evidence of value.
- **Look for gaps** in what is newer than the model, exact values, your own conventions, and habits it gets wrong.
- **Exercise the text you changed**, and confirm in the trace that the file was read.
- **Grade the outcome, not the route.** Loading the skill on turn five is fine.

## Grade cheaply

Most skill checks can be a regex or a script on the produced file: right SDK, right model name, no deprecated call.
DeepMind ran 117 such cases for one API skill. Use a judge only for meaning, on a different model from the one under test.

Then test the checks themselves. Read a few failing files by hand: a pattern that matches a comment or a constant fails
correct code, and it does so in both arms.

## Read the result

| Without | With | Meaning                                                               |
| ------- | ---- | --------------------------------------------------------------------- |
| Fail    | Pass | The skill teaches this. Keep it                                       |
| Pass    | Pass | The model knows it. Candidate for removal                             |
| Pass    | Fail | The skill does harm. Fix first                                        |
| Fail    | Fail | Badly explained, or not read. Rewrite it, or move it to the main file |

You can run this table per instruction: turn each into a question and compare the answers with and without the skill. That only
suggests what to cut ([Petrov](https://www.youtube.com/watch?v=yzx4IuEh_tU)). Confirm with task runs after cutting.

Three runs per arm are enough to screen, not to conclude. Rerun a surprising gap with more before acting on it.

## Keep or retire

- Run the suite on every change to the skill, and again when a new model comes out.
- When the no-skill arm catches up, delete the skill and **keep the eval**, so that you notice if the ability is lost.
- Run in a clean workspace. Agents find earlier sessions and answers lying around.

What to put in a skill is covered in `ai-engineer`.
