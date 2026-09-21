# Bug fix playbook

## Finish condition

Before changing code, write the pass/fail condition in plain words a non-coder can check. Example: "Add an item, restart the app, and the item is still there." If the request has none, ask for one.

Done when the reproduction fails on the old revision, passes on the fix, and the evidence below is attached. Otherwise report the result as inconclusive.

## Steps

1. **Reproduce.** Run the reported scenario through its normal entry point and capture the failing output. Done when the symptom appears on demand.
2. **Locate.** Add logs or run experiments until you find where behavior first goes wrong, not just where it surfaces. Done when you can point to the first incorrect value, state, or call with evidence.
3. **Fix the root cause.** Change that point. Do not swallow errors, add retries, widen timeouts, or special-case the input. Change only what the fix needs. Done when the diff touches the cause and nothing unrelated.
4. **Rerun.** Repeat the reproduction from step 1 unchanged. Done when the symptom is gone and the underlying invariant holds where practical.

If a mitigation is shipped instead of the root fix, label it temporary and track the root fix in an issue.
