# Query Specifications: Foundation Queries (F01-F05)

---

## F01: Multi-Product Test Extraction

**Status:** 🟡 Draft (version 3.0 created 2025-02-04)  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** CRITICAL - Blocking for E06, E08, F04, V17  
**Estimated Effort:** 40 hours (already invested ~6 hours in v3.0)  

### Purpose
General-purpose configurable extraction for any STAR product with flexible filtering by date, geography, grade, test characteristics. Serves as foundation template for most other queries.

### Input Tables
- `MART_STAR.MART__SR_PLAN_INSTANCE` (Star Reading)
- `MART_STAR.MART__SRS_PLAN_INSTANCE` (Star Reading Spanish)
- `MART_STAR.MART__SM_PLAN_INSTANCE` (Star Math)
- `MART_STAR.MART__SMS_PLAN_INSTANCE` (Star Math Spanish)
- `MART_STAR.MART__SEL_PLAN_INSTANCE` (Star Early Literacy)

### Output Schema
```sql
CREATE TEMP TABLE {product}_{filters}_testTable (
  activityId STRING,
  AssigneeId STRING,
  completedDateUTC TIMESTAMP,
  launchdateutc TIMESTAMP,
  grade_level INTEGER,  -- Computed: context_gradeid - 1014
  
  -- Status scores
  gradingresult_nativescore NUMBER(10,6),
  gradingresult_normalizedscore NUMBER(10,6),
  gradingresult_numcorrect INTEGER,
  gradingresult_numitems INTEGER,
  
  -- Growth scores
  UnadjustedRasch NUMBER(10,6),
  UnadjustedRaschSEM NUMBER(10,6),
  TotalFit NUMBER(10,6),
  TotalElapsedTime INTEGER,
  
  -- Context
  context_state STRING,
  context_district STRING,
  context_schoolguid STRING,
  context_culture STRING,
  context_testtype STRING,
  context_testStatus STRING,
  
  -- Identifiers
  rpclientid STRING,
  schoolyearid STRING,
  
  -- [60+ additional fields from JSON extraction]
)
```

### Key Features (Already Implemented in v3.0)
✅ Configuration section with 20+ parameters  
✅ Product selection (SR/SRS/SM/SMS/SEL)  
✅ Date range filtering  
✅ Geography filters (state, district, school, multi-school)  
✅ Grade filters (band: elementary/middle/high OR single grade)  
✅ Test characteristic filters (testType, testStatus, culture, exact/min items)  
✅ Sample mode (1% for testing, full for production)  
✅ Configuration validation preflights (product/table alignment, grade_band validation, case sensitivity)  
✅ Preflight checks (table exists, date range viable, JSON parses)  
✅ Tier structure (base filtering, JSON extraction, QA validation, final typed output)  
✅ Quality validation (null rates, anomaly detection)  
✅ Checkpoint metrics at each tier  
✅ Self-documenting run banner  

### Remaining Work
- [ ] **Test on real data** - Sample mode with known filters (e.g., WI grade 6)
- [ ] **Validate all edge cases:**
  - [ ] Empty result handling (0 rows after filtering)
  - [ ] Invalid GRADE_BAND triggers rejection
  - [ ] Lowercase state code triggers warning
  - [ ] SCHOOL_LIST with spaces/formatting issues
  - [ ] NULL behavior in optional numeric filters works as documented
- [ ] **Performance profiling:**
  - [ ] Time sample mode (should be <2 min)
  - [ ] Time full mode on 1 million records (should be <15 min)
  - [ ] Memory usage acceptable (<16GB)
- [ ] **Peer code review** (schedule with team member)
- [ ] **Documentation:**
  - [ ] Add inline usage examples (copy/paste ready)
  - [ ] Document common error messages and fixes
  - [ ] Create troubleshooting guide
- [ ] **Git commit** with proper version tag

### Testing Plan
```sql
-- TEST 1: Sample mode, single state, single grade
SET PRODUCT = 'SR';
SET SOURCE_TABLE = 'MART__SR_PLAN_INSTANCE';
SET TARGET_STATE = 'WI';
SET TARGET_GRADE_STR = '6';
SET MODE = 'sample';
-- Expected: ~few hundred to few thousand rows, completes in <2 min

-- TEST 2: Full mode, elementary band, national
SET PRODUCT = 'SR';
SET GRADE_BAND = 'elementary';
SET TARGET_STATE = NULL;
SET MODE = 'full';
-- Expected: Millions of rows, completes in 10-15 min

-- TEST 3: Invalid config rejection
SET GRADE_BAND = 'elementry';  -- Typo
-- Expected: Validation preflight FAILS with clear error message

-- TEST 4: Case sensitivity warning
SET TARGET_STATE = 'wi';  -- Lowercase
-- Expected: Warning message, but query proceeds with case normalization
```

