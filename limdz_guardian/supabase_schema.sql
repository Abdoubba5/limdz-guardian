-- ═══════════════════════════════════════════════════════════════════════════
-- LIM DZ Guardian — Supabase PostgreSQL Schema
-- Developed by: Abdelilah Sidiali & Selmi Mohamed Ali
-- ═══════════════════════════════════════════════════════════════════════════

-- ─── Extensions ──────────────────────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";         -- for geography columns
CREATE EXTENSION IF NOT EXISTS "pg_cron";         -- for scheduled cleanup

-- ─── ENUM TYPES ──────────────────────────────────────────────────────────────
CREATE TYPE sos_level       AS ENUM ('low', 'medium', 'high', 'critical');
CREATE TYPE sos_status      AS ENUM ('active', 'acknowledged', 'resolved', 'cancelled');
CREATE TYPE sos_trigger     AS ENUM ('button', 'silent', 'voice', 'auto_detected', 'timer');
CREATE TYPE blood_type      AS ENUM ('A+','A-','B+','B-','AB+','AB-','O+','O-','unknown');
CREATE TYPE relationship    AS ENUM ('father','mother','brother','sister','husband','wife','son','daughter','friend','colleague','doctor','other');
CREATE TYPE safety_mode     AS ENUM ('default','women','children','elderly','traveler','student');
CREATE TYPE incident_type   AS ENUM ('fire','accident','theft','violence','harassment','natural_disaster','other');
CREATE TYPE incident_status AS ENUM ('pending','verified','resolved','rejected');
CREATE TYPE zone_type       AS ENUM ('safe','danger');
CREATE TYPE app_lang        AS ENUM ('ar','fr','en');
CREATE TYPE notif_type      AS ENUM ('sos','location','incident','family','system','broadcast');
CREATE TYPE media_type      AS ENUM ('image','audio','video','document');
CREATE TYPE user_role       AS ENUM ('user','operator','admin','super_admin');

-- ═══════════════════════════════════════════════════════════════════════════
-- USERS & PROFILES
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.profiles (
  id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name       TEXT NOT NULL,
  full_name_ar    TEXT,
  phone           TEXT UNIQUE NOT NULL,
  avatar_url      TEXT,
  safety_mode     safety_mode DEFAULT 'default',
  role            user_role DEFAULT 'user',
  is_verified     BOOLEAN DEFAULT FALSE,
  is_active       BOOLEAN DEFAULT TRUE,
  safety_score    SMALLINT DEFAULT 100 CHECK (safety_score BETWEEN 0 AND 100),
  last_seen_at    TIMESTAMPTZ,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ─── Medical Cards ────────────────────────────────────────────────────────────
CREATE TABLE public.medical_cards (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id             UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  blood_type          blood_type DEFAULT 'unknown',
  allergies           TEXT[] DEFAULT '{}',
  chronic_diseases    TEXT[] DEFAULT '{}',
  medications         TEXT[] DEFAULT '{}',
  doctor_name         TEXT,
  doctor_phone        TEXT,
  insurance_provider  TEXT,
  insurance_number    TEXT,
  emergency_notes     TEXT,
  qr_code_data        TEXT UNIQUE,
  is_public           BOOLEAN DEFAULT TRUE,
  updated_at          TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)
);

-- ─── Emergency Contacts ───────────────────────────────────────────────────────
CREATE TABLE public.emergency_contacts (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id             UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name                TEXT NOT NULL,
  phone               TEXT NOT NULL,
  relationship        relationship NOT NULL,
  priority            SMALLINT DEFAULT 1 CHECK (priority BETWEEN 1 AND 10),
  is_active           BOOLEAN DEFAULT TRUE,
  notify_on_sos       BOOLEAN DEFAULT TRUE,
  notify_on_location  BOOLEAN DEFAULT FALSE,
  avatar_url          TEXT,
  notes               TEXT,
  created_at          TIMESTAMPTZ DEFAULT NOW(),
  updated_at          TIMESTAMPTZ DEFAULT NOW()
);

