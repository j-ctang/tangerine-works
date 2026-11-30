# Feature playbook

Use this when adding new behavior. If existing behavior is wrong, use the [bug fix playbook](bug-fix.md).

## Finish condition

Before writing code, state the pass/fail condition as a user-visible outcome a non-coder can check. Example: "Sign in, create a project, reload, and the project is listed." If the request has none, ask for one.

Done when the check passes against the running product, has been shown to fail on a deliberate break, and the evidence below is attached. If the check ran and failed, report the result as failed. If it could not run, report it as inconclusive.

## Steps

1. **Get the check.** Use the issue's acceptance checks under `acceptance/` when they exist; you do not edit them. Otherwise write the check in its own PR first. It must exercise the feature through its normal entry point and assert the outcome from the finish condition. Read persisted data back when the feature writes data. Done when the check runs and fails because the feature is missing.
2. **Build the feature.** Change only what the request needs, with no unrequested refactors, renames, or dependency bumps. Follow the supported path rather than copying an existing workaround. Done when the diff covers the request and nothing unrelated.
3. **Run the check.** Run it against the real product with `verify-workflow` or the equivalent command from the [verification catalog](../verification/README.md). If no command exists, run the scenario by hand and record each step. Done when it passes.
4. **Prove the check can fail.** Break the feature once on purpose through the same path, confirm the check fails on the expected assertion, then restore and confirm it passes. Done when both runs are recorded.
5. **Cover more than the happy path.** Try empty, huge, malformed, and duplicate input, slow or failed network, dates and time zones, a second user or concurrent run, and restart with persisted data where they apply. Done when each applicable case passes. A failing case blocks done unless the owner agrees to defer it in a tracked issue.
6. **Sweep blind spots.** Confirm you did not weaken assertions to pass, mock out the code under test, or edit acceptance checks in the same PR as the code. Check that no secrets or personal data reached code, logs, or commits. Update docs and examples the change made wrong. Done when each applicable risk is named with how it was handled.

## Judgment calls

When the request does not settle a call, follow [decide or ask](../docs/judgment.md). Record a decided call in the [decision log](../docs/decisions.md) when a later agent could face it again.

## Evidence

Put this in the PR description under an `Evidence` or `Before/After` heading, or in the final report when there is no PR, so a reviewer can inspect it without rerunning anything:

- The finish condition and a line `Result: passed`, `Result: failed`, or `Result: inconclusive`. Only passed can merge.
- Judgment calls you decided, and any you asked about.
- The failing check from step 1, before the feature existed.
- The command, target, and revision for each run.
- The passing check and the deliberate-break failure, with the failing assertion.
- Logs, screenshots, or traces showing the user-visible outcome.

Never write "works" or "tested" without command output behind it: a fenced block with the `$ command` line and its output, or an image or video uploaded to GitHub. The [proof check](../verification/README.md#require-proof-in-every-pr) fails a PR whose description lacks it.

## Inconclusive

If the check cannot run, report the result as inconclusive, not passed. State what blocked it (missing command, environment, or test data), what you ran instead, and what someone must do to run the real check. Report setup failures separately from assertion failures.