### Success Criteria
- [ ] All 4 tests pass
- [ ] Peer review approved
- [ ] Documented in Git with examples
- [ ] Can be copied/pasted by another analyst and run successfully

### Time Estimate
- Testing: 8 hours
- Fixes from testing: 4 hours
- Documentation: 4 hours
- Peer review: 2 hours
- **Total remaining: ~18 hours**

---

## F02: Student Roster with Demographics

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** HIGH - Needed for S05 (demographic joins)  
**Estimated Effort:** 20 hours  
**Target Date:** 2026-03-31  

### Purpose
Extract current student roster with demographics for a given school year. Used for enrichment joins in downstream analyses.

### Input Tables
- `MART_STAR.STUDENT_DIM` (or equivalent student master)
- `MART_STAR.STUDENT_ROSTER` (time-bounded enrollment)
- `MART_STAR.DISTRICT_DIM`
- `MART_STAR.SCHOOL_DIM`

### Output Schema
```sql
CREATE TEMP TABLE student_roster_YYYY (
  student_id STRING,
  district_id STRING,
  district_name STRING,
  school_id STRING,
  school_name STRING,
  grade_level INTEGER,
  
  -- Demographics
  gender STRING,
  race_ethnicity STRING,
  ell_status STRING,
  sped_status STRING,
  frl_status STRING,  -- Free/reduced lunch
  
  -- Roster dates
  enrollment_start_date DATE,
  enrollment_end_date DATE,
  school_year STRING,
  
  -- Flags
  is_active BOOLEAN,
  roster_source STRING
)
```

### Key Features to Implement
- [ ] School year parameter (e.g., '2024-2025')
- [ ] Point-in-time vs. ever-enrolled option
- [ ] Active-only filter option
- [ ] Handle missing demographics gracefully (NULL vs. 'Unknown')
- [ ] Deduplicate students enrolled in multiple schools
- [ ] Validate against known student counts

### Testing Plan
```sql
-- TEST 1: Single school year, active only
SET SCHOOL_YEAR = '2024-2025';
SET ACTIVE_ONLY = TRUE;
-- Expected: One row per active student as of current date

-- TEST 2: Historical school year, all enrollments
SET SCHOOL_YEAR = '2023-2024';
SET ACTIVE_ONLY = FALSE;
-- Expected: Includes students who left mid-year

-- TEST 3: Known student count validation
-- Compare to external source (e.g., NCES enrollment)
```

### Blockers/Dependencies
- Need to confirm table names (STUDENT_DIM vs. others)
- Need to understand enrollment date logic (effective_start_date, effective_end_date)
- Need demographics source of truth (may be in separate tables)

### Success Criteria
- [ ] Query produces roster for any school year
- [ ] Demographics completeness >85% (null rate <15%)
- [ ] Row counts match expected enrollments within 5%
- [ ] Peer review approved
- [ ] Documented in Git

---

## F03: School-District Hierarchy

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** HIGH - Needed for S05, E11  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-03-31  

### Purpose
Extract organizational hierarchy for districts and schools, including attributes for post-stratification weighting (region, size, SES proxy).

### Input Tables
- `MART_STAR.DISTRICT_DIM`
- `MART_STAR.SCHOOL_DIM`
- NCES reference data (if available)

### Output Schema
```sql
CREATE TEMP TABLE school_district_hierarchy (
  district_id STRING,
  district_name STRING,
  state STRING,
  region STRING,  -- Northeast, Southeast, Midwest, West
  
  school_id STRING,
  school_name STRING,
  school_size STRING,  -- Small, Medium, Large
  frl_pct NUMBER(5,2),  -- Free/reduced lunch percentage
  ses_category STRING,  -- Low, Medium, High (based on FRL)
  
  -- Dates
  effective_start_date DATE,
  effective_end_date DATE,
  is_current BOOLEAN,
  
  -- Additional
  school_type STRING,  -- Elementary, Middle, High, K-12
  urbanicity STRING  -- Urban, Suburban, Rural
)
```

