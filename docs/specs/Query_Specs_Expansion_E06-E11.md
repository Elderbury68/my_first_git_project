# Query Specifications: Expansion Queries (E06-E11)

---

## E06: Mississippi State Reporting (DRAFT)

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 3 (Team Roadmap - LEAD PROJECT)  
**Priority:** CRITICAL - Your lead deliverable for Q4  
**Estimated Effort:** 60 hours (DRAFT), 20 hours additional for FINAL (V16)  
**Target Date:** 2026-06-15 (DRAFT), 2026-10-31 (FINAL)  

### Purpose
**YOUR LEAD PROJECT.** Generalized Mississippi state reporting solution that extracts test data, applies MS-specific filters, computes growth-to-proficiency, and formats for state partner delivery. This is your opportunity to demonstrate advanced independent capability.

### Strategic Importance
- External stakeholder (Mississippi DOE)
- Revenue-generating partnership
- Demonstrates production-quality psychometric work
- VP visibility on deliverable

### Input Tables
- Output from F01 (Multi-Product Test Extraction) with TARGET_STATE='MS'
- Mississippi district participation roster (source TBD)
- Mississippi proficiency cut scores (source TBD)
- F02 (Student Roster) for demographics
- F03 (School-District Hierarchy)

### Output Schema
```sql
CREATE TABLE mississippi_state_report_YYYY (
  -- Student identifiers
  state_student_id STRING,  -- Mississippi SAIS ID
  district_id STRING,
  district_name STRING,
  school_id STRING,
  school_name STRING,
  
  -- Demographics (MS-required breakouts)
  grade_level INTEGER,
  race_ethnicity STRING,
  gender STRING,
  ell_status STRING,
  sped_status STRING,
  frl_status STRING,
  
  -- Test event
  test_product STRING,  -- SR, SM
  test_date DATE,
  school_year STRING,
  test_window STRING,  -- Fall, Winter, Spring
  
  -- Status scores
  unified_scale_score NUMBER(10,6),
  percentile_rank INTEGER,
  proficiency_level STRING,  -- Below Basic, Basic, Proficient, Advanced
  
  -- Growth (if multiple tests)
  baseline_score NUMBER(10,6),
  baseline_date DATE,
  growth_points NUMBER(10,6),  -- followup - baseline
  cgp INTEGER,  -- Conditional Growth Percentile (from GAMM if available, else SGP)
  growth_category STRING,  -- Low, Medium, High
  
  -- Proficiency projection
  distance_to_proficiency NUMBER(10,6),
  projected_proficiency_date DATE,  -- Estimated date to reach proficient
  on_track_to_proficiency BOOLEAN,
  
  -- Flags
  included_in_state_accountability BOOLEAN,
  exclusion_reason STRING  -- If excluded: 'insufficient tests', 'invalid score', etc.
)
```

### Key Features to Implement

**Phase 1: Data Extraction (Build from F01)**
- [ ] Use F01 template, set TARGET_STATE='MS'
- [ ] Add district participation filter (only MS participating districts)
  - [ ] Source: Need to get participation roster from Product or state team
