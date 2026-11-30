# Factory practices

Decisions on practices other teams have published for running coding agents. Each is judged against this repo's thesis: build trust through verification before scaling output. There is no product code yet ([#14]), so most ideas fold into the issue that will build the matching check.

- **Adopt** applies to this repo now.
- **Fold into #N** means that issue carries the work.
- **Reject** gives the reason and, where it applies, when to revisit.

All outcomes and metrics below are self-reported by the teams that built the systems. None of the sources publishes data an outsider can check.

## StrongDM software factory

[Source](https://factory.strongdm.ai/)

| Practice | Decision | Reason |
| --- | --- | --- |
| End-to-end scenarios often live outside the codebase, like a holdout set, because a stored test "can be lazily rewritten to match the code." | Adopt | Acceptance checks live under `acceptance/` and change in their own PR; see [keep acceptance checks separate](../verification/README.md#keep-acceptance-checks-separate-from-the-code-they-judge). |
| A satisfaction score replaces pass/fail: the fraction of observed runs through all scenarios that likely satisfy the user. | Reject | The first workflow needs a clear pass/fail check; the catalog's `verify-agent` row covers trial thresholds if behavior varies. |
| Behavioral clones of third-party services, such as Okta, Jira, and Slack, let scenarios run at volumes and rates beyond production limits. | Reject for now | No integrations exist yet; revisit if [#14] picks a stack with third-party services. |
| "Code must not be written by humans" and "Code must not be reviewed by humans." | Adopt | Gates and evidence replace human review; see [what Tangerine Works is](product.md). The owner still writes the outcome. |

## pstack (Lauren Tan)

[Repo](https://github.com/cursor/plugins/tree/main/pstack) · [Verify guide](https://github.com/cursor/plugins/blob/main/pstack/docs/guide/06-verify-and-ship.md) · [Talk](https://www.youtube.com/watch?v=O_zcc6Xl12g)

| Practice | Decision | Reason |
| --- | --- | --- |
| "Go deep first" before running many agents. Without verification, more agents "only gets you more unchecked work to review." | Fold into [#5] | Parallel agents belong to a higher autonomy level that verification must earn first. |
| End each small unit of work in a check. "It compiles" is not evidence, so a change is exercised in the running product. | Fold into [#4] | Its verification policy already layers static checks under a workflow check. |
| A feature map indexes what the app does and what result proves each feature works. | Fold into [#13] | That issue defines the entry format. |
| Review keeps only findings a run proves, and the agent that judges a change is never the one that wrote it. | Fold into [#7] | #7 should add a review step that drops unproven findings and uses a fresh reviewer. |

The [talk](https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine) describes an inverse trust pyramid: static checks at the wide base, then runtime verification, then prose guidance, with human review at the costly tip. Its order for automation is lint, clean up, verify, then scale out.

## Spotify background coding agent

[Source](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3)

| Practice | Decision | Reason |
| --- | --- | --- |
| Verifiers activate from project contents and sit behind a tool that returns short failure messages, so "the agent doesn't know what the verification does and how" and its context stays small. | Fold into [#3] | That issue asks for concise, actionable failure output. |
| Verifiers run before a PR opens. "If one of the verifiers fails, the PR isn't opened." | Fold into [#4] | It makes the workflow check required for merge once the check catches a deliberate regression. |
| An LLM judge compares the diff with the original prompt and vetoes changes outside the request. Spotify reports it vetoes about a quarter of sessions and has no evals for it yet. | Fold into [#7] | Add it to that review step as an advisory scope check; an unevaluated judge should not block. |

## Anthropic C compiler

[Source](https://www.anthropic.com/research/building-c-compiler)

| Practice | Decision | Reason |
| --- | --- | --- |
| The verifier must be "nearly perfect, otherwise Claude will solve the wrong problem." Parallel agents helped when there were many distinct failing tests; on one large task, all 16 stalled on the same bug. | Fold into [#5] | Verifier reliability is the evidence for moving to more parallel work. |
| GCC served as a known-good oracle: most files built with GCC and the rest with the new compiler, so agents could fix different bugs in parallel. | Reject for now | A new product has no reference implementation; the catalog's `verify-regression` already compares against the base revision. Revisit if a reference implementation appears. |

## Cognition Devin testing

[Source](https://cognition.com/blog/testing-development)

| Practice | Decision | Reason |
| --- | --- | --- |
| Before testing, Devin writes a test plan that "must be grounded in source, not assumptions." | Fold into [#7] | The playbook already asks for a pass/fail finish condition up front; it should cite the changed code. |
| Devin states its expected behavior "right before performing an action" and marks each assertion passed, failed, or untested. | Fold into [#7] | Per-step assertions give reviewers inspectable evidence and keep untested apart from passed. |

## OpenAI harness engineering

[Source](https://openai.com/index/harness-engineering/)

| Practice | Decision | Reason |
| --- | --- | --- |
| Custom lint messages "inject remediation instructions into agent context." | Fold into [#3] | That issue already asks for actionable failure messages. |
| `AGENTS.md` is a short table of contents, and a structured `docs/` directory is the system of record. | Adopt | The README stays a short index of links; detail lives in `docs/` and `verification/`. |
| "Minimal blocking merge gates," because "corrections are cheap, and waiting is expensive." | Reject | It scales output before verification; OpenAI itself says this "would be irresponsible in a low-throughput environment." Revisit under [#5]. |

[#3]: https://github.com/j-ctang/tangerine-works/issues/3
[#4]: https://github.com/j-ctang/tangerine-works/issues/4
[#5]: https://github.com/j-ctang/tangerine-works/issues/5
[#7]: https://github.com/j-ctang/tangerine-works/issues/7
[#13]: https://github.com/j-ctang/tangerine-works/issues/13
[#14]: https://github.com/j-ctang/tangerine-works/issues/14