### Key Features to Implement
- [ ] Current hierarchy (is_current = TRUE)
- [ ] Historical point-in-time lookup (as of date parameter)
- [ ] Region assignment logic (state → region mapping)
- [ ] School size buckets (enrollment thresholds: <300, 300-800, >800)
- [ ] SES category from FRL% (Low >60%, Medium 20-60%, High <20%)
- [ ] Handle closed schools (effective_end_date not null)

### Testing Plan
```sql
-- TEST 1: Current hierarchy
SET AS_OF_DATE = CURRENT_DATE;
-- Expected: All currently active schools

-- TEST 2: Historical lookup
SET AS_OF_DATE = '2023-09-01';
-- Expected: Schools active on that date (may differ from current)

-- TEST 3: Verify region assignments
SELECT state, region, COUNT(*) 
FROM school_district_hierarchy 
GROUP BY state, region;
-- Expected: All 50 states assigned to 4 regions, no NULLs
```

### Success Criteria
- [ ] All schools assigned to valid districts
- [ ] Region/size/SES categories complete (null rate <5%)
- [ ] Historical point-in-time logic works correctly
- [ ] Peer review approved
- [ ] Documented in Git

---

## F04: Longitudinal Growth File

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 4 (GAMM Validation)  
**Priority:** CRITICAL - Needed for V17 (GAMM dataset)  
**Estimated Effort:** 25 hours  
**Target Date:** 2026-03-31  

### Purpose
Extract longitudinal test records for students with 2+ valid tests, sorted by student and date. Primary dataset for growth modeling (GAMM, SGP concordance).

### Input Tables
- Output from F01 (multi-product test extraction)
- Or direct extraction from MART__*_PLAN_INSTANCE

### Output Schema
```sql
CREATE TEMP TABLE longitudinal_growth_file (
  student_id STRING,
  school_id STRING,
  
  -- Test sequence
  test_number INTEGER,  -- 1, 2, 3, ... within student
  test_date TIMESTAMP,
  days_since_first_test INTEGER,
  days_since_prior_test INTEGER,
  
  -- Test event
  activity_id STRING,
  grade_level INTEGER,
  month_index INTEGER,  -- 0-9 within school year
  
  -- Scores
  unified_scale_score NUMBER(10,6),
  rasch_score NUMBER(10,6),
  percentile_rank INTEGER,
  
  -- Growth pair flags
  is_baseline BOOLEAN,
  is_followup BOOLEAN,
  baseline_test_id STRING,  -- Link to prior test
  
  -- Context
  test_type STRING,
  school_year STRING
)
```

### Key Features to Implement
- [ ] Build from F01 output (reuse filtering logic)
- [ ] Filter to students with ≥2 tests (configurable MIN_TESTS parameter)
- [ ] Sort by student_id, test_date
- [ ] Compute test_number (ROW_NUMBER within student)
- [ ] Compute days_since_first_test and days_since_prior_test (LAG window function)
- [ ] Flag baseline/followup pairs (e.g., fall = baseline, spring = followup)
- [ ] Link followup to baseline_test_id for paired analysis
- [ ] QA checks:
  - [ ] No student has same-day duplicates
  - [ ] test_number sequence is contiguous (1, 2, 3, ...)
  - [ ] days_since_prior_test always positive

### Testing Plan
```sql
-- TEST 1: Students with 2+ tests only
SET MIN_TESTS_PER_STUDENT = 2;
-- Expected: All students in output have ≥2 tests

-- TEST 2: Test sequence integrity
SELECT student_id, test_number, test_date
FROM longitudinal_growth_file
WHERE student_id = 'TEST_STUDENT_123'
ORDER BY test_number;
-- Expected: Contiguous sequence (1, 2, 3, ...), dates in ascending order

-- TEST 3: Days calculation accuracy
SELECT 
  student_id,
  test_number,
  test_date,
  days_since_prior_test,
  test_date - LAG(test_date) OVER (PARTITION BY student_id ORDER BY test_date) AS check
FROM longitudinal_growth_file
WHERE student_id = 'TEST_STUDENT_123';
-- Expected: days_since_prior_test matches manual calculation

-- TEST 4: Baseline/followup pairing
SELECT COUNT(*) AS baseline_count,
       COUNT(DISTINCT baseline_test_id) AS followup_count
FROM longitudinal_growth_file;
-- Expected: Roughly equal counts (most students have pairs)
```

