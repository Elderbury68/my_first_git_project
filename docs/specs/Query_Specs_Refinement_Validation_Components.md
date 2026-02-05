# Query Specifications: Refinement & Validation Queries + Components

---

## R12: Multi-Year Longitudinal

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** MEDIUM  
**Estimated Effort:** 20 hours  
**Target Date:** 2026-09-15  

### Purpose
Extract longitudinal records spanning 3+ school years for value-added modeling and cumulative growth analysis.

### Input Tables
- F04 (Longitudinal Growth File) extended to multiple years

### Output Schema
```sql
CREATE TEMP TABLE multi_year_longitudinal (
  student_id STRING,
  school_id_year1 STRING,
  school_id_year2 STRING,
  school_id_year3 STRING,  -- Track school mobility
  
  -- Year 1 baseline
  year1_grade INTEGER,
  year1_score NUMBER(10,6),
  year1_date DATE,
  
  -- Year 2
  year2_grade INTEGER,
  year2_score NUMBER(10,6),
  year2_date DATE,
  year2_growth NUMBER(10,6),
  
  -- Year 3
  year3_grade INTEGER,
  year3_score NUMBER(10,6),
  year3_date DATE,
  year3_growth NUMBER(10,6),
  
  -- Cumulative
  total_growth NUMBER(10,6),  -- year3_score - year1_score
  years_elapsed NUMBER(5,2),
  avg_annual_growth NUMBER(10,6),
  
  -- Context
  school_mobility_flag BOOLEAN,  -- Changed schools during period
  grade_retention_flag BOOLEAN  -- Repeated a grade
)
```

### Key Features
- [ ] Extend F04 logic to 3+ years (2022-23, 2023-24, 2024-25)
- [ ] Pivot to wide format (one row per student)
- [ ] Track school changes (mobility)
- [ ] Track grade retention (grade level not advancing as expected)
- [ ] Compute cumulative and average growth

### Success Criteria
- [ ] Students with 3+ years of data identified
- [ ] Growth calculations accurate across years
- [ ] School mobility correctly flagged
- [ ] Peer review approved

---

## R13: Screening vs Progress Monitoring Comparison

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** MEDIUM  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-09-15  

### Purpose
Compare test characteristics and outcomes for Screening (testType=0) vs Progress Monitoring (testType=1) tests.

### Output Schema
```sql
CREATE TEMP TABLE screening_vs_pm_comparison (
  test_type STRING,  -- 'Screening' or 'Progress Monitoring'
  
  -- Volume
  n_tests INTEGER,
  n_students INTEGER,
  n_schools INTEGER,
  
  -- Test characteristics
  avg_num_items NUMBER(5,1),
  avg_duration_minutes NUMBER(5,1),
  
  -- Score distributions
  avg_score NUMBER(10,6),
  median_score NUMBER(10,6),
  sd_score NUMBER(10,6),
  pct_floor NUMBER(5,2),  -- % at scale floor
  pct_ceiling NUMBER(5,2),  -- % at scale ceiling
  
  -- Growth (if applicable)
  avg_growth_points NUMBER(10,6),
  median_growth_points NUMBER(10,6)
)
```

### Key Features
- [ ] Filter F01 output by context_testtype (0 vs 1)
- [ ] Compute summary statistics for each group
- [ ] Statistical test for differences (t-test, chi-square)
- [ ] Visualizations (side-by-side distributions)

### Success Criteria
- [ ] Clear differences documented between test types
- [ ] Statistical significance reported
- [ ] Peer review approved

---

## R14: Floor/Ceiling Analysis Dataset

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** MEDIUM  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-09-15  

### Purpose
Identify students scoring at scale floor or ceiling for measurement precision analysis.

### Output Schema
```sql
CREATE TEMP TABLE floor_ceiling_analysis (
  student_id STRING,
  activity_id STRING,
  test_date DATE,
  grade_level INTEGER,
  
  -- Scores
  unified_scale_score NUMBER(10,6),
  rasch_score NUMBER(10,6),
  numcorrect INTEGER,
  numitems INTEGER,
  
  -- Floor/Ceiling flags
  at_floor BOOLEAN,  -- Score ≤ 10th percentile of scale range
  at_ceiling BOOLEAN,  -- Score ≥ 90th percentile of scale range
  perfect_score BOOLEAN,  -- numcorrect = numitems
  
  -- Measurement precision
  rasch_sem NUMBER(10,6),
  confidence_interval_width NUMBER(10,6),  -- 2 * SEM
  
  -- Context
  test_type STRING,
  product STRING
)
```

