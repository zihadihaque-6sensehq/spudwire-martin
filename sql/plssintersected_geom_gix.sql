-- Run once on QGIS_DB for Martin viewport queries (spatial filter per tile).
CREATE INDEX IF NOT EXISTS plssintersected_geom_gix
  ON public.plssintersected USING GIST (geom);
