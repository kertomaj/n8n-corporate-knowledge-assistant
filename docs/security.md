# Security boundaries

Use fictional documents in a dedicated folder. All active Telegram users share the indexed corpus. Department and role fields do not enforce per-document permissions. Restrict the bot to private chats and review Drive sharing separately.

Store secrets in n8n credentials. Keep Qdrant private. Review external model processing, Telegram delivery, operator alerts and execution logs before introducing sensitive information. Retrieved text is treated as untrusted input. Prompt instructions alone cannot guarantee injection resistance.

The example cleanup routine removes chat pairs after 30 days and security events after 90 days when scheduled. Review backups, n8n logs, Telegram messages and vector retention separately. Quarantine preserves vectors. A watchdog warning requires checking the owning execution before clearing any stale lock.
