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
| End-to-end scenarios live outside the codebase, like a holdout set, because a stored test "can be lazily rewritten to match the code." | Fold into [#16] | That issue already keeps acceptance checks out of the implementer's control. |
| A satisfaction score replaces pass/fail: the fraction of observed runs through all scenarios that likely satisfy the user. | Reject | The first workflow needs a clear pass/fail check; the catalog's `verify-agent` row covers trial thresholds if behavior varies. |
| Behavioral clones of third-party services, such as Okta, Jira, and Slack, let scenarios run beyond production rate limits. | Reject for now | No integrations exist yet; revisit if [#14] picks a stack with third-party services. |
| "Code must not be written by humans" and "Code must not be reviewed by humans." | Reject | Conflicts with [#5], which starts with human approval and expands autonomy only on evidence. |

[#5]: https://github.com/j-ctang/tangerine-works/issues/5
[#14]: https://github.com/j-ctang/tangerine-works/issues/14
[#16]: https://github.com/j-ctang/tangerine-works/issues/16