### Key Features
- [ ] Define floor/ceiling thresholds per grade
- [ ] Flag students at boundaries
- [ ] Analyze measurement precision (SEM) at boundaries
- [ ] Recommendations for scale extension (if needed)

### Success Criteria
- [ ] Floor/ceiling rates by grade documented
- [ ] SEM analysis complete
- [ ] Recommendations provided to psychometric team
- [ ] Peer review approved

---

## R15: Monthly Freshness Monitor

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 2 (QA)  
**Priority:** HIGH (operational QA)  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-09-30  

### Purpose
Monitor data freshness and upload completeness for monthly STAR reporting. Automated query for QA checklist (Goal 2).

### Output Schema
```sql
CREATE TABLE monthly_freshness_monitor (
  check_date DATE,
  data_window_start DATE,
  data_window_end DATE,
  
  -- Volume
  tests_expected INTEGER,  -- Based on prior year or projection
  tests_received INTEGER,
  pct_complete NUMBER(5,2),
  
  -- Freshness
  max_upload_date TIMESTAMP,
  days_since_last_upload INTEGER,
  
  -- Issues
  missing_districts INTEGER,  -- Expected districts with 0 tests
  late_districts INTEGER,  -- Districts with >7 day upload delay
  
  -- Status
  overall_status STRING  -- 'GREEN', 'YELLOW', 'RED'
)
```

### Key Features
- [ ] Compare current month to prior year baseline
- [ ] Flag districts with missing or late data
- [ ] Generate email alerts for RED status
- [ ] Store historical tracking (trend over time)

### Success Criteria
- [ ] Automated monthly execution
- [ ] Alerts working correctly
- [ ] Integrated into Goal 2 QA checklist
- [ ] Peer review approved

---

## V16: Mississippi State Reporting (FINAL)

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 3 (Team Roadmap - LEAD PROJECT)  
**Priority:** CRITICAL  
**Estimated Effort:** 20 hours (refinement from E06 draft)  
**Target Date:** 2026-10-31  

### Purpose
Final production version of E06 (Mississippi draft) after manager feedback and stakeholder review.

### Development Plan
- **September 2026:** Review E06 draft performance, identify gaps
- **October 2026:** Incorporate feedback, run on new school year data
- **Late October:** Final QA, stakeholder sign-off, DELIVER

### Success Criteria (Same as E06)
- [ ] All acceptance criteria from E06 met
- [ ] Production-ready code quality
- [ ] Stakeholder approval (Product, PM, MS state team)
- [ ] **ON-TIME DELIVERY by 2026-10-31**
- [ ] Positive VP feedback

### Notes
- This is your **SIGNATURE DELIVERABLE** for 2026
- Will be discussed in Solo Flight Certification review
- Represents transition from "assisted" to "independent" capability

---

## V17: GAMM Validation Dataset (Production)

**Status:** 🔴 Not Started  
**Goal:** Goal 4 (GAMM Validation)  
**Priority:** CRITICAL (Goal 4 dependency)  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-11-15  

### Purpose
Production dataset for Goal 4 GAMM Phase 1 validation. Clean longitudinal file optimized for GAMM model fitting in R.

### Input Tables
- F04 (Longitudinal Growth File)
- E11 (Representativeness check to validate sample)

### Output Schema
```sql
-- Optimized for R import
CREATE TABLE gamm_validation_dataset AS
SELECT
  student_id,
  school_id,
  test_sequence,  -- 1, 2, 3, ...
  
  -- Time variables
  grade_level,
  month_index,  -- 0-9 within school year
  school_year,
  test_date,
  days_since_baseline,
  
  -- Outcome
  unified_scale_score,  -- Y in GAMM model
  
  -- For variance components
  -- (student random effect = student_id)
  -- (school random effect = school_id)
  
  -- Covariates (if needed for validation)
  baseline_score,
  prior_score,
  
  -- Sample inclusion flags
  included_in_norming_sample BOOLEAN,
  weight NUMBER(10,6)  -- Post-stratification weight (if computed)
  
FROM longitudinal_growth_file
WHERE ...
```

### Key Requirements from GAMM Proposal
- [ ] Students with 2+ tests (ideally 4-6)
- [ ] Full school year coverage (fall-spring)
- [ ] Clean validity flags (no anomalies)
- [ ] Sufficient sample per grade-month (n ≥ 500)
- [ ] Representativeness validated (E11 check passing)