- [ ] Apply MS-specific validity rules:
  - [ ] Minimum test duration (source: MS state requirements)
  - [ ] Exclude Spanish products (MS doesn't use SRS/SMS)
  - [ ] Require valid state_student_id (no NULL)

**Phase 2: Proficiency Mapping**
- [ ] Load MS proficiency cut scores
  - [ ] Source: Need psychometric team to provide cuts by grade/product
  - [ ] Format: `grade, product, below_basic_max, basic_max, proficient_max, advanced_min`
- [ ] Map unified_scale_score → proficiency_level
- [ ] Compute distance_to_proficiency (score - proficient_threshold)

**Phase 3: Growth Calculations**
- [ ] Identify baseline/followup pairs (use F04 logic)
- [ ] Compute growth_points = followup_score - baseline_score
- [ ] Compute CGP (if GAMM available from Goal 4, else use legacy SGP)
- [ ] Map CGP → growth_category:
  - [ ] Low: CGP <40
  - [ ] Medium: CGP 40-60
  - [ ] High: CGP >60

**Phase 4: Proficiency Projection**
- [ ] If student below proficient:
  - [ ] Compute monthly growth rate from observed growth
  - [ ] Project months to proficiency
  - [ ] Flag on_track_to_proficiency (can reach by EOY)
- [ ] If student already proficient:
  - [ ] distance_to_proficiency = 0
  - [ ] projected_proficiency_date = NULL
  - [ ] on_track_to_proficiency = TRUE

**Phase 5: Demographics Enrichment**
- [ ] Join F02 (Student Roster) on student_id
- [ ] Apply MS-required demographic breakouts
- [ ] Handle missing demographics (default to 'Not Reported')

**Phase 6: Quality Assurance**
- [ ] Apply F05 (QA Dashboard) to MS extract
- [ ] Check:
  - [ ] All students have valid state_student_id
  - [ ] All participating districts represented
  - [ ] Proficiency level distribution reasonable (not 90% Below Basic)
  - [ ] Growth calculations only for students with 2+ tests
  - [ ] No impossible growth (>200 points in 3 months)
- [ ] Generate QA summary report

**Phase 7: Delivery Format**
- [ ] CSV export with MS-specified column names
- [ ] Separate files by test window (Fall, Winter, Spring)
- [ ] Include data dictionary and metadata file
- [ ] Checksum for data integrity

### Development Plan

**Weeks 1-2 (Early May 2026):** Discovery & Planning
- [ ] Meet with Product/PM to get MS requirements document
- [ ] Obtain district participation roster
- [ ] Obtain proficiency cut scores
- [ ] Review MS contract/SLA for delivery timelines
- [ ] Identify dependencies (GAMM? SGP?)
- [ ] Create detailed project plan with manager

**Weeks 3-6 (Mid May - Early June 2026):** Core Development
- [ ] Build Phase 1-3 (extraction, proficiency, growth)
- [ ] Test on sample data (MODE='sample')
- [ ] Validate calculations with known examples
- [ ] Weekly check-ins with manager

**Weeks 7-8 (Mid June 2026):** Enrichment & QA
- [ ] Build Phase 4-6 (projections, demographics, QA)
- [ ] Full dataset test (MODE='full')
- [ ] Peer code review
- [ ] **DELIVER DRAFT to manager by 2026-06-15**

**Weeks 9-18 (July-October 2026):** Refinement → FINAL (V16)
- [ ] Incorporate manager feedback
- [ ] Run on new school year data (2025-26)
- [ ] Stakeholder review (Product, PM, state team)
- [ ] Final QA validation
- [ ] **DELIVER FINAL (V16) by 2026-10-31**

### Testing Plan

**TEST 1: Single District, Sample Mode**
```sql
SET TARGET_STATE = 'MS';
SET TARGET_DISTRICT = 'TEST_DISTRICT_123';
SET MODE = 'sample';
-- Expected: Few hundred records, validates core logic
```

**TEST 2: Full MS Extract**
```sql
SET TARGET_STATE = 'MS';
SET MODE = 'full';
-- Expected: 50,000-200,000 records (estimate), completes in <30 min
```

**TEST 3: Proficiency Mapping Validation**
- Manually verify 10 students at each proficiency level
- Check against psychometric team's independent calculation

**TEST 4: Growth Calculation Validation**
- Compare CGP to legacy SGP for 100 students
- Correlation should be r > 0.90

**TEST 5: QA Dashboard**
- Run F05 on MS extract
- All quality checks pass

### Success Criteria
- [ ] Meets all MS state requirements (documented checklist)
- [ ] QA dashboard 100% pass rate
- [ ] Peer review approved
- [ ] Manager validates delivery-ready quality
- [ ] Positive feedback from Product/PM
- [ ] On-time delivery (DRAFT by Q2, FINAL by Q4)

### Risk Mitigation
- **Risk:** Requirements unclear or change mid-development
  - **Mitigation:** Get written requirements early, weekly check-ins
- **Risk:** GAMM (Goal 4) not ready, need to use SGP
  - **Mitigation:** Build SGP fallback, clearly document which metric used
- **Risk:** Data quality issues in MS extract
  - **Mitigation:** Start with sample mode, escalate issues early
- **Risk:** Competing VP priorities delay development
  - **Mitigation:** Protect 5-10 hrs/week for MS work, communicate conflicts early

### Notes
- This is YOUR project to lead - demonstrate ownership
- Document everything: decisions, trade-offs, stakeholder conversations
- This deliverable will be referenced in your Solo Flight Certification review

---

## E07: Florida Blueprint Support

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 3 (Team Roadmap - SUPPORT ROLE)  
**Priority:** MEDIUM - Supporting Ty/Edison, external deadline  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-06-30 (subject to external dependency)  

### Purpose
Support Ty and Edison with technical extraction of STAR data aligned to Florida state blueprints. Extract test records filtered to Florida schools with blueprint metadata.

### Input Tables
- Output from F01 (Multi-Product Test Extraction) with TARGET_STATE='FL'
- Blueprint metadata (source: Ty/Edison)

### Output Schema
```sql
CREATE TEMP TABLE florida_blueprint_support (
  activity_id STRING,
  student_id STRING,
  school_id STRING,
  
  -- Test event
  test_date DATE,
  grade_level INTEGER,
  product STRING,
  
  -- Blueprint metadata (from JSON or separate source)
  blueprint_id STRING,
  blueprint_version STRING,
  blueprint_standard STRING,  -- FL state standard alignment
  
  -- Scores
  unified_scale_score NUMBER(10,6),
  percentile_rank INTEGER,
  
  -- XML support (if needed)
  xml_metadata TEXT  -- Blueprint definition in XML format
)
```

### Key Features to Implement
- [ ] Use F01 as base, set TARGET_STATE='FL'
- [ ] Extract blueprint_id from JSON (Context.bpId, Context.bpVer)
- [ ] If XML metadata stored in json_data, extract to separate column
- [ ] Filter to schools Ty/Edison specify (SCHOOL_LIST parameter)
- [ ] Support date range Ty/Edison need (likely fall 2025 or spring 2026)

### Development Plan
- **Week 1:** Meet with Ty/Edison to clarify exact requirements
- **Week 2:** Build extraction (should be straightforward from F01)
- **Week 3:** Test and deliver to Ty/Edison for review
- **Week 4:** Revisions based on feedback

### Success Criteria
- [ ] Ty/Edison confirm data meets their needs
- [ ] On-time delivery aligned with Florida state deadline
- [ ] Peer review approved
- [ ] Documented in Git

### Notes
- This is a SUPPORT role - Ty/Edison lead, you provide technical extraction
- Keep effort bounded (<20 hours) - escalate if scope grows
- External deadline drives timeline - stay flexible

---

## E08: Fall-to-Spring Growth Pairs

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** MEDIUM  
**Estimated Effort:** 20 hours  
**Target Date:** 2026-06-30  

### Purpose
Specialized longitudinal query for within-year growth analysis. Extracts only students with both fall and spring tests in same school year, formatted as one row per student with baseline and followup.

### Input Tables
- Output from F04 (Longitudinal Growth File)

### Output Schema
```sql
CREATE TEMP TABLE fall_to_spring_pairs (
  student_id STRING,
  school_id STRING,
  school_year STRING,
  grade_level INTEGER,
  
  -- Baseline (Fall)
  fall_test_id STRING,
  fall_test_date DATE,
  fall_score NUMBER(10,6),
  fall_month INTEGER,  -- Typically 0-2
  
  -- Followup (Spring)
  spring_test_id STRING,
  spring_test_date DATE,
  spring_score NUMBER(10,6),
  spring_month INTEGER,  -- Typically 6-9
  
  -- Growth
  growth_points NUMBER(10,6),  -- spring_score - fall_score
  days_elapsed INTEGER,
  growth_per_month NUMBER(10,6),  -- Annualized monthly rate
  
  -- Context
  product STRING,
  cgp INTEGER  -- If available from GAMM
)
```

### Key Features to Implement
- [ ] Start from F04 (longitudinal file)
- [ ] Define fall window (August-October, months 0-2)
- [ ] Define spring window (April-June, months 6-9)
- [ ] Filter to students with exactly 1 fall test AND 1 spring test
- [ ] Pivot to wide format (one row per student)
- [ ] Compute growth metrics
- [ ] Exclude students who changed schools mid-year (optional)

### Testing Plan
```sql
-- TEST 1: Verify fall/spring window logic
SELECT fall_month, COUNT(*) FROM fall_to_spring_pairs GROUP BY fall_month;
-- Expected: fall_month in {0, 1, 2}

SELECT spring_month, COUNT(*) FROM fall_to_spring_pairs GROUP BY spring_month;
-- Expected: spring_month in {6, 7, 8, 9}

-- TEST 2: Growth calculation accuracy
SELECT 
  growth_points,
  spring_score - fall_score AS check
FROM fall_to_spring_pairs
LIMIT 100;
-- Expected: growth_points = check
```

### Success Criteria
- [ ] All students have exactly 1 fall + 1 spring test
- [ ] Growth calculations accurate
- [ ] Peer review approved
- [ ] Documented in Git

---

## E09: Item-Level Response Data

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** LOW (specialized use case)  
**Estimated Effort:** 25 hours  
**Target Date:** 2026-06-30  

### Purpose
Extract item-level responses for psychometric analyses (IRT calibration, item fit, distractor analysis). One row per student-item interaction.

### Input Tables
- MART__*_PLAN_INSTANCE (json_data contains item responses)
- Item bank metadata (if separate table)

### Output Schema
```sql
CREATE TEMP TABLE item_level_responses (
  activity_id STRING,
  student_id STRING,
  test_date DATE,
  product STRING,
  
  -- Item
  item_id STRING,
  item_sequence INTEGER,  -- Position in test (1, 2, 3, ...)
  
  -- Response
  selected_response STRING,  -- A, B, C, D, or ''
  correct_response STRING,   -- A, B, C, D
  is_correct BOOLEAN,
  response_time_seconds INTEGER,
  
  -- Item metadata (if available)
  item_difficulty NUMBER(10,6),  -- Rasch b parameter
  item_strand STRING,  -- Content domain
  item_type STRING  -- MC, CR, etc.
)
```

### Key Features to Implement
- [ ] Parse JSON item response array from json_data
- [ ] Extract each item as separate row (LATERAL FLATTEN)
- [ ] Link to item bank for metadata (if available)
- [ ] Handle omitted responses (NULL or '')
- [ ] Validate response_time_seconds (positive, reasonable range)

### Testing Plan
```sql
-- TEST 1: Item sequence integrity
SELECT activity_id, item_sequence, COUNT(*)
FROM item_level_responses
GROUP BY activity_id, item_sequence
HAVING COUNT(*) > 1;
-- Expected: 0 rows (no duplicate items within test)

-- TEST 2: Response accuracy
SELECT 
  SUM(is_correct) AS total_correct,
  COUNT(*) AS total_items,
  SUM(is_correct) * 1.0 / COUNT(*) AS pct_correct
FROM item_level_responses;
-- Expected: 50-70% correct (typical STAR adaptive range)
```

### Success Criteria
- [ ] One row per student-item
- [ ] Response data matches test-level numcorrect/numitems
- [ ] Peer review approved
- [ ] Documented in Git

---

## E10: Generic State Pull Template

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight)  
**Priority:** MEDIUM (supports future state partnerships)  
**Estimated Effort:** 15 hours  
**Target Date:** 2026-06-30  

