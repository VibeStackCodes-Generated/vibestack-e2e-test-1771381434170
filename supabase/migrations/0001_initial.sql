CREATE TYPE case_material AS ENUM ('steel', 'gold', 'platinum', 'titanium');

CREATE TYPE movement_type AS ENUM ('automatic', 'manual', 'quartz');

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS watch (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  name TEXT NOT NULL DEFAULT '',
  brand TEXT NOT NULL DEFAULT '',
  reference_number TEXT NOT NULL DEFAULT '' UNIQUE,
  case_material TEXT NOT NULL DEFAULT 'steel',
  movement_type TEXT NOT NULL DEFAULT 'automatic',
  water_resistance_m INTEGER DEFAULT null,
  price NUMERIC NOT NULL DEFAULT 0,
  description TEXT DEFAULT null,
  is_active BOOLEAN NOT NULL DEFAULT true
);

CREATE TRIGGER trg_watch_updated_at BEFORE UPDATE ON watch FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS collection (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  name TEXT NOT NULL DEFAULT '' UNIQUE,
  description TEXT DEFAULT null,
  slug TEXT NOT NULL DEFAULT '' UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT true
);

CREATE TRIGGER trg_collection_updated_at BEFORE UPDATE ON collection FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS collection_watch (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  collection_id UUID NOT NULL REFERENCES collection(id) ON DELETE CASCADE,
  watch_id UUID NOT NULL REFERENCES watch(id) ON DELETE CASCADE,
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX idx_collection_watch_collection_id ON collection_watch (collection_id);

CREATE INDEX idx_collection_watch_watch_id ON collection_watch (watch_id);

CREATE TRIGGER trg_collection_watch_updated_at BEFORE UPDATE ON collection_watch FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for watch

CREATE OR REPLACE FUNCTION get_watch_stats()
RETURNS TABLE(total_count bigint, avg_price numeric, sum_price numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(price)::numeric,
    sum(price)::numeric
  FROM public.watch;
$$;