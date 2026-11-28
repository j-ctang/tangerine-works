# Verification catalog

Use this catalog when adding CI to a product repo. The commands below are suggested entry points for scripts implemented in that repo. Each repo supplies its build commands, supported targets, fixtures, and user journeys. Use its existing test runner where possible and call the same entry points locally and in CI.

## Pull request checks

| Suggested command | What passes | When to run |
| --- | --- | --- |
| `verify-static` | Applicable formatting, lint, compiler or type checks pass. Architecture rules reject forbidden dependencies where the repo defines those boundaries. | Every code PR. |
| `verify-tests` | Unit and integration tests pass against isolated fixtures. Assert outputs and state changes callers can observe. | Every code PR. |
| `verify-workflow <target> <scenario>` | Start with known test data, wait for readiness, exercise the normal entry point, and assert the expected outcome. Read persisted data back when applicable. | On PRs affecting the workflow or its dependencies. |
| `verify-regression <base> <candidate> <scenario>` | Run the same check against both revisions. The base fails on the expected assertion and the candidate passes. For a new feature, a deliberate break can establish that the check detects failure. | When adding a regression check or establishing a new critical check. |
| `verify-compat <baseline> <candidate>` | An existing supported consumer can still use the public API, protocol, or schema after the change. | PRs touching public interfaces and before release. |
| `verify-privacy <target>` | After opt-out, a test server sees no disallowed telemetry. Also exercise the enabled path so the check can detect whether telemetry is working at all. | Changes to telemetry, consent, or the transport they use. |
| `verify-downstream <artifact>` | Install the candidate in a representative dependent project and run its normal workflow. | Changes to packages, plugins, SDKs, or other artifacts consumed downstream. |

For bug fixes, record the original reproduction, the log or experiment that locates the first incorrect behavior, and the passing rerun. A reviewer can challenge weak assertions or missing causal evidence. Automated review findings block only when a rerun proves them; unproven comments stay advisory.

## Keep acceptance checks separate from the code they judge

An agent that writes the code and also edits the checks that judge it can make a broken change pass by weakening the check. Treat acceptance checks and scenarios as a separate change with its own review.

- Keep acceptance checks and scenarios under one path the repo names, apart from unit tests that change with the code.
- Change that path in its own PR. Review it for what the check proves, not whether the code passes.
- Run a CI guard that fails a PR touching both that path and other files. Load the guard from the base branch so the PR cannot edit it.
- Make the guard a required status check so a flagged PR cannot merge.
- Where possible, run checks the implementing agent cannot read or edit, and block the PR when they fail.

In this repo, acceptance checks and scenarios live under `acceptance/`. The [acceptance separation workflow](../.github/workflows/acceptance-separation.yml) fails any PR that changes `acceptance/` or the guard itself together with other files. Its [guard script](../.github/scripts/check-acceptance-separation.sh) reads changed paths on stdin, so you can run it locally:

```sh
git fetch origin main
git diff --name-only --no-renames origin/main... | .github/scripts/check-acceptance-separation.sh
```

The guard covers only the paths it names. When checks depend on runner config, fixtures, or helpers outside `acceptance/`, move them under `acceptance/` or add their paths to the guard.

