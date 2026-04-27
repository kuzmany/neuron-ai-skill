---
name: neuron-ai
description: Build PHP AI agentic applications with the Neuron AI framework (neuron-core/neuron-ai). Use when user wants to create AI agents in PHP, chatbots, RAG systems, custom workflows, MCP integrations, structured output extraction, or any agentic app on top of Neuron. Covers Agent, Tools/Toolkits, RAG, Workflow, Structured Output, Evaluation, Testing, Debugging.
references:
  - install
  - agent-builder
  - tool-creator
  - workflow-architect
  - rag-specialist
  - structured-output
  - evaluation-engineer
  - test-engineer
  - debugger
---

# Neuron AI Skill

PHP agentic framework. Build agents, RAG, workflows, MCP integrations.

Source of truth:
- Lib: https://github.com/neuron-core/neuron-ai
- Docs: https://docs.neuron-ai.dev (source: https://github.com/neuron-core/neuron-php-doc)

## When this skill applies

User asks to:
- Create AI agent in PHP (chat, stream, structured output)
- Add tools / toolkits / MCP servers to agent
- Build RAG (vector store + embeddings + retrieval)
- Build custom event-driven workflow with nodes
- Test, evaluate, or debug a Neuron agent

## Architecture (one diagram, memorize)

```
RAG ──extends──► Agent ──built on──► Workflow
                   │                    │
Tools ◄────────────┤                    │
Providers ◄────────┤                    │
Chat ◄─────────────┴────────────────────┘  (shared)
```

**Workflow** = foundation (event-driven nodes). **Agent** = workflow composing chat/stream/structured nodes. **RAG** = Agent + retrieval.

## Quickstart — new app from scratch

```bash
# 1. Init project (autoload App\ → src/)
mkdir my-agent-app && cd my-agent-app
composer init -n --name=acme/my-agent --require=php:^8.1 --autoload="src/"
composer require neuron-core/neuron-ai vlucas/phpdotenv

# 2. Scaffold agent class → src/Neuron/MyAgent.php
./vendor/bin/neuron make:agent App\\Neuron\\MyAgent
composer dump-autoload

# 3. Wire .env (provider key)
cat > .env <<'EOF'
ANTHROPIC_API_KEY=sk-ant-...
ANTHROPIC_MODEL=claude-sonnet-4-5
INSPECTOR_INGESTION_KEY=
EOF

# 4. Create run.php (see references/install.md for full template), then:
php run.php "Hello, who are you?"
```

Full runner template + project layout in `references/install.md`.

Make commands available:

| Command | Generates |
|---------|-----------|
| `make:agent <FQN>` | Agent class |
| `make:tool <FQN>` | Tool class |
| `make:rag <FQN>` | RAG class |
| `make:workflow <FQN>` | Workflow class |
| `make:node <FQN>` | Workflow Node |
| `make:event <FQN>` | Workflow Event |
| `make:middleware <FQN>` | Workflow Middleware |
| `make:evaluator <FQN>` | Evaluator class |

CLI: `./vendor/bin/neuron <command>`. Use `vendor/bin/neuron evaluation <dir>` to run evaluations.

## Decision tree

First-time install / project setup → `references/install.md`

```
What user wants
├─ Agent (chat/stream/structured) ──────────► references/agent-builder.md
├─ Tool / Toolkit / MCP ────────────────────► references/tool-creator.md
├─ Custom workflow / nodes / events ────────► references/workflow-architect.md
├─ RAG (vector + retrieval) ────────────────► references/rag-specialist.md
├─ Structured output (DTO + schema) ────────► references/structured-output.md
├─ Evaluations (datasets + assertions) ─────► references/evaluation-engineer.md
├─ Tests (FakeAIProvider, etc.) ────────────► references/test-engineer.md
└─ Debug / monitor (Inspector, observers) ──► references/debugger.md
```

## Core mental model

**Agent** = class extending `NeuronAI\Agent\Agent`. Two required methods:
- `provider()` → AIProviderInterface (Anthropic, OpenAI, Ollama, etc.)
- `instructions()` → string (use `SystemPrompt` class)