### Purpose
Generalized template for any state reporting extract. Minimal state-specific customization required. Based on E06 (Mississippi) but abstracted.

### Input Tables
- Output from F01 (Multi-Product Test Extraction)

### Output Schema
```sql
-- Same as E06 but with configurable parameters
CREATE TABLE generic_state_report (
  -- Identifiers
  state_student_id STRING,
  district_id STRING,
  school_id STRING,
  
  -- Demographics (configurable breakouts)
  grade_level INTEGER,
  demographic_1 STRING,  -- Configurable (race, gender, ell, etc.)
  demographic_2 STRING,
  demographic_3 STRING,
  
  -- Test event
  test_product STRING,
  test_date DATE,
  
  -- Status
  score NUMBER(10,6),
  percentile_rank INTEGER,
  proficiency_level STRING,  -- Map to state-specific levels
  
  -- Growth (optional)
  growth_points NUMBER(10,6),
  growth_category STRING
)
```

### Key Features to Implement
- [ ] Parameterized state selection (TARGET_STATE)
- [ ] Configurable demographic fields (list of columns to include)
- [ ] Configurable proficiency mapping (upload cut score table)
- [ ] Configurable output format (CSV column order, naming)
- [ ] Reusable for any state with <2 hours customization

### Success Criteria
- [ ] Can be adapted to new state in <2 hours
- [ ] Documented with step-by-step customization guide
- [ ] Peer review approved
- [ ] Tested on 2+ states (MS + FL or other)

