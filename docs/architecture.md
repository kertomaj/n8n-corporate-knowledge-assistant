# How document changes affect a conversation

```mermaid
flowchart TD
  D[Google Drive] --> I[Document Indexing]
  I -->|Versioned chunks| Q[(Qdrant)]
  I -->|Document status| P[(PostgreSQL)]
  T[Telegram] --> A[AI Assistant]
  A -->|Access, revision and history| P
  A -->|Active file and version pairs| Q
  A -->|Evidence and question| M[OpenAI]
  M --> V{Revision still current?}
  P --> V
  V -->|Yes| R[Send validated answer]
  V -->|No| W[Ask user to retry]
```

The indexer uses a PostgreSQL lock to prevent overlapping runs. A Drive modification timestamp identifies a version. The indexer splits text into 500-character chunks with 100 characters of overlap. PostgreSQL tracks which version is active while Qdrant can hold multiple versions.

A simulated 404 quarantines a missing file and preserves its vectors. Confirmed deletion follows a separate path that disables retrieval before removing indexed content. Restoring access allows validation and reactivation.

A document change increments a shared revision. The assistant loads up to five recent exchanges for the same user and revision. Any revision change resets the context for all users. A final revision check reduces the risk of sending stale information, but database checks and Telegram delivery are separate operations.
