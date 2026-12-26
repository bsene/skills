# Headless Pharo: load, test, lint, refactor from a shell

For agents and CI: edit Tonel files, load them into a throwaway image, test, lint. Commands and snippets were run on Pharo 14.0 (macOS arm64). Command-line parsing changed in Pharo 14 (Clap became the default handler), so check `./pharo Pharo.image <command> --help` on other versions.

Sources: [pharo](https://github.com/pharo-project/pharo) (`doc/`, `CONTRIBUTING.md`), [pharo-zeroconf](https://github.com/pharo-project/pharo-zeroconf), [pharo-setup-gha](https://github.com/pharo-project/pharo-setup-gha), [pheps](https://github.com/pharo-project/pheps). Some upstream pages lag behind the image: when a documented class is missing, search the image rather than trusting the page.

## Get an image

Run in an empty directory; `140` means Pharo 14.

```bash
curl -L https://get.pharo.org/140 | bash     # Pharo.image, .changes, .sources
curl -L https://get.pharo.org/vm140 | bash   # ./pharo (headless) and ./pharo-ui
./pharo --headless Pharo.image save work     # no extension; creates work.image, keeps Pharo.image pristine
test -f work.image                           # a missing image would exit 0 later
```

## Edit, load, test

```bash
./pharo --headless work.image metacello install --strict "tonel://$PWD/src" Bank
./pharo --headless work.image test --junit-xml-output --fail-on-failure 'Bank.*'
```

`Bank` is the name after `BaselineOf`. For a GitHub repository use `github://user/repo:branch/src`.

| Trap                                                                   | Do this                                                                                                                                    |
| ---------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `install` exits 0 with undeclared variables or unparsable methods      | Always pass `--strict`                                                                                                                     |
| `install` saves the image; `eval` and `st` do not                      | Work on a copy. Keep that save: with `install --no-save`, a later `test` finds no code. Pass `--save` to `eval`/`st` to keep their changes |
| `test` exits 0 when tests fail                                         | Pass `--fail-on-failure` (covers errors too)                                                                                               |
| `test` exits 0 when no package matches ("0 run")                       | Check the run count; the argument is a package name or regex, not a class                                                                  |
| Console output names failing tests without the reason                  | `--junit-xml-output` writes `<Package>-Test.xml` with message and stack                                                                    |
| `save work.image` creates `work.image.image`                           | Give `save` a name without extension: `save work`                                                                                          |
| Starting an image file that does not exist exits 0                     | In scripts, check it first: `test -f work.image`                                                                                           |
| `st file.st` keeps the image running                                   | Pass `--quit`                                                                                                                              |
| Loading the same baseline from another path fails with a conflict      | Start again from a fresh copy of the image                                                                                                 |
| First runs started in parallel in one directory race on `pharo-local/` | Give each parallel job its own directory                                                                                                   |

## Evaluate code

```bash
./pharo --headless work.image eval '10 factorial'
echo '10 factorial' | ./pharo --headless work.image eval
./pharo --headless work.image st --quit script.st
```

Errors print a stack trace and exit 1, including a leftover `self halt`. In a `.st` file, declare temporaries once at the top, before any statement. Print with `Stdio stdout << 'text'; lf`.

## Tonel layout

```text
src/.properties                      { #format : #tonel }
src/BaselineOfBank/package.st        Package { #name : 'BaselineOfBank' }
src/BaselineOfBank/BaselineOfBank.class.st
src/Bank/package.st                  Package { #name : 'Bank' }
src/Bank/Account.class.st
src/Bank-Tests/package.st            Package { #name : 'Bank-Tests' }
src/Bank-Tests/AccountTest.class.st
```

One file per class; extension methods go in `Name.extension.st`. The class comment is the leading string:

```smalltalk
"
I hold a balance.
"
Class {
	#name : 'Account',
	#superclass : 'Object',
	#instVars : [
		'balance'
	],
	#category : 'Bank',
	#package : 'Bank'
}

{ #category : 'initialization' }
Account >> initialize [

	super initialize.
	balance := 0
]
```

Baseline method:

```smalltalk
{ #category : 'baselines' }
BaselineOfBank >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			package: 'Bank';
			package: 'Bank-Tests' with: [ spec requires: #( 'Bank' ) ].
		spec
			group: 'Core' with: #( 'Bank' );
			group: 'Tests' with: #( 'Bank-Tests' );
			group: 'default' with: #( 'Core' 'Tests' ) ]
]
```

After changing code inside the image, write it back to disk. This overwrites the package directory, so review the Git diff:

```smalltalk
(TonelWriter on: 'src' asFileReference)
	writeSnapshot: 'Bank' asPackage mcPackage snapshot
```

## Lint with Renraku

Pharo's built-in critiques, the check its contributors are asked to run:

```smalltalk
'Bank' asPackage definedClasses do: [ :class |
	class critiques , (class methods flatCollect: [ :method | method critiques ]) do: [ :each |
		Stdio stdout << each entity printString << ': ' << each title; lf ] ]
```

Methods compiled from a script may report "contains linefeeds"; that comes from the script's line endings.

For a project rule, subclass `ReNodeMatchRule` (find a pattern) or `ReNodeRewriteRule` (find and fix); subclass `ReAbstractRule` to check whole methods, classes, or packages. See [QualityRules.md](https://github.com/pharo-project/pharo/blob/Pharo15/doc/QualityRules/QualityRules.md).

## Explore and refactor by code

```smalltalk
#deposit: senders.
#deposit: implementors.
Account sourceCodeAt: #deposit:.
```

Rename across implementors and senders, instead of a text replace:

```smalltalk
(ReRenameMethodRefactoring
	renameMethod: #deposit: in: Account to: #credit: permutation: #( 1 )) execute
```

Match or rewrite syntax trees with patterns:

```smalltalk
| rewriter |
rewriter := OCParseTreeRewriter new.
rewriter replace: '`@a isNil ifTrue: `@b' with: '`@a ifNil: `@b'.
(rewriter executeTree: (OCParser parseExpression: 'x foo isNil ifTrue: [ 3 ]'))
	ifTrue: [ rewriter tree formattedCode ]
```

| Pattern   | Matches                                                            |
| --------- | ------------------------------------------------------------------ |
| `` `x ``  | One variable; the same name used twice must match the same code    |
| `` `@x `` | Any expression, or a list of arguments, temporaries, or statements |
| `` `#x `` | A literal                                                          |
| `` `.x `` | One statement                                                      |

`OCParseTreeSearcher` takes the same patterns with `matches:do:`. See [CodePattern.md](https://github.com/pharo-project/pharo/blob/Pharo14/doc/Rewrite/2-CodePattern.md).

## Log objects, not only text

Beacon ships in the image; capture what a block emits without touching global state:

```smalltalk
| logger |
logger := MemoryLogger new.
logger runDuring: [ 'step 1' emit ].
logger entries
```

## Command-line applications

Subclass `ClapApplication`, return a `ClapCommandSpec` from a class-side method marked `<commandline>`, and implement `execute`. The command then runs as `./pharo --headless my.image <id>`. See [clap.md](https://github.com/pharo-project/pharo/blob/Pharo14/doc/CommandLineAPplication/clap.md).

## GitHub Actions

`uses: demarey/pharo-setup-gha@main` with `version: 14` installs image and VM and sets `$PHARO`; then run the `metacello install` and `test` commands above as `$PHARO --headless Pharo.image …`. Pin a commit SHA instead of `@main`.

## Recover lost code

Epicea logs every code change to `pharo-local/ombu-sessions/*.ombu` next to the image, so edits survive an unsaved image or a crash. Replay them from the Epicea browser.

## Contributing to Pharo itself

- Branch from the development version, target its branch (`Pharo15` as of December 2026), one logical change per pull request.
- Add tests, comment new classes, do not reformat untouched code, and use `self class environment` instead of referencing `Smalltalk`.
- AI-assisted work is accepted if a person has reviewed it, run the tests, and can explain every line. Follow the pull-request template: Problem, How to reproduce, Fix, Tested.
- Spec, NewTools, Iceberg, Roassal, and Microdown live in their own repositories.
