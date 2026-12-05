#import "/theme/theme.typ": *
#import "@preview/fletcher:0.5.8" as fletcher: diagram as fdiagram, node, edge

// ── Small helpers for this guide's figures (Claude, 5 Dec 2026) ─────────────
#let _obj(pos, kind, label, name: none, fresh: false) = {
  let hue = if kind == "commit" { pal.accent } else if kind == "tree" { pal.why } else if kind == "blob" { pal.decision } else { pal.open }
  node(pos, align(center, {
    text(font: sans, size: 6.8pt, weight: 700, tracking: 0.08em, fill: hue)[#upper(kind)]
    linebreak()
    text(font: mono, size: 7.6pt, fill: ink)[#label]
  }),
    name: name, fill: tint(hue), stroke: (if fresh { 1.4pt } else { 0.7pt }) + hue,
    corner-radius: 3pt, inset: 5pt, width: 22mm)
}
#let _ref(pos, label, name: none) = node(pos, text(font: mono, size: 7.6pt, weight: 600, fill: ink)[#label],
  name: name, fill: tint(pal.open), stroke: 0.7pt + pal.open, corner-radius: 8pt, inset: 4pt)
#let _box(pos, body, name: none, hue: pal.note, width: auto) = node(pos,
  align(center, text(font: sans, size: 8.4pt, fill: ink, body)),
  name: name, fill: tint(hue), stroke: 0.7pt + hue, corner-radius: 3pt, inset: 6pt, width: width)
#let _e(..args) = edge(stroke: 0.7pt + ink-muted, label-size: 7.4pt, label-fill: paper, ..args)
#let fig(body, caption) = figure(body, caption: caption)
#let s(l) = ref(l, supplement: [§])

= Research: How Git Really Works

#researchguide(written: "5 December 2026", sources: [Primary sources: the Pro Git book (chapters 1.3, 3, 7.7 and 10), the official git reference pages, the GitHub engineering blog, Julia Evans's git posts, MIT's Missing Semester, Mary Rose Cook and John Wiegley. Every command output in this guide was captured by running it on git 2.56.1 on 5 December 2026. Asked for because Yumeniwa's sync is modelled on git; the last section turns the facts into questions for _my_ design. It gives no answers to those.])

#note(title: [How to read this])[
Read it in order. Each section answers one question, and that answer raises the next question. Run every command yourself in a throwaway repo (`mkdir /tmp/g && cd /tmp/g && git init`). Blob and tree hashes will match mine exactly, because they depend only on content. Commit hashes will differ, because a commit also contains your name and the time.
]

== The whole story on one page <g-story>

The running example is a tiny repo called *watchlist*: a `README.md`, and a folder `lists/` with `anime.txt` and `vn.txt`. Two devices, a *laptop* and a *phone*, edit it and sync through a *central* copy. That is deliberately the shape of Yumeniwa.

