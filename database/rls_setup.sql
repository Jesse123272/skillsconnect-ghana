-- ─────────────────────────────────────────────────────────────────────────────
-- SkillsConnect Ghana — Row Level Security (RLS) Setup
-- Run this in your Supabase SQL Editor (supabase.com → SQL Editor)
--
-- Strategy:
--   • Enable RLS on every public table (removes the CRITICAL warning)
--   • Grant the postgres / service-role user a bypass policy so all existing
--     API routes (which connect as postgres) continue to work unchanged
--   • Add public read policies for tables that guests should be able to query
--     (categories, approved artisan profiles, approved reviews, testimonials)
--   • All writes still go through API routes with their own auth checks
-- ─────────────────────────────────────────────────────────────────────────────

-- ── 1. Enable RLS on all application tables ──────────────────────────────────

ALTER TABLE public.users                   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.artisan_profiles        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.guarantors              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiries               ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiry_messages        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_artisans          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.gallery                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_items         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.testimonials            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profile_view_logs       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_milestones          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_settings         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.platform_metrics        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contact_messages        ENABLE ROW LEVEL SECURITY;


-- ── 2. Service-role bypass ────────────────────────────────────────────────────
-- The Next.js API routes connect as the 'postgres' user (service role).
-- This policy allows that role to bypass RLS entirely, so no API route changes
-- are needed. Direct browser connections or anon keys are still restricted.

DO $$
DECLARE
  tbl TEXT;
  tbls TEXT[] := ARRAY[
    'users','categories','artisan_profiles','guarantors',
    'enquiries','enquiry_messages','reviews','saved_artisans',
    'gallery','transactions','activity_logs','notifications',
    'portfolio_items','testimonials','profile_view_logs',
    'job_milestones','system_settings','platform_metrics','contact_messages'
  ];
BEGIN
  FOREACH tbl IN ARRAY tbls LOOP
    EXECUTE format(
      'CREATE POLICY "service_role_bypass" ON public.%I
       FOR ALL
       TO postgres
       USING (true)
       WITH CHECK (true);',
      tbl
    );
  END LOOP;
END $$;


-- ── 3. Public read policies (anon / authenticated) ───────────────────────────
-- These allow the Supabase dashboard and any future client-side queries
-- to safely read public data without exposing private rows.

-- Anyone can browse active trade categories
CREATE POLICY "public_read_active_categories"
  ON public.categories FOR SELECT
  USING (is_active = 1);

-- Anyone can view approved artisan profiles
CREATE POLICY "public_read_approved_artisans"
  ON public.artisan_profiles FOR SELECT
  USING (is_approved = 1);

-- Anyone can read approved reviews
CREATE POLICY "public_read_approved_reviews"
  ON public.reviews FOR SELECT
  USING (is_approved = 1);

-- Anyone can read approved testimonials
CREATE POLICY "public_read_approved_testimonials"
  ON public.testimonials FOR SELECT
  USING (status = 'approved');

-- Public portfolio items (artisan work photos)
CREATE POLICY "public_read_portfolio"
  ON public.portfolio_items FOR SELECT
  USING (true);


-- ── 4. Verify ─────────────────────────────────────────────────────────────────
-- After running, check the results here. All tables should show rls_enabled = true.

SELECT
  schemaname,
  tablename,
  rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;