---

## E11: Sample Representativeness Check

**Status:** 🔴 Not Started  
**Goal:** Goal 1 (Solo Flight), Goal 2 (QA)  
**Priority:** MEDIUM (supports Goal 4 GAMM norming)  
**Estimated Effort:** 20 hours  
**Target Date:** 2026-06-30  

### Purpose
Validate that STAR sample matches national population on key demographics. Used for norming validation and GAMM Phase 1 requirement.

### Input Tables
- Output from F01 (test extraction)
- F02 (Student Roster) for demographics
- F03 (School Hierarchy) for region/size/SES
- NCES reference data (population targets)

### Output Schema
```sql
-- Comparison of sample vs. population
CREATE TABLE representativeness_check (
  stratification_cell STRING,  -- e.g., "Region: Northeast, SES: Low"
  
  -- Population
  population_pct NUMBER(5,2),  -- From NCES
  
  -- Sample (unweighted)
  sample_n INTEGER,
  sample_pct NUMBER(5,2),
  
  -- Difference
  diff_pct NUMBER(5,2),  -- sample_pct - population_pct
  abs_diff_pct NUMBER(5,2),
  
  -- Status
  within_tolerance BOOLEAN,  -- TRUE if |diff| < 5%
  status STRING  -- 'OK', 'WARNING', 'CRITICAL'
)
```

