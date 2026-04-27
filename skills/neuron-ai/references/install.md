# Install — Fresh Neuron AI App

End-to-end setup for a brand-new PHP project using Neuron AI.

## Prerequisites

- PHP ≥ 8.1 (`php -v`)
- Composer (`composer --version`)
- API key for at least one provider (Anthropic, OpenAI, etc.) OR local Ollama

## 1. Init project

```bash
mkdir my-agent && cd my-agent
composer init -n --name=acme/my-agent --require=php:^8.1 --autoload=src/
composer require neuron-core/neuron-ai
composer require vlucas/phpdotenv   # optional, for .env loading
```

`composer.json` autoload block (Composer should produce something like):

```json
{
    "autoload": { "psr-4": { "App\\": "src/" } }
}
```

## 2. Env file

```bash
cat > .env <<'EOF'
ANTHROPIC_API_KEY=sk-ant-xxxxxxxx
ANTHROPIC_MODEL=claude-3-5-sonnet-20241022
INSPECTOR_INGESTION_KEY=         # optional — adds tracing
EOF
echo '.env' >> .gitignore
```

## 3. Generate first agent

```bash
./vendor/bin/neuron make:agent App\\Neuron\\MyAgent
```

This creates `src/Neuron/MyAgent.php`. Edit `provider()` to use the env vars:

```php
<?php

declare(strict_types=1);

namespace App\Neuron;

use NeuronAI\Agent\Agent;
use NeuronAI\Agent\SystemPrompt;
use NeuronAI\Providers\AIProviderInterface;
use NeuronAI\Providers\Anthropic\Anthropic;

class MyAgent extends Agent
{
    protected function provider(): AIProviderInterface
    {
        return new Anthropic(
            key: $_ENV['ANTHROPIC_API_KEY'],
            model: $_ENV['ANTHROPIC_MODEL'],
        );
    }

    public function instructions(): string
    {
        return (string) new SystemPrompt(
            background: ['You are a helpful AI assistant.'],
        );
    }
}
```

## 4. Runner script

`run.php`:

```php
<?php

declare(strict_types=1);

require __DIR__ . '/vendor/autoload.php';

use Dotenv\Dotenv;
use App\Neuron\MyAgent;
use NeuronAI\Chat\Messages\UserMessage;

Dotenv::createImmutable(__DIR__)->load();

$prompt = $argv[1] ?? 'Hello, who are you?';
$response = MyAgent::make()->chat(new UserMessage($prompt))->getMessage();

echo $response->getContent() . PHP_EOL;
```

Run:

```bash
php run.php "What is PHP?"
```

## 5. Project structure (recommended)

```
my-agent/
├── .env
├── .gitignore
├── composer.json
├── run.php
├── src/
│   ├── Neuron/
│   │   ├── MyAgent.php
│   │   ├── Tools/
│   │   │   └── WeatherTool.php
│   │   └── Workflows/
│   │       └── MyWorkflow.php
│   └── ...
├── tests/
│   └── MyAgentTest.php
├── evaluators/
│   └── MyEvaluator.php
└── vendor/
```

Add to `composer.json`:

```json
{
    "autoload-dev": {
        "psr-4": {
            "App\\Tests\\": "tests/",
            "App\\Evaluators\\": "evaluators/"
        }
    },
    "scripts": {
        "test": "phpunit",
        "evaluate": "neuron evaluation evaluators"
    }
}
```

Run `composer dump-autoload` after editing.

## 6. Add tests / evaluations (optional but recommended)

```bash
composer require --dev phpunit/phpunit ^10
mkdir -p tests evaluators
```

For test boilerplate → `references/test-engineer.md`.
For evaluator boilerplate → `references/evaluation-engineer.md`.

## 7. Add Inspector tracing (optional)

Sign up at https://inspector.dev → set `INSPECTOR_INGESTION_KEY` in `.env`. Tracing is automatic — no code changes.

## Common scaffold commands

```bash
./vendor/bin/neuron make:agent      App\\Neuron\\MyAgent
./vendor/bin/neuron make:tool       App\\Neuron\\Tools\\MyTool
./vendor/bin/neuron make:rag        App\\Neuron\\MyRAG
./vendor/bin/neuron make:workflow   App\\Neuron\\Workflows\\MyWorkflow
./vendor/bin/neuron make:node       App\\Neuron\\Workflows\\Nodes\\MyNode
./vendor/bin/neuron make:event      App\\Neuron\\Workflows\\Events\\MyEvent
./vendor/bin/neuron make:middleware App\\Neuron\\Workflows\\Middleware\\MyMiddleware
./vendor/bin/neuron make:evaluator  App\\Evaluators\\MyEvaluator
```

Windows uses `.\vendor\bin\neuron` and single backslashes.

## Verify install

```bash
./vendor/bin/neuron --version          # Confirms CLI works
composer show neuron-core/neuron-ai    # Shows installed version
php -r "require 'vendor/autoload.php'; new ReflectionClass('NeuronAI\\Agent\\Agent');"  # FQN exists
```

If `make:agent` fails on Unix → use double-backslashes in shell: `App\\Neuron\\MyAgent`.

## Framework FQN reference (verified against src/)

| Class | FQN |
|-------|-----|
| Agent | `NeuronAI\Agent\Agent` |
| RAG | `NeuronAI\RAG\RAG` |
| Workflow | `NeuronAI\Workflow\Workflow` |
| SystemPrompt | `NeuronAI\Agent\SystemPrompt` |
| UserMessage | `NeuronAI\Chat\Messages\UserMessage` |
| AssistantMessage | `NeuronAI\Chat\Messages\AssistantMessage` |
| Tool | `NeuronAI\Tools\Tool` |
| McpConnector | `NeuronAI\MCP\McpConnector` |
| Anthropic | `NeuronAI\Providers\Anthropic\Anthropic` |
| OpenAI | `NeuronAI\Providers\OpenAI\OpenAI` |

When in doubt — `find vendor/neuron-core/neuron-ai/src -name 'Class.php'`.