-- ─── Device Tokens ────────────────────────────────────────────────────────────
CREATE TABLE public.device_tokens (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  fcm_token   TEXT NOT NULL,
  platform    TEXT NOT NULL CHECK (platform IN ('android','ios')),
  device_id   TEXT,
  app_version TEXT,
  is_active   BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, device_id)
);

-- ═══════════════════════════════════════════════════════════════════════════
-- SOS EVENTS
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.sos_events (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id             UUID NOT NULL REFERENCES public.profiles(id),
  level               sos_level DEFAULT 'high',
  status              sos_status DEFAULT 'active',
  trigger_type        sos_trigger DEFAULT 'button',
  location            GEOGRAPHY(Point, 4326),
  latitude            DOUBLE PRECISION,
  longitude           DOUBLE PRECISION,
  accuracy            DOUBLE PRECISION,
  address             TEXT,
  photo_url           TEXT,
  audio_url           TEXT,
  device_info         JSONB DEFAULT '{}',
  notified_contacts   UUID[] DEFAULT '{}',
  sms_sent            BOOLEAN DEFAULT FALSE,
  is_offline          BOOLEAN DEFAULT FALSE,
  notes               TEXT,
  triggered_at        TIMESTAMPTZ DEFAULT NOW(),
  acknowledged_at     TIMESTAMPTZ,
  resolved_at         TIMESTAMPTZ,
  created_at          TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sos_events_user     ON public.sos_events(user_id);
CREATE INDEX idx_sos_events_status   ON public.sos_events(status);
CREATE INDEX idx_sos_events_location ON public.sos_events USING GIST(location);
CREATE INDEX idx_sos_events_time     ON public.sos_events(triggered_at DESC);

-- ═══════════════════════════════════════════════════════════════════════════
-- FAMILY TRACKING
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.family_groups (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_id    UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name        TEXT NOT NULL,
  name_ar     TEXT,
  color       TEXT DEFAULT '#00C16A',
  is_active   BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE public.family_members (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  group_id    UUID NOT NULL REFERENCES public.family_groups(id) ON DELETE CASCADE,
  user_id     UUID NOT NULL REFERENCES public.profiles(id),
  role        TEXT DEFAULT 'member',
  is_active   BOOLEAN DEFAULT TRUE,
  joined_at   TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(group_id, user_id)
);

CREATE TABLE public.live_locations (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  location        GEOGRAPHY(Point, 4326) NOT NULL,
  latitude        DOUBLE PRECISION NOT NULL,
  longitude       DOUBLE PRECISION NOT NULL,
  accuracy        DOUBLE PRECISION,
  speed           DOUBLE PRECISION,
  heading         DOUBLE PRECISION,
  battery_level   SMALLINT,
  is_sharing      BOOLEAN DEFAULT TRUE,
  recorded_at     TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)  -- one live record per user, upserted
);

CREATE INDEX idx_live_locations_user     ON public.live_locations(user_id);
CREATE INDEX idx_live_locations_location ON public.live_locations USING GIST(location);

-- ─── Safe / Danger Zones ─────────────────────────────────────────────────────
CREATE TABLE public.zones (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  group_id    UUID REFERENCES public.family_groups(id),
  name        TEXT NOT NULL,
  zone_type   zone_type NOT NULL,
  center      GEOGRAPHY(Point, 4326) NOT NULL,
  radius_m    DOUBLE PRECISION DEFAULT 200,
  color       TEXT,
  is_active   BOOLEAN DEFAULT TRUE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_zones_user   ON public.zones(user_id);
CREATE INDEX idx_zones_center ON public.zones USING GIST(center);

-- ═══════════════════════════════════════════════════════════════════════════
-- INCIDENT REPORTS
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.incident_reports (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reporter_id     UUID NOT NULL REFERENCES public.profiles(id),
  incident_type   incident_type NOT NULL,
  status          incident_status DEFAULT 'pending',
  title           TEXT NOT NULL,
  description     TEXT,
  location        GEOGRAPHY(Point, 4326),
  latitude        DOUBLE PRECISION,
  longitude       DOUBLE PRECISION,
  address         TEXT,
  verified_count  INTEGER DEFAULT 0,
  rejected_count  INTEGER DEFAULT 0,
  reported_at     TIMESTAMPTZ DEFAULT NOW(),
  resolved_at     TIMESTAMPTZ,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_incidents_type     ON public.incident_reports(incident_type);
CREATE INDEX idx_incidents_status   ON public.incident_reports(status);
CREATE INDEX idx_incidents_location ON public.incident_reports USING GIST(location);
CREATE INDEX idx_incidents_time     ON public.incident_reports(reported_at DESC);

CREATE TABLE public.report_media (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  report_id   UUID NOT NULL REFERENCES public.incident_reports(id) ON DELETE CASCADE,
  uploader_id UUID NOT NULL REFERENCES public.profiles(id),
  media_type  media_type NOT NULL,
  url         TEXT NOT NULL,
  size_bytes  BIGINT,
  duration_s  DOUBLE PRECISION,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════════════════════════════════
-- NOTIFICATIONS
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.notifications (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  type        notif_type NOT NULL,
  title       TEXT NOT NULL,
  title_ar    TEXT,
  body        TEXT,
  body_ar     TEXT,
  data        JSONB DEFAULT '{}',
  is_read     BOOLEAN DEFAULT FALSE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user   ON public.notifications(user_id);
CREATE INDEX idx_notifications_unread ON public.notifications(user_id) WHERE NOT is_read;

-- ═══════════════════════════════════════════════════════════════════════════
-- AUDIT & ACTIVITY LOGS
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.activity_logs (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES public.profiles(id),
  action      TEXT NOT NULL,
  entity_type TEXT,
  entity_id   UUID,
  metadata    JSONB DEFAULT '{}',
  ip_address  INET,
  user_agent  TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_activity_user ON public.activity_logs(user_id);
CREATE INDEX idx_activity_time ON public.activity_logs(created_at DESC);

CREATE TABLE public.audit_logs (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  admin_id    UUID REFERENCES public.profiles(id),
  action      TEXT NOT NULL,
  target_id   UUID,
  old_data    JSONB,
  new_data    JSONB,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════════════════════════════════
-- USER SETTINGS
-- ═══════════════════════════════════════════════════════════════════════════

CREATE TABLE public.settings (
  user_id               UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  language              app_lang DEFAULT 'ar',
  theme                 TEXT DEFAULT 'dark' CHECK (theme IN ('dark','light','system')),
  biometric_enabled     BOOLEAN DEFAULT FALSE,
  pin_enabled           BOOLEAN DEFAULT FALSE,
  pin_hash              TEXT,
  notifications_sos     BOOLEAN DEFAULT TRUE,
  notifications_family  BOOLEAN DEFAULT TRUE,
  notifications_alerts  BOOLEAN DEFAULT TRUE,
  data_encryption       BOOLEAN DEFAULT TRUE,
  cloud_backup          BOOLEAN DEFAULT TRUE,
  location_sharing      BOOLEAN DEFAULT FALSE,
  auto_sos_timer_min    SMALLINT DEFAULT 30,
  updated_at            TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════════════════════════════════
-- ROW LEVEL SECURITY
-- ═══════════════════════════════════════════════════════════════════════════

ALTER TABLE public.profiles          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medical_cards     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.emergency_contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sos_events        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.family_groups     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.family_members    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_locations    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.zones             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.incident_reports  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.report_media      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings          ENABLE ROW LEVEL SECURITY;

-- ─── Profiles RLS ─────────────────────────────────────────────────────────────
CREATE POLICY "Users can view own profile"
  ON public.profiles FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Admins can view all profiles"
  ON public.profiles FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = auth.uid() AND p.role IN ('admin','super_admin')));

-- ─── Medical Cards RLS ────────────────────────────────────────────────────────
CREATE POLICY "Users manage own medical card"
  ON public.medical_cards FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Public QR access to medical card"
  ON public.medical_cards FOR SELECT USING (is_public = TRUE);

-- ─── Emergency Contacts RLS ───────────────────────────────────────────────────
CREATE POLICY "Users manage own contacts"
  ON public.emergency_contacts FOR ALL USING (auth.uid() = user_id);

-- ─── SOS Events RLS ──────────────────────────────────────────────────────────
CREATE POLICY "Users view own SOS events"
  ON public.sos_events FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users create SOS events"
  ON public.sos_events FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Admins view all SOS events"
  ON public.sos_events FOR SELECT
  USING (EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = auth.uid() AND p.role IN ('admin','super_admin','operator')));

-- ─── Live Locations RLS ───────────────────────────────────────────────────────
CREATE POLICY "Users manage own location"
  ON public.live_locations FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Family members can view shared locations"
  ON public.live_locations FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.family_members fm
      JOIN public.family_members fm2 ON fm.group_id = fm2.group_id
      WHERE fm.user_id = auth.uid() AND fm2.user_id = live_locations.user_id AND fm2.is_active
    )
  );

-- ─── Notifications RLS ────────────────────────────────────────────────────────
CREATE POLICY "Users view own notifications"
  ON public.notifications FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users update own notifications"
  ON public.notifications FOR UPDATE USING (auth.uid() = user_id);

-- ─── Settings RLS ─────────────────────────────────────────────────────────────
CREATE POLICY "Users manage own settings"
  ON public.settings FOR ALL USING (auth.uid() = user_id);

-- ─── Incident Reports RLS ─────────────────────────────────────────────────────
CREATE POLICY "Anyone can read verified incidents"
  ON public.incident_reports FOR SELECT USING (status = 'verified');

CREATE POLICY "Authenticated users create incidents"
  ON public.incident_reports FOR INSERT WITH CHECK (auth.uid() = reporter_id);

CREATE POLICY "Users update own incidents"
  ON public.incident_reports FOR UPDATE USING (auth.uid() = reporter_id);

-- ═══════════════════════════════════════════════════════════════════════════
-- TRIGGERS & FUNCTIONS
-- ═══════════════════════════════════════════════════════════════════════════

-- Auto-update updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_settings_updated_at
  BEFORE UPDATE ON public.settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Auto-create profile settings on new user
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  INSERT INTO public.settings (user_id) VALUES (NEW.id);
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_new_user_settings
  AFTER INSERT ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Update medical card QR data
CREATE OR REPLACE FUNCTION generate_qr_data()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  NEW.qr_code_data = 'limdz://medical/' || NEW.id::TEXT;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_medical_qr
  BEFORE INSERT ON public.medical_cards
  FOR EACH ROW EXECUTE FUNCTION generate_qr_data();

-- ═══════════════════════════════════════════════════════════════════════════
-- REALTIME SUBSCRIPTIONS
-- ═══════════════════════════════════════════════════════════════════════════

ALTER PUBLICATION supabase_realtime ADD TABLE public.sos_events;
ALTER PUBLICATION supabase_realtime ADD TABLE public.live_locations;
ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE public.incident_reports;

-- ═══════════════════════════════════════════════════════════════════════════
-- STORAGE BUCKETS
-- ═══════════════════════════════════════════════════════════════════════════

-- Run in Supabase Dashboard > Storage > New Bucket:
-- INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
-- VALUES
--   ('sos-media',      'sos-media',      FALSE, 104857600, ARRAY['image/jpeg','image/png','audio/mpeg','audio/wav','video/mp4']),
--   ('incident-media', 'incident-media', FALSE, 104857600, ARRAY['image/jpeg','image/png','audio/mpeg','video/mp4']),
--   ('avatars',        'avatars',        TRUE,  10485760,  ARRAY['image/jpeg','image/png','image/webp']);