### Key Features to Implement
- [ ] Load NCES population targets (by region, SES, urbanicity)
- [ ] Compute sample proportions from STAR data
- [ ] Compare sample vs. population
- [ ] Flag cells outside tolerance (±5 percentage points)
- [ ] Generate summary: % of cells within tolerance
- [ ] Visualizations (bar charts comparing sample vs. population)

### Testing Plan
```sql
-- TEST 1: All stratification cells represented
SELECT stratification_cell, COUNT(*)
FROM representativeness_check
GROUP BY stratification_cell;
-- Expected: All combinations of region × SES × urbanicity

-- TEST 2: Tolerance threshold
SELECT COUNT(*) AS cells_within_tolerance
FROM representativeness_check
WHERE within_tolerance = TRUE;
-- Expected: >80% of cells (Goal 4 GAMM requirement)
```

### Success Criteria
- [ ] Sample vs. population comparison complete
- [ ] Clear visualization of over/under-represented groups
- [ ] Meets GAMM norming acceptance criteria (±5% per cell)
- [ ] Peer review approved
- [ ] Documented in Git

---

## Summary: Expansion Queries

| Query | Effort (hours) | Priority | Target Date |
|-------|---------------|----------|-------------|
| E06 (MS Draft) | 60 | CRITICAL | 2026-06-15 |
| E07 (FL) | 15 | MEDIUM | 2026-06-30 |
| E08 (Fall-Spring) | 20 | MEDIUM | 2026-06-30 |
| E09 (Item-level) | 25 | LOW | 2026-06-30 |
| E10 (Generic State) | 15 | MEDIUM | 2026-06-30 |
| E11 (Representativeness) | 20 | MEDIUM | 2026-06-30 |
| **TOTAL** | **155** | | **Q2 2026** |

**Q2 Plan:** Focus 50% effort on E06 (Mississippi), 50% on E07-E11. Mississippi is your lead project - prioritize ruthlessly.

**Critical Path:** E06 (Mississippi) gates V16 (final delivery). Start early May 2026.