### Testing Plan
```sql
-- TEST 1: Sample size per grade-month
SELECT grade_level, month_index, COUNT(*) AS n
FROM gamm_validation_dataset
GROUP BY grade_level, month_index
HAVING COUNT(*) < 500;
-- Expected: 0 rows (all cells have n ≥ 500)

-- TEST 2: Student test frequency distribution
SELECT 
  tests_per_student,
  COUNT(*) AS n_students
FROM (
  SELECT student_id, COUNT(*) AS tests_per_student
  FROM gamm_validation_dataset
  GROUP BY student_id
)
GROUP BY tests_per_student
ORDER BY tests_per_student;
-- Expected: Majority have 2-6 tests
```

### Deliverable Package
- [ ] SQL extraction script (this query)
- [ ] CSV export for R import
- [ ] Data dictionary
- [ ] QA report (F05 run on dataset)
- [ ] Representativeness validation (E11 results)

### Success Criteria
- [ ] Dataset meets all GAMM Phase 1 requirements
- [ ] R script successfully imports and fits initial model
- [ ] Documented and reproducible
- [ ] Supports 8-10 page technical memo (Goal 4 deliverable)

---

## V18: GAMM Diagnostic Query Suite

**Status:** 🔴 Not Started  
**Goal:** Goal 4 (GAMM Validation)  
**Priority:** MEDIUM (Goal 4 support)  
**Estimated Effort:** 20 hours  
**Target Date:** 2026-11-30  

### Purpose
SQL queries to support GAMM diagnostics: residual analysis, bootstrap sampling, stability checks. Complements R-based modeling.

### Components

**1. Bootstrap Sample Generator**
```sql
-- Generate 500 bootstrap samples for stability analysis
CREATE TABLE gamm_bootstrap_samples AS
SELECT
  bootstrap_iteration,
  student_id,
  ...
FROM gamm_validation_dataset
SAMPLE (ROW(1.0)) SEED (1 + bootstrap_iteration);
-- Repeat for iteration = 1 to 500
```

**2. Grade-Month Summary Statistics**
```sql
-- Compute mean, SD, median by grade-month for comparison with GAMM fitted values
SELECT
  grade_level,
  month_index,
  COUNT(*) AS n,
  AVG(unified_scale_score) AS mean_score,
  STDDEV(unified_scale_score) AS sd_score,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY unified_scale_score) AS median_score
FROM gamm_validation_dataset
GROUP BY grade_level, month_index;
```

**3. Residual Analysis Support**
```sql
-- After GAMM fit in R, import predicted values and compute residuals
CREATE TABLE gamm_residuals AS
SELECT
  g.*,
  r.predicted_score,
  g.unified_scale_score - r.predicted_score AS residual
FROM gamm_validation_dataset g
JOIN r_gamm_predictions r USING (student_id, test_sequence);

-- Flag outliers (|residual| > 3 SD)
SELECT * FROM gamm_residuals
WHERE ABS(residual) > 3 * (SELECT STDDEV(residual) FROM gamm_residuals);
```

### Success Criteria
- [ ] Supports all GAMM Phase 1 diagnostics
- [ ] Bootstrap sampling reproducible
- [ ] Residual analysis queries functional
- [ ] Documented and integrated with Goal 4 memo

---

## Reusable Components (Goal 2: ≥20 Components)

### Development Strategy
**DO NOT build components separately.** Extract them FROM queries as you build F01-V18.

### Extraction Process
1. Build query (e.g., F01, E06)
2. Identify reusable sections (WHERE clause, SELECT clause, QA check)
3. Extract to separate `.sql` file in `/components/` directory
4. Add parameters/documentation
5. Test component standalone
6. Commit to Git

### Component Types

**WHERE Clause Components (8 total)**
- W01-W08: See Master Registry
- Estimated effort: 2-3 hours each
- Build during: Q2-Q3 2026 (extracted from F01, E06, E08)

**SELECT Clause Components (6 total)**
- S01-S06: See Master Registry
- Estimated effort: 2-4 hours each
- Build during: Q2-Q3 2026 (extracted from F01, F02, F04)

**QA Validation Components (6 total)**
- Q01-Q06: See Master Registry
- Estimated effort: 2-3 hours each
- Build during: Q2-Q3 2026 (extracted from F05, E11, R15)

### Example: Extracting W02 (Grade Band Filter)

