# Bug fix playbook

Use this when existing behavior is wrong. For new behavior, use the [feature playbook](feature.md).

## Finish condition

Before changing code, write the pass/fail condition in plain words a non-coder can check. Example: "Add an item, restart the app, and the item is still there." If the request has none, ask for one.

Done when the reproduction fails on the old revision, passes on the fix, and the evidence below is attached. If the check ran and failed, report the result as failed. If it could not run, report it as inconclusive.

## Steps

1. **Reproduce.** Run the reported scenario through its normal entry point and capture the failing output. Done when the symptom appears on demand.
2. **Locate.** Add logs or run experiments until you find where behavior first goes wrong, not just where it surfaces. Done when you can point to the first incorrect value, state, or call with evidence.
3. **Fix the root cause.** Change that point. Do not swallow errors, add retries, widen timeouts, or special-case the input. Change only what the fix needs. Remove diagnostic logs added in step 2. Done when the diff touches the cause and nothing unrelated.
4. **Rerun.** Repeat the reproduction from step 1 unchanged. Done when the symptom is gone and the underlying invariant holds where practical.
5. **Prove the check can fail.** Turn the reproduction into a regression check that asserts what a caller or user observes. Run it on the old revision and on the fix, using `verify-regression` from the [verification catalog](../verification/README.md) or the repo's equivalent command. If neither exists, run it by hand on both revisions and record each command. Done when the old revision fails on the expected assertion and the fix passes.
6. **Cover nearby cases.** Try empty, huge, malformed, and duplicate input, slow or failed network, dates and time zones, a second user or concurrent run, and restart with persisted data where they apply. Done when each applicable case passes. A failing case blocks done unless the owner agrees to defer it in a tracked issue.
7. **Sweep blind spots.** Before reporting, confirm you did not weaken or edit existing assertions to pass, or mock out the code under test. Done when each applicable risk is named with how it was handled.

If a mitigation is shipped instead of the root fix, label it temporary and track the root fix in an issue.

## Judgment calls

When the request does not settle a call, follow [decide or ask](../docs/judgment.md). Record a decided call in the [decision log](../docs/decisions.md) when a later agent could face it again.

## Evidence

Put this in the PR description under an `Evidence` or `Before/After` heading, or in the final report when there is no PR, so a reviewer can inspect it without rerunning anything:

- The finish condition and a line `Result: passed`, `Result: failed`, or `Result: inconclusive`. Only passed can merge.
- Judgment calls you decided, and any you asked about.
- The failing reproduction before the fix.
- The log or experiment that shows where behavior first goes wrong.
- The red/green regression run: command, both revisions, and the assertion that failed.
- The passing rerun, plus logs or screenshots when the bug is visible in the UI.

Never write "fixed" or "tested" without command output behind it: a fenced block with the `$ command` line and its output, or an image or video uploaded to GitHub. The [proof check](../verification/README.md#require-proof-in-every-pr) fails a PR whose description lacks it.

## Inconclusive

If the check cannot run, report the result as inconclusive, not passed. State what blocked it (missing command, environment, or test data), what you ran instead, and what someone must do to run the real check. Report setup failures separately from assertion failures.
