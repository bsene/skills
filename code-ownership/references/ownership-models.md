# Code Ownership Models

Background from Wikipedia's [Code ownership](https://en.wikipedia.org/wiki/Code_ownership)
article and its sources, and from Martin Fowler's
[CodeOwnership](https://martinfowler.com/bliki/CodeOwnership.html) (2006), summarized
in our own words. Here, code ownership means who
controls changes to a module or product. It does not mean intellectual property.

## Two Meanings

The term has no single agreed definition. Koana et al. (2024) reviewed the literature,
found 28 definitions, and sorted them into two kinds:

| Kind          | Meaning                                                                    |
| ------------- | -------------------------------------------------------------------------- |
| Psychological | A developer feels ownership of, and pride in, part of the project.         |
| Corporeal     | Formal or informal rules about who is responsible for a piece of software. |

**Authorship**, meaning who wrote a given line, is a related but separate idea. The
current owner may not be the original author, so `git blame` alone does not tell you
who owns the code.

## Describing Ownership Rules

Corporeal ownership can be described by answering three questions:

| Question                | Range                                                                                                               |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------- |
| What is owned?          | Usually part of the source code, but it can also be a whole project or a single bug.                                |
| Who owns it?            | One developer or a group, which can include authors, reviewers, and managers.                                       |
| How much control is it? | Anything from mandatory review of changes, through responsibility for testing, to writing the whole implementation. |

Models fall between two extremes. In **dedicated ownership**, one developer is
responsible for a given piece of code. In **collective code ownership**, every team
member owns all of the code.

## Strong, Weak, and Collective Ownership

Fowler sorts the common schemes into three groups:

| Model      | Who may change a module                                                             | Owner's role                                                               |
| ---------- | ----------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| Strong     | Only its owner. Others ask the owner to make the change, or send the owner a patch. | Makes every change to the module.                                          |
| Weak       | Anyone. Discuss substantial changes with the owner first, as a courtesy.            | Takes responsibility for the module and watches changes others make to it. |
| Collective | Anyone. No module has an individual owner; the whole team owns the code base.       | None. XP's second edition calls the practice "Shared Code".                |

Fowler's position:

- **Avoid strong ownership.** Many changes cross module boundaries, and waiting on an
  owner causes delays, which is most frustrating for simple changes. It also blocks
  refactoring. Renaming a public method across a boundary breaks the ownership rule.
  That turns every interface between developers into a
  [published interface](https://martinfowler.com/bliki/PublishedInterface.html), which is
  more costly to change. In the worst case, a blocked developer copies the owner's code
  into their own module, changes the copy, and plans to clean up later. The cleanup
  rarely happens.
- **Weak ownership fixes most of these problems.** People change code freely, and the
  owner only has to monitor.
- **Choose between weak and collective based on the team.** The choice depends mostly
  on the team's social dynamics, and both work, or fail, about equally often. Fowler
  prefers collective ownership, especially with XP practices. See
  [clean-code](../../clean-code/references/xp-practices.md) for the practices that
  support it.

## Effect on Quality

Unclear ownership is generally accepted to cause defects. The usual pattern is many
developers each making small changes to shared code. Without an owner, knowledge of the
code can also be lost. Large studies, including studies of Windows Vista and Windows 7,
support this. Greiler, Herzig & Czerwonka (2015) is one of them.

What this means in practice:

- When a change touches code that has no clear owner, name a reviewer who knows that
  area.
- When ownership is spread across many contributors, assume the change carries more
  risk and ask for more validation.

## Owners in Version Control

Hosting platforms let you assign owners to files and directories. Owners are notified
of changes, or must approve them. Examples:
[GitHub code owners](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners)
(a `CODEOWNERS` file) and
[GitLab code owners](https://docs.gitlab.com/user/project/codeowners/).

## Sources

- Fowler, M. (2006). "CodeOwnership." _martinfowler.com bliki_.
  <https://martinfowler.com/bliki/CodeOwnership.html>
- Greiler, M., Herzig, K., Czerwonka, J. (2015). "Code Ownership and Software Quality:
  A Replication Study." _MSR 2015_, IEEE, pp. 2–12.
  [doi:10.1109/msr.2015.8](https://doi.org/10.1109/msr.2015.8)
- Koana, U. A., et al. (2024). "Examining ownership models in software teams."
  _Empirical Software Engineering_ 29(6).
  [arXiv:2405.15665](https://arxiv.org/abs/2405.15665)
- Metiu, A. (2006). "Owning the Code: Status Closure in Distributed Groups."
  _Organization Science_ 17(4), pp. 418–435.
  [doi:10.1287/orsc.1060.0195](https://doi.org/10.1287/orsc.1060.0195)
