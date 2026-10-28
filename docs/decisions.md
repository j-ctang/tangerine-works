# Decision log

Calls an agent decided, or that the owner delegated to an agent, recorded so the owner can review and reverse them. Newest first. The owner marks each **Agree** or **Disagree**; disagreements become written defaults or change the [decide-or-ask](judgment.md) rule.

Each entry: the change, options, the criterion, the choice, how to reverse it, and the owner's review.

## Require the acceptance guard on main

- **Change:** branch protection on `main`. Delegated by owner.
- **Options:** leave the guard advisory; require it; require it for admins too.
- **Criterion:** a flagged PR should not merge by accident, and the owner can still fix a broken guard.
- **Choice:** require the `guard` check on `main`; admins are not enforced.
- **Reverse:** remove the required check in branch protection.
- **Owner review:** pending

## License the repo under MIT

- **Change:** [#21]. Delegated by owner.
- **Options:** MIT, Apache-2.0, CC BY 4.0 for docs only, no license.
- **Criterion:** the repo is public and holds docs and small scripts others should reuse; shortest common permissive license.
- **Choice:** MIT. Apache-2.0 adds a patent grant that matters little for docs and shell scripts.
- **Reverse:** relicense while the owner is the only copyright holder.
- **Owner review:** pending

## Fold Spotify's hidden verifiers into actionable failure messages

- **Change:** [#19]
- **Options:** treat them as anti-gaming (#16); treat them as context control (#3).
- **Criterion:** fold each practice where the source's stated reason fits. Spotify hides verifier internals to keep agent context small.
- **Choice:** fold into #3.
- **Reverse:** edit the Spotify row in [factory practices](factory-practices.md).
- **Owner review:** pending

## Fail the guard closed

- **Change:** [#18]
- **Options:** pass when the changed-file list is empty or truncated; fail.
- **Criterion:** a guard that passes when it cannot see the change proves nothing.
- **Choice:** fail on an empty list or when the files API lists fewer files than the PR changed.
- **Reverse:** revert the check in the workflow and script.
- **Owner review:** pending

## Block done on a failing edge case

- **Change:** [#17]
- **Options:** report the failing case and finish; block until it passes or is deferred.
- **Criterion:** "reported" let a known failure count as done.
- **Choice:** a failing edge case blocks done unless the owner defers it in a tracked issue.
- **Reverse:** edit the feature and bug fix playbooks.
- **Owner review:** pending

[#17]: https://github.com/j-ctang/tangerine-works/pull/17
[#18]: https://github.com/j-ctang/tangerine-works/pull/18
[#19]: https://github.com/j-ctang/tangerine-works/pull/19
[#21]: https://github.com/j-ctang/tangerine-works/pull/21
