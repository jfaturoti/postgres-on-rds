-- Sample schema for the lab. Safe to re-run: drops and recreates the lab schema only.
DROP SCHEMA IF EXISTS lab CASCADE;
CREATE SCHEMA lab;

CREATE TABLE lab.patients (
  id         bigserial PRIMARY KEY,
  full_name  text NOT NULL,
  intake     jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE lab.visits (
  id          bigserial PRIMARY KEY,
  patient_id  bigint NOT NULL REFERENCES lab.patients(id),
  visit_at    timestamptz NOT NULL DEFAULT now(),
  details     jsonb NOT NULL DEFAULT '{}'::jsonb,
  amount      numeric(10,2) NOT NULL DEFAULT 0
);

-- GIN index for jsonb containment queries (@>)
CREATE INDEX visits_details_gin ON lab.visits USING gin (details jsonb_path_ops);

-- Index that supports the foreign key (deletes and joins on patients use it)
CREATE INDEX visits_patient_idx ON lab.visits (patient_id);

-- BRIN index for a large, append-only, time-ordered table
CREATE INDEX visits_visit_at_brin ON lab.visits USING brin (visit_at);

INSERT INTO lab.patients (full_name, intake)
SELECT 'Patient ' || g, jsonb_build_object('smoker', g % 2 = 0, 'region', 'north')
FROM generate_series(1, 100) AS g;

INSERT INTO lab.visits (patient_id, details, amount)
SELECT (g % 100) + 1,
       jsonb_build_object('reason', CASE WHEN g % 3 = 0 THEN 'follow-up' ELSE 'checkup' END,
                          'vitals', jsonb_build_object('bp', 120 + g % 20)),
       (g % 500) / 10.0
FROM generate_series(1, 5000) AS g;

ANALYZE lab.patients;
ANALYZE lab.visits;
