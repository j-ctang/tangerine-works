# Decide or ask

Agents meet calls the request does not settle. A good call is one the owner would have made, recorded so the owner can check and reverse it.

## Sort the call

Answer three questions:

| Question | Agent decides | Owner decides |
| --- | --- | --- |
| Can it be undone cheaply? | A revert or config change undoes it. | Published, deleted, sent, or paid for. |
| How far does it reach? | One change or one repo's internals. | People or systems outside the repo. |
| Whose call is it? | Technical defaults and implementation choices. | Product direction, licensing, spending, security posture, and anything public. |

Decide only when every answer falls in the agent column. Otherwise ask, with the options, a recommendation, and what each option costs.

## Look it up first

Before judging, check for a written default: this file, the [decision log](decisions.md), the [verification catalog](../verification/README.md), the [playbooks](../playbooks/), and the issue being worked. Follow a default when one exists. When a call comes up twice with no default, record one so the next agent looks it up instead.
