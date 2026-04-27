# neuron-ai-skill

Claude Code / [skills.sh](https://skills.sh) agent skill for **[Neuron AI](https://github.com/neuron-core/neuron-ai)** — the PHP agentic framework. Build AI agents, RAG systems, tools, MCP integrations, and event-driven workflows in PHP.

## Install

Via [skills.sh](https://skills.sh):

```bash
npx skills add kuzmany/neuron-ai-skill
```

Or manually clone into Claude's skills directory:

```bash
git clone https://github.com/kuzmany/neuron-ai-skill.git
cp -r neuron-ai-skill/skills/neuron-ai ~/.claude/skills/
```

Verify install:

```bash
ls ~/.claude/skills/neuron-ai/SKILL.md
```

## What it does

Triggers automatically when you ask Claude to build PHP AI agents, e.g.:

- *"Create a Neuron AI agent that summarizes YouTube videos"*
- *"Build a RAG chatbot in PHP with Pinecone"*
- *"Add an MCP server connection to my agent"*
- *"Write tests for my Neuron agent using FakeAIProvider"*
- *"Set up a multi-step workflow with human-in-the-loop interruption"*

The skill provides Claude with:

- One-page architecture map (Workflow → Agent → RAG)
- Quickstart for `composer init` → `make:agent` → first run
- Decision tree routing to 9 detailed reference files
- Built-in providers, toolkits, vector stores, FQN reference table

## Coverage

| Topic | Reference |
|-------|-----------|
| First-time install + project layout | `references/install.md` |
| Agent class, providers, chat/stream/structured | `references/agent-builder.md` |
| Tool / Toolkit / MCP integrations | `references/tool-creator.md` |
| Custom workflows, nodes, events, interruptions | `references/workflow-architect.md` |
| RAG: vector stores, embeddings, retrieval | `references/rag-specialist.md` |
| Structured output (`SchemaProperty`, validation) | `references/structured-output.md` |
| Evaluations (datasets, assertions, AgentJudge) | `references/evaluation-engineer.md` |
| Tests with FakeAIProvider, FakeVectorStore, etc. | `references/test-engineer.md` |
| Debugging (Inspector, EventBus, observers) | `references/debugger.md` |

## Source of truth

The 8 framework reference files (everything except `install.md`) are mirrored verbatim from the upstream lib's own `skills/` directory:

- Lib repo: <https://github.com/neuron-core/neuron-ai>
- Lib skills: <https://github.com/neuron-core/neuron-ai/tree/main/skills>
- Docs: <https://docs.neuron-ai.dev>

## Refresh references

Re-sync references from upstream when the lib releases new framework features:

```bash
bash ~/.claude/skills/neuron-ai/refresh.sh
```

The script clones the upstream repo, overwrites mirrored references, and stamps the current commit SHA into `SKILL.md`.

## Requirements

- PHP ≥ 8.1 (in your project, not for the skill itself)
- Composer
- API key for at least one provider (Anthropic, OpenAI, Gemini, Mistral, etc.) OR local Ollama

## Contributing

Reference files mirror upstream — fix issues there first: <https://github.com/neuron-core/neuron-ai>.

`SKILL.md`, `references/install.md`, and `refresh.sh` are this skill's own — PRs welcome.

## License

MIT — matches upstream `neuron-core/neuron-ai`.