Optional overrides: `tools()`, `chatHistory()`, `middleware()`.

Three execution modes on every agent:
- `chat(UserMessage)` → AssistantMessage (sync)
- `stream(UserMessage)` → Generator of chunks
- `structured(UserMessage, DtoClass)` → typed DTO

## Providers (built-in)

Anthropic, OpenAI, AzureOpenAI, Gemini, VertexAI, Mistral, HuggingFace, Deepseek, Grok, Cohere, Ollama (local), AWSBedrockRuntime, ZAI.

```php
new Anthropic(key: $_ENV['ANTHROPIC_API_KEY'], model: 'claude-sonnet-4-5')
new OpenAI(key: $_ENV['OPENAI_API_KEY'], model: 'gpt-4o')
new Ollama(baseUrl: 'http://localhost:11434', model: 'llama3')
```

Verify current model IDs against provider docs before shipping (Anthropic, OpenAI rotate model names).

## Built-in toolkits

`MySQLToolkit`, `PostgreSQLToolkit`, `CalculatorToolkit`, `FileSystemToolkit`, `TavilyToolkit`, `JinaToolkit`, `SESToolkit`, `CalendarToolkit`, `SupadataYouTubeToolkit`.

```php
protected function tools(): array {
    return [
        ...CalculatorToolkit::make(),
        ...MySQLToolkit::make($this->pdo)->exclude([MySQLWriteTool::class]),
    ];
}
```

## Vector stores (RAG)

Pinecone, Chroma, Qdrant, Elasticsearch, Typesense, Milvus, Redis, Weaviate, PgVector, Memory (testing).

## Code standards (lib enforces these)

- `declare(strict_types=1);`
- PHP 8.1+ (enums, constructor promotion)
- PSR-12, PHPStan level 5
- `protected` (never `private`) for non-public members
- `StaticConstructor` trait → `::make()` factory
- 100% type coverage

## Verification before declaring done

- Library version: check `composer.json` for `neuron-core/neuron-ai` actual installed version (`composer show neuron-core/neuron-ai`)
- API surface drifts. Before citing class/method: confirm in `vendor/neuron-core/neuron-ai/src/` or live docs
- Run agent at least once (`php run.php`) — don't ship without invoking

## Inspector (observability)

Set `INSPECTOR_INGESTION_KEY` env var → automatic tracing of LLM calls, tool calls, RAG retrieval. No code changes. https://inspector.dev

## Reference index

| File | Topic |
|------|-------|
| `references/install.md` | Fresh install, project layout, env, first run |
| `references/agent-builder.md` | Agent class, providers, chat/stream/structured, history, multi-modal, middleware |
| `references/tool-creator.md` | Tool/Toolkit, ToolProperty/Array/Object, MCP (stdio/http/sse), filtering |
| `references/workflow-architect.md` | Nodes, Events, WorkflowState, interruptions, persistence, checkpoints, middleware, streaming |
| `references/rag-specialist.md` | Vector stores, embeddings providers, loaders, chunkers, retrieval strategies, pre/post processors |
| `references/structured-output.md` | SchemaProperty, validation rules, nested objects, enums, polymorphic anyOf |
| `references/evaluation-engineer.md` | Evaluators, datasets, assertions (incl. AgentJudge), output drivers, CI |
| `references/test-engineer.md` | FakeAIProvider, FakeVectorStore, FakeEmbeddings, FakeMcpTransport, FakeMiddleware |
| `references/debugger.md` | Inspector, EventBus, custom observers, logging, common scenarios |

## Refresh references from upstream

Reference files (excluding `install.md`) are mirrored from `neuron-core/neuron-ai/skills/`. Refresh them when lib releases new framework features:

```bash
bash ~/.claude/skills/neuron-ai/refresh.sh
```

<!-- SOURCE_VERSION_BEGIN -->
_References synced from [neuron-core/neuron-ai](https://github.com/neuron-core/neuron-ai) @ `789f5d0380ae` (2026-04-20T19:12:27+02:00). Refresh: `bash ~/.claude/skills/neuron-ai/refresh.sh`._
<!-- SOURCE_VERSION_END -->
