# Corporate Knowledge Assistant

A Telegram assistant that answers employee questions from Google Docs and links back to the source. Built with self-hosted n8n, PostgreSQL, Qdrant and OpenAI for a fictional company, NovaTech Solutions.

**What happens when a policy disappears?** In the demo, the assistant quoted 40 days of annual leave. After a simulated Drive 404, the same question produced no leave allowance. Restoring the document brought the answer back. The old chat still existed, but its revision no longer matched.

## Four workflows

| Workflow | Responsibility |
| --- | --- |
| [AI Assistant](workflows/ai-assistant.json) | Check Telegram access, retrieve current evidence, validate the answer and save conversation context |
| [Document Indexing](workflows/document-indexing.json) | Compare Drive versions, index changes and reconcile missing files |
| [Error Handler](workflows/error-handler.json) | Attempt to release the failed execution’s lock and alert the operator |
| [Lock Watchdog](workflows/lock-watchdog.json) | Report stale locks and schedule data retention |

## Workflow screenshots

### AI Assistant

![AI Assistant workflow](ai-assistant.webp)

### Document Indexing

![Document Indexing workflow](document-indexing.webp)

### Error Handler

![Error Handler workflow](error-handler.webp)

### Lock Watchdog

![Lock Watchdog workflow](lock-watchdog.webp)

## Try the demo

Start with the [deployment guide](docs/deployment.md) and [database schema](sql/schema.sql). The exports are inactive templates. Supply credentials, IDs and a model before enabling them.

[Architecture](docs/architecture.md) · [Security boundaries](docs/security.md) · [Test results and reproduction](docs/testing.md)

Five manual Telegram requests took **4–11 seconds**, with a median of **6 seconds**. These observations describe the original demo environment.

Andrii Berendiaiev · [GitHub](https://github.com/kertomaj)