[StrongDM keeps end-to-end scenarios outside the codebase](https://factory.strongdm.ai/) so agents cannot rewrite them. [Spotify runs verifiers the agent cannot see](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3) and blocks the PR when they fail.

## Require proof in every PR

An owner who does not read code trusts a PR through its evidence, so a PR without proof fails a check. The [PR evidence workflow](../.github/workflows/pr-evidence.yml) runs on every PR open, edit, push, reopen, and ready-for-review. It fails unless the description has:

- A heading named `Evidence` or `Before/After`, at any level. The section runs to the next heading of the same or higher level.
- Under it, a line `Result: passed`, `Result: failed`, or `Result: inconclusive`. The last such line counts. Only `passed` can merge; a failing or inconclusive result goes back to the owner.
- For a code change, at least one of: an image or video uploaded to GitHub (a `github.com/user-attachments/` or `user-images.githubusercontent.com` link, which is what dragging a file into the description produces), or a fenced code block that has a line starting with `$ ` for the command and at least one line of output after it. An image with an empty or non-GitHub link, a code block holding only `ok`, and anything inside a comment or inline code do not count.
- For a docs-only change, written evidence of what was checked is enough. A PR is docs-only when every changed path, including the old path of a rename, ends in `.md`.

The failure message names each missing piece. Editing the description reruns the check, and a newer run cancels an older one for the same PR. The check proves evidence is present, not that it is true; reviewers still judge it.

Like the acceptance guard, the workflow loads from the base branch and never runs PR code. It reads the description and changed files from the API and fails closed if either cannot be read. The workflow first runs the script's [sample tests](../.github/scripts/test-check-pr-evidence.sh) and shellcheck from the base branch. Its [check script](../.github/scripts/check-pr-evidence.sh) reads the description on stdin and the changed paths from a file, so you can run it locally:

```sh
# An open PR
gh pr view <number> --json body --jq .body | .github/scripts/check-pr-evidence.sh <(gh pr diff <number> --name-only)
# A draft description before opening the PR
.github/scripts/check-pr-evidence.sh <(git diff --name-only origin/main...) < description.md
# Sample descriptions
.github/scripts/test-check-pr-evidence.sh
```

The last command runs the check against sample descriptions, including empty, fake, failed, and inconclusive evidence. To block merging, make `PR evidence / check` a required status check.

## Platform and release checks

Run the same core scenario and assert the same outcome on each supported target. Keep one short feature map entry per scenario with the user entry point, command, expected result, and evidence.

| Target | Test environment |
| --- | --- |
| iOS | Build and install the simulator-compatible app on an iOS simulator. Verify signed distribution builds on a compatible device or distribution test channel when applicable. |
| Android | Build and install the app on an Android emulator. For an app bundle, test the installable APKs produced from the candidate bundle. |
| macOS | Install and launch the candidate package on macOS. Test each supported architecture where behavior differs. |
| Linux | Install and launch the candidate package in a clean environment for each supported package format or distribution combination. |
| Windows | Install and launch the candidate package on Windows. Test each supported architecture where behavior differs. |

| Suggested command | What passes | When to run |
| --- | --- | --- |
| `verify-package <target> <artifact> <scenario>` | Install the supplied candidate into a clean environment, launch it, and run the core scenario. Record the artifact version or digest with the result. | Every distributable release candidate. |
| `verify-upgrade <target> <previous-artifact> <candidate-artifact>` | Create representative data using the previous supported release, install the candidate over it, and confirm the data and core workflow survive. | From the second release onward. Include older starting versions when supported. |
| `verify-size <baseline-artifact> <candidate-artifact>` | Report the size delta between equivalent artifacts for the same target and architecture. Once a budget is set, fail on growth beyond it. | When mobile or desktop packages are built, with release checks once a budget exists. |

## Scheduled and risk-specific checks

| Suggested command | What passes | When to run |
| --- | --- | --- |
| `verify-repeat <target> <scenario> <iterations>` | Repeat the smoke scenario from clean state. Preserve first-attempt failures and report which iterations failed. | Scheduled or when diagnosing flaky workflows. |
| `verify-live <integration>` | A small operation against the real service succeeds with test credentials. Record dependency failures separately from product assertion failures. | Scheduled or before release for live integrations. |
| `verify-performance <baseline> <candidate>` | Comparable runs report startup, latency, or another user-relevant metric. Fail only against an agreed budget. | Performance-sensitive changes or scheduled comparisons. |
| `verify-fuzz <surface> <time-budget>` | Generated inputs or action sequences preserve documented properties. Record a seed and reproducer for failures. | Input-heavy or stateful surfaces, generally on a schedule. |
| `verify-invariant <model>` | A model checker finds no counterexample within the stated assumptions and bounds. A deliberate violation produces a counterexample. | Changes affecting a modeled invariant, such as exclusive retry ownership. |
| `verify-mutations <suite>` | Report deliberately changed behavior that the suite fails to detect. Review survivors for meaningful coverage gaps. | When assessing test strength in a critical area. |
| `verify-agent <scenario-set> <trials>` | Repeated runs meet the chosen outcome threshold. Assert state directly where possible and retain traces for failures. | Changes to model, prompts, or tools in products with variable agent behavior. |

Use nonzero exit status for a failed check. Report setup failures and skipped or inconclusive runs distinctly. Capture the command, target, revision, assertions, and useful logs or screenshots. Tear down test processes and state after each run.

## Public examples

- [VS Code repeated smoke tests](https://github.com/microsoft/vscode/blob/main/build/azure-pipelines/product-smoke-flaky.yml)
- [Firefox installer checks](https://github.com/mozilla-firefox/firefox/blob/main/taskcluster/kinds/linux-install-test/kind.yml) and [telemetry tests](https://firefox-source-docs.mozilla.org/toolkit/components/telemetry/internals/integration_tests/index.html)
- [Chromium Android size checks](https://chromium.googlesource.com/chromium/src/%2B/main/docs/speed/binary_size/android_binary_size_trybot.md) and [stable interface presubmit](https://github.com/chromium/chromium/blob/8ee2bd397df8723cd7faafdbb1c2fcc42e6883f7/PRESUBMIT.py#L3490)
- [React Native device and native runtime tests](https://github.com/react/react-native/blob/main/.github/workflows/test-all.yml)
- [Node.js live internet checks](https://github.com/nodejs/node/blob/main/.github/workflows/test-internet.yml)
- [Homebrew package and dependent checks](https://github.com/Homebrew/brew/blob/main/docs/Manpage.md#test-bot-options-formula)
- [PostgreSQL cross-version upgrade checks](https://www.postgresql.org/message-id/CAD5tBc%2BGrGjZydKHw1s-fdPOD%2BySw7RyjmQqMhwMVXgpK5pAnA%40mail.gmail.com)

The workflow and evidence conventions draw on [Lauren Tan's verification guide](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/06-verify-and-ship.md) and [ai-engineering-skills' CI and diagnosis notes](https://github.com/j-ctang/ai-engineering-skills/blob/2cfc15724cd57a92fc38c12e2005c13fecab0918/docs/notes/phase-1-lessons.md#L49-L73).
