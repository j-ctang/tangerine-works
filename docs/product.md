# What Tangerine Works is

A software factory template that takes a GitHub issue to a merged, verified change. The owner does not review code or approve PRs. Automated gates and independent agents carry the trust that review would.

## The owner's job

- Write each issue with a pass/fail condition in plain words.
- Answer escalations: calls that belong to the owner under [decide or ask](judgment.md).

Nothing else waits on the owner.

## The pipeline

1. **Issue.** The owner states the outcome and its pass/fail condition.
2. **Acceptance checks.** A separate agent turns the condition into checks under `acceptance/`. The implementing agent cannot edit them.
3. **Implementation.** An agent follows the [playbooks](../playbooks/) and opens a PR with evidence: command output, screenshots, or recordings, plus its blind-spot sweep and decided calls.
4. **Gates.** Acceptance checks, the acceptance guard, a proof-required check, and a fresh reviewer, from another model family when available.
5. **Merge or return.** All gates pass: the PR merges automatically. A gate fails: the PR returns to the agent. Repeated failure or an owner call: the owner is notified.

## How trust is measured

Automatically, from outcomes:

- escaped bugs: defects found after merge
- reverts of merged changes
- catch rate: how often a deliberate break is caught by the gates

Autonomy expands as these hold, per [#5]. The [decision log](decisions.md) is an audit trail the owner may read, not a queue to approve.

## Stack and targets

Markdown, shell, and GitHub Actions, running on GitHub repositories. Mobile and desktop targets in [#4] wait until a product adopts the template.

## What is different

Other published factories assume the person in charge is an engineer who reads code, or that engineers designed the scenarios. This one assumes an owner who states outcomes in plain words and trusts evidence instead of code.

[#4]: https://github.com/j-ctang/tangerine-works/issues/4
[#5]: https://github.com/j-ctang/tangerine-works/issues/5