#table(
  columns: (auto, 1.3fr, 1.5fr),
  [§], [The question], [Git's answer, in one line],
  [#s(<g-blob>)], [How do you store a version of a file?], [As a *blob*, named by the hash of its content],
  [#s(<g-tree>)], [A blob has no name. How do you store names and folders?], [As a *tree*: a list of (name → hash) entries],
  [#s(<g-commit>)], [A tree is one moment. How do you store history?], [As a *commit*: a tree plus a pointer to the parent commit],
  [#s(<g-ref>)], [Hashes are unreadable. How do humans find commits?], [With *refs*: tiny files holding a hash (branches, HEAD, tags)],
  [#s(<g-index>)], [Where do edits wait before they become a commit?], [In the *index* (staging area), between the working tree and HEAD],
  [#s(<g-snap>)], [If git stores whole snapshots, where do diffs come from?], [They are *computed* when asked for; packfiles compress storage],
  [#s(<g-merge>)], [Two lines of history happened. How do they come back together?], [*Fast-forward* if one contains the other; otherwise a *three-way merge* from the *merge base*],
  [#s(<g-remote>)], [How do other machines get all this?], [*Fetch* and *push* trade missing objects, then move refs, only forward],
  [#s(<g-questions>)], [What carries over to Yumeniwa, and what does not?], [Questions for me, not answers],
)

#why(title: [The one-sentence model])[
Git is *a key–value store whose keys are hashes of the values*, plus *a few movable name tags* (refs) that point into it. Pro Git calls it "a content-addressable filesystem with a VCS user interface written on top of it" (#link("https://git-scm.com/book/en/v2/Git-Internals-Plumbing-and-Porcelain")[Pro Git 10.1]). Almost every git command does one of three things: *writes objects*, *moves refs*, or *compares trees*. Keep asking "which of the three is this command doing?" and git stops being magic.
]

MIT's Missing Semester writes the whole data model as three lines of pseudocode (#link("https://missing.csail.mit.edu/2020/version-control/")[Missing Semester, Version Control]):

```text
type blob   = array<byte>
type tree   = map<string, tree | blob>
type commit = struct { parents: array<commit>, author: string, message: string, snapshot: tree }
```

The rest of this guide is those three lines, plus "every object is stored under the hash of its content", plus refs.

== Storing a version: blobs and content addressing <g-blob>

*Plain words first.* A *hash function* turns any input into a fixed-size fingerprint. Git's classic one, SHA-1, gives 160 bits, written as 40 hex characters. Three properties matter:
- *Same input, same output*, on every machine, forever.
- *A tiny change in the input changes the output completely.*
- *You cannot go backwards* from the fingerprint to the input, and finding two inputs with the same fingerprint is meant to be infeasible.

*Content addressing* means: the name of a stored thing _is_ the hash of the thing. Think of a library where each book's shelf number is computed from its text. Two identical books get the same number, so the library keeps one copy. You can never edit a book in place: a changed book is a new book with a new number.

Git stores a file's content as a *blob*. Try it:

```sh
$ echo 'test content' | git hash-object --stdin
d670460b4b4aece5915caf5c68d12f560a9fe3e4
```

There is no magic in that number. Git hashes a short header (`blob`, a space, the size in bytes, a zero byte) followed by the content. Plain `sha1sum` gives the same answer:

```sh
$ printf 'blob 13\0test content\n' | sha1sum
d670460b4b4aece5915caf5c68d12f560a9fe3e4  -
```

With `-w`, git also *writes* the object: zlib-compressed, at `.git/objects/d6/70460b4b…`. The first two hex characters become a folder name so no single folder gets huge (#link("https://git-scm.com/book/en/v2/Git-Internals-Git-Objects")[Pro Git 10.2]).

#table(
  columns: (auto, 1fr),
  [Consequence of content addressing], [What it buys git],
  [*Deduplication for free*], [Ten commits that keep the same `README.md` store it once: they all point at the same hash.],
  [*Integrity*], [When git reads an object, it can re-hash it. A flipped bit on disk no longer matches its name, and git notices.],
  [*Immutability*], [An object cannot change without getting a new name. "Editing" always means *writing a new object*.],
  [*Global names*], [Two repos that have never talked agree on the name of the same content. So syncing reduces to "which names do you lack?" (#s(<g-remote>)).],
)

#warn(title: [What a blob does _not_ have])[No file name, no folder, no permissions, no date, no author. `anime.txt` and a copy of it called `backup.txt` are *one* blob. Names live one level up, in trees.]

#note(title: [Is SHA-1 still safe?])[In 2017 Google and CWI produced the first practical SHA-1 collision (#link("https://security.googleblog.com/2017/02/announcing-first-sha1-collision.html")[Google Security Blog]). Git now uses a hardened SHA-1 that detects that attack, and can create SHA-256 repositories (`git init --object-format=sha256`). On my git 2.56.1, `sha1` is still the default (#link("https://git-scm.com/docs/git-init")[git-init]; the plan is in #link("https://git-scm.com/docs/hash-function-transition")[hash-function-transition]). For understanding git, "a hash" is all that matters.]

== Names and folders: trees <g-tree>

A *tree* object is a list of entries. Each entry is *mode, type, hash, name*. Here is the root tree of the first watchlist commit, and the `lists/` tree inside it:

```text
$ git cat-file -p 'HEAD^{tree}'
100644 blob 6422af6502e9777588621078eb9b1563960cd060    README.md
040000 tree abc8caac9d222506abf80fec133ff7a772165e03    lists

$ git cat-file -p HEAD:lists
100644 blob 78233e942f671efa8e33746c6514556c545dbd13    anime.txt
100644 blob 230cdc4f2e2bd2e0323ef15d7cb7f54bde3ab27c    vn.txt
```

#table(
  columns: (auto, 1fr),
  [Mode], [Meaning],
  [`100644`], [normal file],
  [`100755`], [executable file],
  [`120000`], [symbolic link (the blob holds the link target)],
  [`040000`], [a sub-folder: another tree],
  [`160000`], [a submodule: a commit in another repository],
)

The important step: a tree is itself an object, so *it is named by the hash of its entries*, and its entries include the hashes of its children. So the hash of the root tree is a fingerprint of *the entire project at that moment*. Change one byte deep inside `lists/anime.txt`, and that blob's hash changes; so the `lists` tree's entry changes, so its hash changes; so the root tree's hash changes. Everything _not_ on that path keeps its hash and is reused as it is.

A tree of hashes where each parent's hash covers its children is called a *Merkle tree*. The same idea is behind blockchains, ZFS, IPFS and certificate-transparency logs.

== History: commits and parents <g-commit>

A *commit* object is small and readable:

```text
$ git cat-file -p HEAD          # the second watchlist commit
tree c26c7b61740b58150ac084eedd7e104dfdf3f702
parent 68aa1be2d5ce57f0edbf23aea31cdd5c4f1402dd
author Me <me@example.com> 1796445000 +0530
committer Me <me@example.com> 1796445000 +0530

add Monster
```

Four facts are hiding in that output:
+ *A commit points to a whole tree, not to a diff.* It records the full state of the project.
+ *The `parent` line is the only thing that orders history.* There is no global clock and no sequence number. "Before" means "reachable by following parent pointers".
+ *The parent's hash is part of the commit's content*, so it is part of the commit's own hash. Change anything in an old commit, and its hash changes. Then its child's `parent` line changes, so the child's hash changes too, and so on to the newest commit. That is why `git commit --amend` and `git rebase` give you _new_ commits with new hashes: they cannot edit the old ones.
+ *The first commit has no parent; a merge commit has two or more.* So history is not a list but a *DAG* (directed acyclic graph): arrows point only backwards in time, and there are no loops.

The second commit only changed `lists/anime.txt` (it added "Monster"). Count what it cost:

#fig(fdiagram(
  spacing: (6mm, 9mm),
  _obj((0, 0), "commit", "68aa1be", name: <c1>),
  _obj((3, 0), "commit", "72b03fb", name: <c2>, fresh: true),
  _obj((0, 1), "tree", "41c6b67 (root)", name: <t1>),
  _obj((3, 1), "tree", "c26c7b6 (root)", name: <t2>, fresh: true),
  _obj((-0.6, 2), "tree", "abc8caa lists/", name: <l1>),
  _obj((1.5, 2), "blob", "6422af6 README", name: <rd>),
  _obj((3.6, 2), "tree", "123794d lists/", name: <l2>, fresh: true),
  _obj((-0.6, 3), "blob", "78233e9 anime v1", name: <a1>),
  _obj((1.5, 3), "blob", "230cdc4 vn.txt", name: <vn>),
  _obj((3.6, 3), "blob", "ffa735f anime v2", name: <a2>, fresh: true),
  _e(<c2>, <c1>, "-|>", [parent], label-side: center, stroke: (dash: "dashed", paint: pal.accent, thickness: 0.8pt)),
  _e(<c1>, <t1>, "-|>"), _e(<c2>, <t2>, "-|>"),
  _e(<t1>, <l1>, "-|>"), _e(<t1>, <rd>, "-|>"),
  _e(<t2>, <rd>, "-|>"), _e(<t2>, <l2>, "-|>"),
  _e(<l1>, <a1>, "-|>"), _e(<l1>, <vn>, "-|>"),
  _e(<l2>, <vn>, "-|>"), _e(<l2>, <a2>, "-|>"),
), [Two commits of the watchlist. Thick borders are the four objects the second commit added: one blob, two trees, one commit. `README` and `vn.txt` are shared, not copied.])

`git count-objects -v` agrees: 6 objects after the first commit, 10 after the second. A commit costs "the changed files, plus one tree per folder on the path to them, plus the commit itself", whatever the size of the project.

#why(title: [What a hash tells you, and what it never tells you])[
A hash answers *"are these two things identical?"* in one comparison. It can never answer *"which came first?"*: `68aa1be` and `72b03fb` are just numbers, and neither is "bigger" in any useful sense. Git gets order *only* from parent pointers. To ask "does commit B already contain commit A?", git walks B's parents looking for A:

```sh
# exit status 0: A is in B's history; 1: it is not
$ git merge-base --is-ancestor A B; echo $?
```

Keep this split in mind for the rest of the guide: *hashes for identity, parent links for order.*
]

== Names for humans: refs, branches and HEAD <g-ref>

Nobody types 40 hex digits. A *ref* is a human-readable name for a hash, and in the default storage format it is literally a file holding one:

```text
$ cat .git/refs/heads/main
68aa1be2d5ce57f0edbf23aea31cdd5c4f1402dd
$ git branch laptop                    # "create a branch"
$ cat .git/refs/heads/laptop
72b03fbd0dadd82a4fbeee69f269094c50cacd6d
$ cat .git/HEAD
ref: refs/heads/main
```

- A *branch* is a ref under `refs/heads/`. Creating one writes 41 bytes. It does not copy any files (#link("https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell")[Pro Git 3.1]).
- *HEAD* is "where I am". Usually it is a *symbolic ref*: it holds the _name_ of a branch, not a hash. When HEAD holds a raw hash instead, git calls it *detached HEAD*: new commits then belong to no branch.
- *Tags* (`refs/tags/`) are refs that are not meant to move.
- *Remote-tracking refs* (`refs/remotes/origin/main`) are your local memory of where the other repository's branches were *the last time you talked to it* (#s(<g-remote>)).
- Git may pack many refs into one `.git/packed-refs` file, and newer versions offer a different ref format called reftable (`git init --ref-format`); mine reports `files`, the default. The idea is the same in all formats: *name → hash* (#link("https://git-scm.com/book/en/v2/Git-Internals-Git-References")[Pro Git 10.3]).

#fig(fdiagram(
  spacing: (10mm, 7mm),
  _ref((0, 0), "HEAD", name: <head>),
  _ref((1, 0), "main", name: <main>),
  _ref((3, 0), "laptop", name: <lap>),
  _obj((1, 1), "commit", "68aa1be", name: <c1>),
  _obj((3, 1), "commit", "72b03fb", name: <c2>),
  _e(<head>, <main>, "-|>"),
  _e(<main>, <c1>, "-|>"),
  _e(<lap>, <c2>, "-|>"),
  _e(<c2>, <c1>, "-|>", [parent], stroke: (dash: "dashed", paint: pal.accent, thickness: 0.8pt)),
), [Refs are movable labels. Objects never move; refs do.])

*What `git commit` actually does*, in three steps:
+ Write a tree from the index (#s(<g-index>)). Most of its blobs were already written by `git add`.
+ Write a commit object whose `tree` is that tree and whose `parent` is the commit the current branch points to.
+ *Move the branch ref* to the new commit. Git does this safely: it writes `main.lock`, then renames it over `main`, so readers see either the old value or the new one, never half of each.

Steps 1 and 2 only add objects that nothing points to yet. Only step 3 is visible. If the machine dies between steps 2 and 3, you get an unreferenced object, never a broken branch.

#note(title: [The reflog: git's undo history])[Every time a ref moves, git appends the old and new value to `.git/logs/`. `git reflog` reads it. That is how you find the commit you "lost" with `--amend` or a bad reset: the object is still there, and the reflog remembers its hash (#link("https://git-scm.com/book/en/v2/Git-Internals-Maintenance-and-Data-Recovery")[Pro Git 10.7]). Unreferenced objects are only deleted much later, by garbage collection.]

You can build a commit with only these low-level ("plumbing") commands. This is exactly what `git add` and `git commit` do for you:

```text
# 1. write a blob
$ b=$(echo 'Frieren' | git hash-object -w --stdin)
# 2. put it in the index under a file name
$ git update-index --add --cacheinfo 100644,$b,anime.txt
# 3. write a tree from the index
$ t=$(git write-tree)
# 4. write a commit pointing at that tree
$ c=$(echo 'built by hand' | git commit-tree $t)
# 5. move the branch to the new commit
$ git update-ref refs/heads/main $c
$ git log --oneline
92af239 built by hand
```

== Where edits wait: working tree, index and HEAD <g-index>

Git keeps three versions of your project at all times (#link("https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified")[Pro Git 7.7, "Reset Demystified"]):

#fig(fdiagram(
  spacing: (16mm, 8mm),
  _box((0, 0), [*Working tree*\ real files you edit], name: <wt>, hue: pal.decision, width: 32mm),
  _box((1, 0), [*Index* (staging area)\ the _next_ commit], name: <ix>, hue: pal.why, width: 36mm),
  _box((2, 0), [*HEAD*\ the last commit], name: <hd>, hue: pal.accent, width: 30mm),
  _e(<wt>, <ix>, "-|>", [`git add`], bend: 25deg),
  _e(<ix>, <hd>, "-|>", [`git commit`], bend: 25deg),
  _e(<hd>, <wt>, "-|>", [`git switch` / `restore`], bend: 32deg, label-side: left),
), [The three trees. `git status` compares HEAD with the index ("changes to be committed") and the index with the working tree ("not staged").])

The index is a binary file, a sorted list of *path → (mode, blob hash, stage number)* plus file timestamps, so git can tell quickly which files changed (#link("https://git-scm.com/docs/gitformat-index")[gitformat-index]). You can read it:

```text
$ git ls-files --stage
100644 6422af6502e9777588621078eb9b1563960cd060 0    README.md
100644 78233e942f671efa8e33746c6514556c545dbd13 0    lists/anime.txt
100644 230cdc4f2e2bd2e0323ef15d7cb7f54bde3ab27c 0    lists/vn.txt
```

Two things to notice. First, *`git add` already writes the blob* into `.git/objects`. Staging is real storage, which is why `git commit` is so fast. Second, the `0` column is the *stage number*. It is always 0, except during a merge conflict, where it becomes the most revealing thing in git (#s(<g-merge>)).

== Snapshots, not diffs: where do diffs come from? <g-snap>

Most people picture git storing a chain of changes. It doesn't. Pro Git says so in its first chapter: git thinks of its data "like a series of snapshots" (#link("https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F")[Pro Git 1.3]), and GitHub's Derrick Stolee wrote a whole post on it (#link("https://github.blog/open-source/git/commits-are-snapshots-not-diffs/")[GitHub blog, "Commits are snapshots, not diffs"]).

A diff is *computed on demand* by comparing two trees. This is fast because of how trees are named (#s(<g-tree>)). Walking both trees side by side, if two entries have the *same hash*, the whole sub-folder is identical and git skips it without opening it. Only paths whose hashes differ are opened, and only changed blobs are actually diffed line by line.

#table(
  columns: (auto, 1fr),
  [Things git does _not_ store], [How git gets them instead],
  [Diffs], [Computed from two trees each time you ask.],
  [Renames], [Guessed: a deleted file plus an added file with similar content is _shown_ as a rename (`git diff -M`). Nothing records "renamed".],
  [Which branch a commit was made on], [Not recorded. Branches are just refs that move; a commit only knows its parents.],
)

*Then why doesn't the repo explode in size?* Because of *packfiles*, a storage layer _underneath_ the model. `git gc` (also run automatically from time to time) packs loose objects into one file, and stores similar objects as *deltas* against each other (#link("https://git-scm.com/book/en/v2/Git-Internals-Packfiles")[Pro Git 10.4]):

```text
$ git gc -q && git count-objects -v
count: 0          # loose objects left
in-pack: 52       # everything is now in packs
```

#warn(title: [Model versus storage])[Packfile deltas are *not* commits-as-diffs. A delta can be against _any_ similar object, not necessarily the previous version. Git usually keeps the *newest* version whole and stores older ones as deltas, because the newest is read most. Every object still has its own hash and still reads back as a full blob, tree or commit. Compression is a storage detail; the model is snapshots.]

== Two lines of history: fast-forward, merge base, three-way merge <g-merge>

Back to the watchlist. Both devices start from commit `72b03fb` ("add Monster").

=== Case 1: only one side moved, so fast-forward

The phone adds a VN on branch `phone`. Meanwhile `main` has not moved. Merging `phone` into `main`:

```text
$ git merge phone
Updating 72b03fb..6b36925
Fast-forward
 lists/vn.txt | 1 +
```

No new commit and no comparing of contents. `main`'s commit is an _ancestor_ of `phone`'s, so `phone` already contains everything `main` has. Git just *moves the `main` ref forward* (#link("https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging")[Pro Git 3.2]).

=== Case 2: both sides moved, so a three-way merge

Now the laptop adds "Pluto" while `main` adds "Vinland Saga". The history forks:

```text
$ git log --oneline --graph --all
* 7d37ef9 laptop: add Pluto
| * 1609a30 main: add Vinland Saga
| * 6b36925 phone: add Clannad
|/
* 72b03fb add Monster
* 68aa1be first snapshot
$ git merge-base main laptop
72b03fbd0dadd82a4fbeee69f269094c50cacd6d
```

#fig(fdiagram(
  spacing: (7mm, 8mm),
  _obj((0, 0), "commit", "68aa1be", name: <a>),
  _obj((1, 0), "commit", "72b03fb", name: <b>, fresh: true),
  _obj((2, -0.9), "commit", "6b36925", name: <p>),
  _obj((3, -0.9), "commit", "1609a30", name: <m>),
  _obj((2.5, 0.9), "commit", "7d37ef9", name: <l>),
  _ref((4.1, -0.9), "main", name: <rm>),
  _ref((3.6, 0.9), "laptop", name: <rl>),
  _e(<b>, <a>, "-|>"), _e(<p>, <b>, "-|>"), _e(<m>, <p>, "-|>"), _e(<l>, <b>, "-|>"),
  _e(<rm>, <m>, "-|>"), _e(<rl>, <l>, "-|>"),
  node((1, 0.75), text(font: sans, size: 7.4pt, fill: pal.accent-text)[merge base], stroke: none),
), [The fork. The merge base (thick border) is the newest commit both branches contain. Arrows point to parents, so they point back in time.])

The *merge base* is the best common ancestor: the newest commit reachable from both sides (#link("https://git-scm.com/docs/git-merge-base")[git-merge-base]). Git then compares, region by region, three versions: *base*, *ours* (the branch I'm on) and *theirs* (the branch I'm merging in):

#table(
  columns: (auto, auto, auto, 1fr),
  [Base], [Ours], [Theirs], [Result for that region],
  [A], [A], [A], [A (nobody touched it)],
  [A], [*B*], [A], [B: only we changed it, so take ours],
  [A], [A], [*C*], [C: only they changed it, so take theirs],
  [A], [*B*], [*B*], [B: both made the same change],
  [A], [*B*], [*C*], [*Conflict*: both changed it, differently],
)

#why(title: [Why the base is essential])[
With only two versions, you cannot tell "I added this line" from "they deleted this line": both look like "one side has a line the other lacks". The base breaks the tie, because it shows what the line was *before either side touched it*. That is the whole point of the *three* in three-way merge. Julia Evans shows that cherry-pick and revert are also just three-way merges with a cleverly chosen base (#link("https://jvns.ca/blog/2023/11/10/how-cherry-pick-and-revert-work/")[Evans, "How git cherry-pick and revert use 3-way merge"]).
]

Both sides appended a line at the same place, so that region is "A / B / C": a conflict. With the `zdiff3` conflict style, git also prints the base version between `|||||||` and `=======`. Here the base had nothing at that spot:

```text
$ git -c merge.conflictStyle=zdiff3 merge laptop
CONFLICT (content): Merge conflict in lists/anime.txt
$ cat lists/anime.txt
Frieren
Mushishi
Monster
<<<<<<< HEAD
Vinland Saga
||||||| 72b03fb
=======
Pluto
>>>>>>> laptop
```

*The index during a conflict.* The stage-number column from #s(<g-index>) now holds all three versions of the file at once:

```text
$ git ls-files --stage lists/anime.txt
100644 ffa735fb518c6b4826d7d5183c321049e985ecc3 1    lists/anime.txt   # stage 1 = base
100644 25950cf8e1d364e0d9a03373138b106dff75b486 2    lists/anime.txt   # stage 2 = ours
100644 a036711f3188327a975d2f3ad557c6b683309a93 3    lists/anime.txt   # stage 3 = theirs
```

Look at stage 1: `ffa735f` is exactly the "anime v2" blob from the figure in #s(<g-commit>). The base is not a special copy; it is just the existing object, found by hash. *Resolving* means writing the file you want and running `git add`, which replaces stages 1–3 with a single stage 0. Then `git commit` writes a *merge commit* with two parents:

```text
$ git cat-file -p HEAD
tree 242d74855326f91953750a198b65d3e6ac96b51a
parent 1609a304dcb4f56040619fc57ef77035acf2af45
parent 7d37ef984798842e77c4d1e4f0420606f775cc56
```

=== What git's merge unit really is

I tested it. Editing line 1 on one branch and the last line on another merged cleanly. Editing line 2 on one branch and line 3 on another *conflicted*, although no line was edited on both sides. Git merges *hunks*, and two changes need at least one unchanged line between them to count as separate.

#warn(title: [Traps in three-way merging])[
- *Neighbouring edits conflict.* "Different lines" is not enough. The regions must not touch.
- *A clean merge can still be wrong.* Git compares text; it has no idea what a line _means_. If I change a function's name and you add a call to the old name elsewhere, git merges cleanly and the code breaks.
- *More than one merge base.* After "criss-cross" merges, two commits can have several best common ancestors. Git's default strategy, `ort` (the default since git 2.34, #link("https://github.blog/open-source/git/highlights-from-git-2-34/")[GitHub blog]), first merges those bases into one virtual base (#link("https://git-scm.com/docs/merge-strategies")[merge-strategies]).
]

=== Rebase, cherry-pick and amend: same content, new commits

*Rebase* takes each of your commits, works out its change relative to its parent, replays that change onto a new base with a three-way merge, and *writes a new commit*. The new commit has a different parent, so (#s(<g-commit>)) it has a different hash. The old commits still exist; nothing points to them any more, except the reflog (#link("https://git-scm.com/book/en/v2/Git-Branching-Rebasing")[Pro Git 3.6]). The `--amend` I used on the Yumeniwa repo on 4 December did exactly this: a new commit with the same parent, then `main` moved to it.

== Other machines: remotes, fetch and push <g-remote>

*Every clone is a complete repository*, with all objects and all history. Nothing in git makes one copy "the server". The central copy (GitHub, or a *bare repository*: one with no working tree, made for receiving pushes) is central *only by agreement*. That matters for #s(<g-questions>).

#fig(fdiagram(
  spacing: (20mm, 8mm),
  _box((0, 0), [*laptop*\ full repo], name: <lap>, hue: pal.decision, width: 26mm),
  _box((1, 0), [*central.git*\ bare repo], name: <cen>, hue: pal.accent, width: 28mm),
  _box((2, 0), [*phone*\ full repo], name: <ph>, hue: pal.decision, width: 26mm),
  _e(<lap>, <cen>, "-|>", [push], bend: 22deg),
  _e(<cen>, <lap>, "-|>", [fetch], bend: 22deg),
  _e(<ph>, <cen>, "-|>", [push], bend: -22deg, label-side: right),
  _e(<cen>, <ph>, "-|>", [fetch], bend: -22deg, label-side: right),
), [The same shape as Yumeniwa's clients and central store. The devices never talk to each other directly.])

*Fetch* does two things (#link("https://git-scm.com/book/en/v2/Git-Internals-Transfer-Protocols")[Pro Git 10.6]):
+ *Negotiate and download.* My side says which tips it _wants_ and which commits it already _has_. Because names are content hashes (#s(<g-blob>)), the other side can work out exactly which objects I'm missing, and sends only those, in one packfile.
+ *Update remote-tracking refs.* It moves `origin/main` to match. It never touches *my* branches.

```text
$ git fetch origin
   1eddf2f..1b72d4b  main       -> origin/main
$ git status -sb
## main...origin/main [ahead 1, behind 1]       # we have diverged: a merge is needed
```

*Push* is the reverse, with one rule that matters a lot. It sends the objects the remote lacks, then *asks the remote to move its ref* from the old commit to mine. The remote agrees only if the move is a *fast-forward*: my commit must already contain the remote's current tip (#link("https://git-scm.com/docs/git-push")[git-push, "Note about fast-forwards"]). The phone tries to push after the laptop has already pushed:

```text
$ git push origin main
 ! [rejected]        main -> main (non-fast-forward)
hint: Updates were rejected because the tip of your current branch is behind
```

(Before it has fetched, git says `(fetch first)` instead: the remote has commits the phone has never even seen.) The fix is always the same: fetch, merge (or rebase) locally, so your commit now contains theirs, then push again. *The central copy never merges anything itself*; the device that is behind does the merging.

Pushing again when nothing has changed is harmless:

```text
$ git push origin main
Everything up-to-date
```

The remote already has every object (same content, same names), and its ref already points where I'm asking. Repeating the operation changes nothing. Recall the glossary word for that: *idempotent*.

*Force-push, and the safe kind.* `git push --force` skips the fast-forward rule and overwrites the remote ref. Any commits other people pushed are then lost from the branch. `--force-with-lease=main:<hash>` says: "move the ref, *but only if it still points at `<hash>`*, the value I last saw". If someone moved it since, the push is refused:

```text
 ! [rejected]        main -> main (stale info)
```

That pattern, "update only if the current value is still the one I expect", has a general name: *compare-and-swap*. Used for whole updates, it is called *optimistic concurrency control*: don't lock anything, just detect at write time that someone else got there first. Databases, HTTP (`If-Match` headers with ETags, status 412) and git all use it.

== Git in one table <g-table>

#table(
  columns: (auto, 1.3fr, auto),
  [Concept], [What it really is], [See it with],
  [Blob], [File content, named by its hash], [`git cat-file -p <hash>`],
  [Tree], [List of (mode, type, hash, name): one folder], [`git cat-file -p HEAD^{tree}`],
  [Commit], [Tree + parent(s) + author + message], [`git cat-file -p HEAD`],
  [Branch], [A file holding a commit hash], [`cat .git/refs/heads/main`],
  [HEAD], [A ref naming the current branch], [`cat .git/HEAD`],
  [Index], [The next commit, being assembled], [`git ls-files --stage`],
  [Diff], [Computed by comparing two trees], [`git diff A B`],
  [Merge base], [Newest commit both sides contain], [`git merge-base A B`],
  [Fast-forward], [Moving a ref to a descendant], [`git merge-base --is-ancestor A B`],
  [Conflict], [Index stages 1/2/3 = base/ours/theirs], [`git ls-files -u`],
  [Fetch], [Get missing objects + move `origin/*`], [`git fetch -v`],
  [Push], [Send missing objects + ask remote to fast-forward its ref], [`git push -v`],
  [Reflog], [History of where each ref pointed], [`git reflog`],
)

== Where git stops and my design starts: questions only <g-questions>

Yumeniwa borrows git's *shape* (clients, one central store, versions, merge base, fast-forward). It does not have to borrow git's *choices*, and some git choices do not fit a record tracker at all. These are questions for me to answer in Chapter 8's ADRs. None of them has a single right answer.

#table(
  columns: (auto, 1fr, 1fr),
  [Topic], [What git does], [The question for me],
  [Unit of versioning], [The whole project: one commit = one tree of everything], [What is one "version" in Yumeniwa: a record, a field, or a whole store?],
  [Identity vs order], [Hashes for identity, parent pointers for order (#s(<g-commit>))], [If I use hashes, what gives me order? If I use counters, what gives me identity across devices?],
  [Authority], [No copy is special; "central" is only agreed. The only rule: refs move forward only], [What exactly does "the central store is the source of truth" let the central store refuse?],
  [Who merges], [The client that is behind; the server never merges], [Does a Yumeniwa client merge before pushing, or does the central store?],
  [Merge unit], [Hunks of lines; neighbouring edits conflict], [Fields have no "neighbours". Which field-level cases are A/B/A, A/B/B and A/B/C?],
  [Conflicts], [Always handed to a human], [Is every A/B/C conflict a human decision, or are some fields safe to resolve by rule?],
  [Retries], [Content names make re-sending harmless; ref update is compare-and-swap], [If the network dies mid-flush, what makes my retry harmless?],
  [Memory of the base], [The base is found by walking parents; nothing extra is stored], [Yumeniwa records have no parent chain. Where does a record's base come from?],
)

#open(title: [Questions to answer in my own words before writing ADRs on versions and conflicts])[
+ In git, two different devices can never write "the same" commit hash for different content. With version *counters*, can two devices both create "version 5" of one record? What would the central store see, and is that a problem or exactly the signal I want?
+ A hash of (record id + version number): does it contain any information that the pair (id, version) alone does not? What would a hash of the record's *content* give me instead?
+ Given only two hashes of a record, how would I tell which is newer? What did git need in order to answer that?
+ Device A is at version 3 and has no local edits. Central is at version 5. Is that a conflict? What does git call it?
+ Two devices edit *different* fields of the same record from the same base. Git's table says A/B/A + A/A/C. What does my design do?
+ A flush is sent, the server applies it, and the reply is lost. The client sends it again. Walk through what my central store does, step by step.
]

== Lab: prove it to yourself <g-lab>

Write each prediction down *before* running the command. A wrong prediction is the useful kind.

+ *Same content, two repos.* Run `echo 'Frieren' | git hash-object --stdin` in two separate fresh repos. _Predict:_ same hash or not? Why?
+ *Cost of a commit.* In a repo with `a/b/c/file.txt` and ten other files, change one byte of `file.txt` and commit. _Predict_ how many new objects appear, then check with `git count-objects -v`.
+ *Commit by hand.* Repeat the five plumbing steps from #s(<g-ref>) in an empty repo, then make a _second_ commit by hand with `git commit-tree <tree> -p <parent>`. Check with `git log --graph`.
+ *A branch is a file.* `git rev-parse HEAD > .git/refs/heads/handmade`. _Predict:_ does `git branch` list it?
+ *Conflict anatomy.* Create a conflict, then run `git ls-files -u` and `git cat-file -p` on each of the three blobs. Which one is the base? Find it in `git log`.
+ *Neighbours.* Make two branches that edit lines 2 and 4 of the same file, then lines 2 and 3. _Predict_ which pair conflicts.
+ *Central and two devices.* `git clone --bare repo central.git`, then clone it twice. Push from both. Read the rejection, merge, push again, then push _once more_. Why does the last push do nothing?
+ *The lease.* From a stale clone, try `git push --force-with-lease=main:<old-hash>`. _Predict_ the message.
+ *Nothing is lost.* `git commit --amend` a commit, then find the old commit's hash in `git reflog` and `git cat-file -p` it. Does it still exist?
+ *Storage.* Run `git gc`, then `git verify-pack -v .git/objects/pack/*.idx`. Which objects are stored as deltas, and against what?

== Reading path

In this order. The first three alone are enough for the Yumeniwa design work.

+ #link("https://missing.csail.mit.edu/2020/version-control/")[MIT Missing Semester, "Version Control (Git)"]: the data model in pseudocode, then the commands. About 1 hour with the video.
+ Pro Git chapters #link("https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F")[1.3], #link("https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell")[3.1], #link("https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging")[3.2] and #link("https://git-scm.com/book/en/v2/Git-Branching-Remote-Branches")[3.5]. About 1 hour.
+ Pro Git chapter 10, the internals: #link("https://git-scm.com/book/en/v2/Git-Internals-Plumbing-and-Porcelain")[10.1], #link("https://git-scm.com/book/en/v2/Git-Internals-Git-Objects")[10.2 Objects], #link("https://git-scm.com/book/en/v2/Git-Internals-Git-References")[10.3 References], #link("https://git-scm.com/book/en/v2/Git-Internals-Packfiles")[10.4 Packfiles], #link("https://git-scm.com/book/en/v2/Git-Internals-Transfer-Protocols")[10.6 Transfer protocols], #link("https://git-scm.com/book/en/v2/Git-Internals-Maintenance-and-Data-Recovery")[10.7 Recovery]. Do the lab above alongside. About 2 hours.
+ Julia Evans, short and very clear: #link("https://jvns.ca/blog/2024/01/26/inside-git/")[Inside .git], #link("https://jvns.ca/blog/2023/09/14/in-a-git-repository--where-do-your-files-live-/")[Where do your files live?], #link("https://jvns.ca/blog/2023/11/23/branches-intuition-reality/")[Git branches: intuition and reality], #link("https://jvns.ca/blog/2023/11/10/how-cherry-pick-and-revert-work/")[How cherry-pick and revert use 3-way merge].
+ #link("https://github.blog/open-source/git/commits-are-snapshots-not-diffs/")[Derrick Stolee, "Commits are snapshots, not diffs"] (GitHub blog).
+ #link("https://maryrosecook.com/blog/post/git-from-the-inside-out")[Mary Rose Cook, "Git from the inside out"]: one repo followed through every command, showing the object graph at each step. Then her #link("http://gitlet.maryrosecook.com/docs/gitlet.html")[Gitlet]: git re-implemented in about a thousand lines of annotated *JavaScript*, the language I'm building Yumeniwa in.
+ #link("https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified")[Pro Git 7.7, "Reset Demystified"] (the three trees), and #link("https://jwiegley.github.io/git-from-the-bottom-up/")[John Wiegley, "Git from the Bottom Up"] for a second, deeper pass.
+ *The bridge to Yumeniwa:* _Designing Data-Intensive Applications_ (#link("https://dataintensive.net/")[dataintensive.net]), the section "Detecting Concurrent Writes" (Chapter 5 in the 1st edition): version numbers per key, siblings, version vectors. Then Martin Kleppmann's Cambridge #link("https://www.cl.cam.ac.uk/teaching/2122/ConcDisSys/dist-sys-notes.pdf")[distributed-systems notes]: §3.3 causality and happens-before, §4.1 logical time, §8.1 collaboration and conflict resolution, with the #link("https://www.youtube.com/playlist?list=PLeKd45zvjcDFUEv_ohr_HdUFe97RItdiB")[lecture videos].

*Optional, for intuition:* #link("https://learngitbranching.js.org/")[Learn Git Branching] (interactive, in the browser) and Mark Lodato's #link("https://marklodato.github.io/visual-git-guide/index-en.html")[Visual Git Reference]. Reference pages when you need detail: #link("https://git-scm.com/docs/gitglossary")[gitglossary], #link("https://git-scm.com/docs/gitrevisions")[gitrevisions] (all the ways to name a commit), #link("https://git-scm.com/docs/git-cat-file")[git-cat-file].
