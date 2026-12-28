-- Run once as a trusted owner in a fresh, dedicated PostgreSQL database.
BEGIN;
CREATE ROLE corporate_app NOLOGIN;
CREATE TABLE public.corporate_users (
 id serial PRIMARY KEY, telegram_id bigint UNIQUE NOT NULL, full_name varchar(255) NOT NULL,
 department varchar(100), role varchar(50) DEFAULT 'employee', is_active boolean NOT NULL DEFAULT true,
 created_at timestamptz DEFAULT now());
CREATE TABLE public.corporate_documents (
 file_id varchar(255) PRIMARY KEY, file_name varchar(255) NOT NULL, modified_at timestamptz NOT NULL,
 indexed_at timestamptz DEFAULT now(), chunks_count integer NOT NULL DEFAULT 0,
 is_active boolean NOT NULL DEFAULT true, quarantined_at timestamptz, quarantine_reason text);
CREATE TABLE public.workflow_locks (
 lock_name text PRIMARY KEY, execution_id text NOT NULL, locked_at timestamptz NOT NULL, expires_at timestamptz NOT NULL);
CREATE TABLE public.corporate_security_events (
 id bigserial PRIMARY KEY, telegram_id bigint, execution_id text, event_type text NOT NULL,
 severity text CHECK (severity IN ('low','medium','high','critical')), reason text,
 metadata jsonb, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE public.corporate_controlled_memory (
 id bigserial PRIMARY KEY, telegram_id bigint NOT NULL, knowledge_revision bigint NOT NULL,
 execution_id text UNIQUE NOT NULL, user_message text, assistant_message text, created_at timestamptz NOT NULL DEFAULT now());
CREATE INDEX memory_recent ON public.corporate_controlled_memory(telegram_id,knowledge_revision,id DESC);
CREATE TABLE public.corporate_knowledge_state (
 id integer PRIMARY KEY CHECK(id=1), revision bigint NOT NULL DEFAULT 1, updated_at timestamptz DEFAULT now());
INSERT INTO public.corporate_knowledge_state(id) VALUES (1);
CREATE FUNCTION public.bump_revision() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog AS $$
BEGIN
 IF TG_OP='UPDATE' THEN
  IF (OLD.file_id, OLD.modified_at, OLD.is_active, OLD.file_name) IS NOT DISTINCT FROM
     (NEW.file_id, NEW.modified_at, NEW.is_active, NEW.file_name) THEN RETURN NULL; END IF;
 END IF;
 UPDATE public.corporate_knowledge_state SET revision=revision+1, updated_at=now() WHERE id=1;
 RETURN NULL;
END; $$;
REVOKE ALL ON FUNCTION public.bump_revision() FROM PUBLIC;
CREATE TRIGGER document_revision AFTER INSERT OR UPDATE OR DELETE ON public.corporate_documents
 FOR EACH ROW EXECUTE FUNCTION public.bump_revision();
CREATE FUNCTION public.cleanup_corporate_data() RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog AS $$
BEGIN
 DELETE FROM public.corporate_controlled_memory WHERE created_at < now()-interval '30 days';
 DELETE FROM public.corporate_security_events WHERE created_at < now()-interval '90 days';
END; $$;
REVOKE ALL ON FUNCTION public.cleanup_corporate_data() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.cleanup_corporate_data() TO corporate_app;
GRANT USAGE ON SCHEMA public TO corporate_app;
GRANT SELECT ON public.corporate_users, public.corporate_knowledge_state TO corporate_app;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.corporate_documents TO corporate_app;
GRANT SELECT,INSERT,DELETE ON public.workflow_locks TO corporate_app;
GRANT SELECT,INSERT ON public.corporate_controlled_memory TO corporate_app;
GRANT INSERT,SELECT(id) ON public.corporate_security_events TO corporate_app;
GRANT USAGE ON SEQUENCE public.corporate_controlled_memory_id_seq,public.corporate_security_events_id_seq TO corporate_app;
COMMIT;
