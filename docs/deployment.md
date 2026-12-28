# Set up an isolated demo

1. Use self-hosted n8n with a public HTTPS webhook for Telegram, a private PostgreSQL database and a dedicated Qdrant collection. Keep schedules off during setup.
2. Run [schema.sql](../sql/schema.sql) once as an owner with role creation privileges in a fresh database on a cluster without a corporate_app role. This reconstructed schema is intended for a new demo. In psql create a login and set its password interactively.

```sql
CREATE ROLE assistant_login LOGIN INHERIT;
GRANT corporate_app TO assistant_login;
\password assistant_login
\prompt 'Your numeric Telegram user ID: ' telegram_id
INSERT INTO public.corporate_users(telegram_id,full_name) VALUES (:'telegram_id'::bigint,'Demo Tester');
```

3. Create corporate_knowledge in Qdrant. For text-embedding-3-small at default dimensions use a single 1536-dimensional cosine vector. Explicitly select the same embedding model in both workflows. Match the Qdrant credential and HTTP Request URLs to the same server. The template uses http://qdrant:6333 on a private Docker network. Configure authentication on HTTP nodes if required.
4. Copy the JSON files locally. Replace DRIVE_FOLDER_ID in both the Drive search and parent check, ADMIN_CHAT_ID in operator notifications and CHOOSE_CHAT_MODEL with an available tool-capable chat model. The example environment file is a checklist. It does not inject values into n8n.
5. Import all four copies. Assign Telegram, OpenAI, Google Drive OAuth (including Drive verification), Qdrant and PostgreSQL credentials in n8n. Use assistant_login for every PostgreSQL node including Check Stale Locks. In Document Indexing settings select Error Handler as the error workflow.
6. Put a sample Google Doc in the folder, e.g. “Employees receive 40 calendar days of paid annual leave per year.” Run indexing manually. Check corporate_documents and make sure workflow_locks is empty after completion. Test the assistant in a private chat using a dedicated bot.
7. Check the instance timezone, operator alerts and [test cases](testing.md) before publishing the workflows. Never run two Telegram triggers with the same bot token.
