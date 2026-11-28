# What Tangerine Works is

A software factory template that takes a GitHub issue to a merged, verified change. The owner does not review code or approve PRs. Automated gates and independent agents carry the trust that review would.

This page is the target design and the first core workflow for [#4]: issue in, merged PR with evidence out. Live today: the acceptance guard and the proof-required check ([#24]), both required on `main`. In progress: automatic merge ([#25]) and acceptance checks generated from the issue ([#26]).

## The owner's job

- Write each issue with a pass/fail condition in plain words. If an issue has none, or its outcome cannot be observed, the factory asks before work starts.
- Answer escalations: calls that belong to the owner under [decide or ask](judgment.md).

Nothing else waits on the owner.

## The pipeline

1. **Issue.** The owner states the outcome and its pass/fail condition.
2. **Acceptance checks.** A separate agent turns the condition into checks under `acceptance/`, in their own PR. That PR merges when the guard passes and the new checks fail on `main` for the expected reason. Until the issue closes, its checks run only on PRs linked to it. The implementing agent cannot edit them.
3. **Implementation.** An agent follows the [playbooks](../playbooks/) and opens a PR with evidence: command output, screenshots, or recordings, plus its blind-spot sweep and decided calls.
4. **Gates.** Acceptance checks, the acceptance guard, the proof-required check, and a fresh review from another model family when available. A review finding blocks only when a rerun proves it; unproven findings stay advisory.
5. **Merge or return.** All gates pass: the PR merges automatically. A gate fails: the PR returns to the agent. After three failed rounds, or on an owner call, the factory comments on the issue and mentions the owner.

## How trust is measured

Automatically, from outcomes:

- escaped bugs: defects found after merge
- reverts of merged changes
- catch rate: how often a deliberate break is caught by the gates
- overturned decisions: logged calls later reversed

Collecting these is part of [#5]; autonomy expands as they hold. The [decision log](decisions.md) is an audit trail the owner may read, not a queue to approve.

## Stack and targets

Markdown, shell, and GitHub Actions, running on GitHub repositories. Mobile and desktop targets in [#4] wait until a product adopts the template.

## What is different

StrongDM also removes human code review, but engineers design its scenarios and harness. pstack and OpenAI assume engineers who read code. Here the only human input is a plain-words outcome from an owner who may not code, and every PR must carry evidence that owner can inspect.

[#4]: https://github.com/j-ctang/tangerine-works/issues/4
[#5]: https://github.com/j-ctang/tangerine-works/issues/5
[#24]: https://github.com/j-ctang/tangerine-works/issues/24
[#25]: https://github.com/j-ctang/tangerine-works/issues/25
[#26]: https://github.com/j-ctang/tangerine-works/issues/26