**Original code in F01:**
```sql
AND (
  ($GRADE_BAND IS NOT NULL AND
    CASE $GRADE_BAND
      WHEN 'elementary' THEN (context_gradeid - 1014) BETWEEN 0 AND 5
      WHEN 'middle'     THEN (context_gradeid - 1014) BETWEEN 6 AND 8
      WHEN 'high'       THEN (context_gradeid - 1014) BETWEEN 9 AND 12
      ELSE FALSE
    END
  )
  OR
  ($GRADE_BAND IS NULL AND ...)
)
```

**Extracted component (W02_grade_band_filter.sql):**
```sql
/*******************************************************************************
 * COMPONENT: Grade Band Filter (W02)
 * PURPOSE: Reusable WHERE clause for filtering by grade band or single grade
 * PARAMETERS:
 *   - $GRADE_BAND: 'elementary', 'middle', 'high', or NULL
 *   - $TARGET_GRADE_STR: Single grade as string ('0','1',...,'12'), or ''
 * USAGE: Include in WHERE clause of main query
 ******************************************************************************/

AND (
  ($GRADE_BAND IS NOT NULL AND
    CASE $GRADE_BAND
      WHEN 'elementary' THEN (context_gradeid - 1014) BETWEEN 0 AND 5
      WHEN 'middle'     THEN (context_gradeid - 1014) BETWEEN 6 AND 8
      WHEN 'high'       THEN (context_gradeid - 1014) BETWEEN 9 AND 12
      ELSE FALSE  -- Reject invalid GRADE_BAND
    END
  )
  OR
  ($GRADE_BAND IS NULL AND (
    NULLIF($TARGET_GRADE_STR,'') IS NULL
    OR (context_gradeid - 1014) = TRY_TO_NUMBER(NULLIF($TARGET_GRADE_STR,''))
  ))
)
```

**Documentation in Git:**
- Include example usage
- List queries that use this component
- Version history

### Component Tracking

| Component ID | Extracted From | Hours | Status | Git Commit |
|--------------|----------------|-------|--------|------------|
| W01 | F01 | 2 | 🔴 | ⬜ |
| W02 | F01 | 3 | 🔴 | ⬜ |
| ... | ... | ... | ... | ... |

**Target:** ≥20 components by Q4 2026

---

## Summary: All Query Deliverables

### Foundation (Q1 2026)
- F01-F05: 5 queries, 114 hours

### Expansion (Q2 2026)
- E06-E11: 6 queries, 155 hours

### Refinement (Q3 2026)
- R12-R15: 4 queries, 65 hours

### Validation (Q4 2026)
- V16-V18: 3 queries, 55 hours

### Secondary (Q4 2026)
- A01-A02 (ADW): 2 queries, 30 hours
- M01 (Mongo): 1 query, 20 hours

### Components (Q2-Q4 2026)
- W01-W08, S01-S06, Q01-Q06: 20 components, 50 hours

**GRAND TOTAL: 21 queries + 20 components = 489 hours over 12 months**  
**Average: ~41 hours/month or ~10 hours/week**

---

## Risk Assessment

**Achievability Analysis:**
- Total effort: 489 hours
- Available: ~40 hours/month × 12 months = ~480 hours
- **Buffer: -9 hours (TIGHT but feasible)**

**Assumptions:**
- 50% of time (20 hrs/week) available for query development
- Other 50% for: meetings, monthly reporting, RFP analysis (Goal 3), ad hoc requests
- No major scope changes or competing VP priorities

**Mitigation Strategies:**
1. **Prioritize ruthlessly** - Mississippi (E06/V16) is non-negotiable
2. **Batch peer reviews** - Schedule monthly review sessions
3. **Reuse aggressively** - Copy/paste from F01 whenever possible
4. **Simplify low-priority queries** - E09 (item-level) could be deferred
5. **Protect development time** - Block calendar, communicate boundaries

**Escalation Triggers:**
- By Q2 review: <8 queries complete → Discuss scope reduction with manager
- By Q3 review: <13 queries complete → Defer ADW/Mongo to 2027
- Mississippi deadline slips → ESCALATE IMMEDIATELY

---

## Next Steps

1. **Week 1 (Feb 2026):** Finish F01 testing, Git commit
2. **Week 2-4:** Start F02, F03, F04 in parallel
3. **Week 5-10:** Complete F05, start E06 (Mississippi) early
4. **Month 3 Review:** Validate on track for Q1 milestone (5 scripts)
