# Why one conversation, not a team of agents

v1 passed each task between specialist agents. Now one conversation writes the code and a separate agent reviews it.

| Finding | Source |
|---|---|
| Planning, coding and testing belong in one conversation | [Claude Code docs](https://code.claude.com/docs/en/sub-agents) |
| Delegating a task doesn't improve the answer, but a fresh reviewer does help | [Claude Code docs](https://code.claude.com/docs/en/best-practices) |
| Agents lose context at each handoff and use 3–10× more tokens | [Anthropic](https://claude.com/blog/building-multi-agent-systems-when-and-how-to-use-them) |
| With 2025 models, teams won on parallel tasks (+81%) and lost on sequential ones (−39 to −70%) | [Google Research](https://research.google/blog/towards-a-science-of-scaling-agent-systems-when-and-why-agent-systems-work/) |
| With newer models, such as Claude Sonnet 5, one agent matches or beats teams, usually for less | [Cambridge and Google, Dec 2026](https://arxiv.org/abs/2612.28759) |
| Parallel coding agents add 1–5 points at up to 3.8× the cost, more on hard tasks | [Lyu et al., Nov 2026](https://arxiv.org/abs/2611.33893) |
| Agents are too kind to their own work | [Anthropic](https://www.anthropic.com/engineering/harness-design-long-running-apps) |
| A reviewer with the author's base model, trained to review, still helps: 46% of its comments on agent-written PRs led to a change | [OpenAI, Dec 2025](https://alignment.openai.com/scaling-code-verification/) |

Teams still fit parallel research and large mechanical changes. v1 and this version weren't compared directly.
