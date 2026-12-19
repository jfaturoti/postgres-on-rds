-- Checks on the sample schema. Each query shows what a containment or lookup uses.

-- 1. Containment query: should use the GIN index on details (may use a seq scan on tiny tables)
EXPLAIN SELECT count(*) FROM lab.visits WHERE details @> '{"reason": "follow-up"}';

-- 2. Foreign key lookup: should use visits_patient_idx
EXPLAIN SELECT * FROM lab.visits WHERE patient_id = 42;

-- 3. Row counts
SELECT 'patients' AS table_name, count(*) FROM lab.patients
UNION ALL
SELECT 'visits', count(*) FROM lab.visits;

-- 4. Index sizes
SELECT indexrelname, pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE schemaname = 'lab'
ORDER BY indexrelname;

-- 5. BRIN correlation: close to 1 or -1 means the physical order matches visit_at
SELECT attname, correlation
FROM pg_stats
WHERE schemaname = 'lab' AND tablename = 'visits' AND attname = 'visit_at';