### Success Criteria
- [ ] All students have ≥MIN_TESTS tests
- [ ] Test sequences are contiguous and date-ordered
- [ ] Days calculations are accurate
- [ ] Baseline/followup pairs correctly linked
- [ ] Peer review approved
- [ ] Documented in Git

---

## F05: Data Quality Dashboard

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 2 (Operational Excellence)  
**Priority:** HIGH - Foundation for QA components Q01-Q06  
**Estimated Effort:** 30 hours  
**Target Date:** 2026-03-31  

### Purpose
Comprehensive QA query that surfaces data quality issues: null rates, anomalies, completeness, freshness. Used for monthly reporting QA and as basis for reusable QA components.

### Input Tables
- Output from F01 (or any test extraction)
- STUDENT_DIM
- SCHOOL_DIM

### Output Schema
Multiple result sets:

**1. Completeness Summary**
```sql
-- Null rates for critical fields
field_name | total_rows | null_count | null_pct | status
-----------|------------|------------|----------|--------
gradingresult_nativescore | 1000000 | 0 | 0.0% | ✓ OK
UnadjustedRasch | 1000000 | 50000 | 5.0% | ⚠ REVIEW
context_state | 1000000 | 1000 | 0.1% | ✓ OK
```

**2. Anomaly Detection**
```sql
-- Impossible or suspicious values
anomaly_type | count | example_ids | severity
-------------|-------|-------------|----------
numcorrect > numitems | 5 | [id1, id2, ...] | 🔴 CRITICAL
negative_time | 12 | [id3, id4, ...] | 🔴 CRITICAL
rasch_out_of_range | 234 | [id5, id6, ...] | ⚠ WARNING
```

**3. Freshness Check**
```sql
-- Data upload recency
date_window | test_count | upload_date | days_old | status
------------|------------|-------------|----------|--------
2026-02-01 to 2026-02-07 | 125000 | 2026-02-03 | 1 | ✓ FRESH
2026-01-25 to 2026-01-31 | 118000 | 2026-02-01 | 3 | ✓ OK
```

**4. Volume Checks**
```sql
-- Expected vs actual counts
metric | expected | actual | pct_diff | status
-------|----------|--------|----------|--------
Total tests | 1000000 | 985000 | -1.5% | ✓ OK
Tests per student (avg) | 3.5 | 3.2 | -8.6% | ⚠ REVIEW
```

### Key Features to Implement
- [ ] Parameterized field list for null rate checks
- [ ] Configurable anomaly rules (e.g., numcorrect > numitems)
- [ ] Freshness based on upload timestamp or launchdateutc
- [ ] Volume baselines (manual or from prior period)
- [ ] Status indicators (✓ OK, ⚠ WARNING, 🔴 CRITICAL)
- [ ] Executive summary (one row: pass/fail overall)
- [ ] Export to CSV or table for tracking over time

### Testing Plan
```sql
-- TEST 1: Known good dataset
-- Run on clean historical data
-- Expected: All checks pass

-- TEST 2: Injected anomalies
-- Create test dataset with known issues
-- Expected: Dashboard surfaces all injected issues

-- TEST 3: Longitudinal tracking
-- Run monthly, compare to prior month
-- Expected: Trends visible over time
```

### Success Criteria
- [ ] All 4 result sets produced
- [ ] Clear pass/fail indicators
- [ ] Actionable output (includes example IDs for investigation)
- [ ] Can be run monthly with minimal changes
- [ ] Peer review approved
- [ ] Documented in Git

---

## Summary: Foundation Queries

| Query | Hours Invested | Hours Remaining | Total Effort | Target Date |
|-------|---------------|-----------------|--------------|-------------|
| F01 | 6 | 18 | 24 | 2026-03-15 |
| F02 | 0 | 20 | 20 | 2026-03-31 |
| F03 | 0 | 15 | 15 | 2026-03-31 |
| F04 | 0 | 25 | 25 | 2026-03-31 |
| F05 | 0 | 30 | 30 | 2026-03-31 |
| **TOTAL** | **6** | **108** | **114** | **Q1 2026** |

**Q1 Plan:** Finish F01 in week 1, then parallel development of F02-F05 over 10 weeks (≈11 hours/week).

**Critical Path:** F01 must finish first; F04 depends on F01; F02/F03 can proceed in parallel.
