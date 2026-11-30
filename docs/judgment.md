# Decide or ask

Agents meet calls the request does not settle. A good call is one the owner would have made, recorded so the owner can check and reverse it.

## Sort the call

Answer three questions:

| Question | Agent decides | Owner decides |
| --- | --- | --- |
| Can it be undone cheaply? | A revert, a config change, or restoring a merged branch undoes it. | Deletes what cannot be restored, such as unmerged branches, data, or rewritten history on `main`. Or it is released, sent, or paid for. |
| How far does it reach? | One change, or tools that only developers run. | A runtime dependency, a language or framework, a public interface, or people and systems outside the repo. |
| Whose call is it? | Implementation choices inside the request. | Product direction, licensing, spending, security posture, and public statements. |

- **Security posture** covers permissions, secrets, authentication, required checks, and branch protection.
- **Public statements** are releases, announcements, posts, and messages to people outside the repo. Commits, PRs, and issues in this repo are normal work.
- **Merging** is not a judgment call. A PR merges automatically when every gate passes; see [what Tangerine Works is](product.md). Adding, removing, or loosening a gate is security posture.

Decide only when every answer falls in the agent column. If any answer is unclear, ask. When asking, give the options, a recommendation, and what each option costs.

The owner can delegate a call explicitly. The agent then decides it and records it as delegated.

## Look it up first

Before judging, check for a written default: this file, the [decision log](decisions.md), the [verification catalog](../verification/README.md), the [playbooks](../playbooks/), and the issue being worked. Follow a default when one exists. Record every answer the owner gives as a default, so the next agent looks it up instead of asking again.

