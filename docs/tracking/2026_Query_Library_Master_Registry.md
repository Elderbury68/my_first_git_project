# 2026 Query Library Master Registry
## Tracking System for Goals 1-4

**Owner:** Michael P. Dahlin  
**Created:** 2025-02-04  
**Last Updated:** 2025-02-04  

---

## Goal Targets Summary

| Goal | Target | Deadline | Status |
|------|--------|----------|--------|
| Goal 1: Solo Flight | ≥15 Snowflake scripts | Q3 2026 | 🔴 Not Started |
| Goal 2: Operational Excellence | ≥20 reusable components | Q4 2026 | 🔴 Not Started |
| Goal 3: Team Roadmap | 3 deliverables | Q4 2026 | 🔴 Not Started |
| Goal 4: GAMM Validation | 1 technical memo | Q4 2026 | 🔴 Not Started |

**Current Count:** 0/15 scripts, 0/20 components

---

## Master Query Registry

### Foundation Queries (Priority 1 - Q1 2026)

| ID | Query Name | Goal | Type | Status | Peer Review | Git Commit | Target Date |
|----|-----------|------|------|--------|-------------|------------|-------------|
| F01 | Multi-Product Test Extraction | G1 | Core | 🟡 Draft | ⬜ Pending | ⬜ No | 2026-03-15 |
| F02 | Student Roster with Demographics | G1 | Core | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-03-31 |
| F03 | School-District Hierarchy | G1 | Core | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-03-31 |
| F04 | Longitudinal Growth File | G1, G4 | Core | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-03-31 |
| F05 | Data Quality Dashboard | G1, G2 | QA | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-03-31 |

**Q1 Milestone:** 5 scripts completed, peer reviewed, committed to Git

---

### Expansion Queries (Priority 2 - Q2 2026)

| ID | Query Name | Goal | Type | Status | Peer Review | Git Commit | Target Date |
|----|-----------|------|------|--------|-------------|------------|-------------|
| E06 | Mississippi State Reporting (DRAFT) | G1, G3 | State | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-06-15 |
| E07 | Florida Blueprint Support | G1, G3 | State | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-06-30 |
| E08 | Fall-to-Spring Growth Pairs | G1 | Analytics | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-06-30 |
| E09 | Item-Level Response Data | G1 | Core | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-06-30 |
| E10 | Generic State Pull Template | G1 | State | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-06-30 |
| E11 | Sample Representativeness Check | G1, G2 | QA | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-06-30 |

**Q2 Milestone:** 11 total scripts (Goal 1: 73% complete), Mississippi DRAFT ready, GAMM dataset prepared

---

### Refinement Queries (Priority 3 - Q3 2026)

| ID | Query Name | Goal | Type | Status | Peer Review | Git Commit | Target Date |
|----|-----------|------|------|--------|-------------|------------|-------------|
| R12 | Multi-Year Longitudinal | G1 | Analytics | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-09-15 |
| R13 | Screening vs Progress Monitoring | G1 | Analytics | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-09-15 |
| R14 | Floor/Ceiling Analysis Dataset | G1 | Analytics | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-09-15 |
| R15 | Monthly Freshness Monitor | G1, G2 | QA | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-09-30 |

**Q3 Milestone:** ✅ **GOAL 1 COMPLETE** (≥15 scripts), Mississippi in final testing

---

### Validation & Delivery (Priority 4 - Q4 2026)

| ID | Query Name | Goal | Type | Status | Peer Review | Git Commit | Target Date |
|----|-----------|------|------|--------|-------------|------------|-------------|
| V16 | Mississippi State Reporting (FINAL) | G1, G3 | State | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-10-31 |
| V17 | GAMM Validation Dataset (Production) | G4 | Analytics | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-11-15 |
| V18 | GAMM Diagnostic Query Suite | G4 | QA | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-11-30 |

**Q4 Milestone:** Goal 3 Mississippi DELIVERED, Goal 4 GAMM memo complete, Solo Flight Certification

---

### Secondary Scripts (ADW & Mongo - Q4 2026)

| ID | Query Name | Goal | Type | Status | Peer Review | Git Commit | Target Date |
|----|-----------|------|------|--------|-------------|------------|-------------|
| A01 | ADW Student Roster Extract | G1 | ADW | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-11-30 |
| A02 | ADW School Hierarchy Extract | G1 | ADW | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-12-15 |
| M01 | Mongo Test Event Query | G1 | Mongo | 🔴 Not Started | ⬜ Pending | ⬜ No | 2026-12-15 |

**Q4 Final:** ✅ **GOAL 1 COMPLETE** (15 Snowflake + 2 ADW + 1 Mongo)

---

## Reusable Components (Goal 2: ≥20 by Q4 2026)

### WHERE Clause Components (Target: 8)

| ID | Component Name | Lines of Code | Status | Git Commit | Target Date |
|----|---------------|---------------|--------|------------|-------------|
| W01 | date_range_filter.sql | ~15 | 🔴 Not Started | ⬜ No | 2026-06-30 |
| W02 | grade_band_filter.sql | ~25 | 🔴 Not Started | ⬜ No | 2026-06-30 |
| W03 | geography_filter.sql | ~20 | 🔴 Not Started | ⬜ No | 2026-06-30 |
| W04 | test_validity_filter.sql | ~15 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| W05 | school_list_filter.sql | ~20 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| W06 | test_characteristics.sql | ~30 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| W07 | student_testing_frequency.sql | ~15 | 🔴 Not Started | ⬜ No | 2026-08-31 |
| W08 | school_year_alignment.sql | ~15 | 🔴 Not Started | ⬜ No | 2026-08-31 |

### SELECT Components (Target: 6)

| ID | Component Name | Lines of Code | Status | Git Commit | Target Date |
|----|---------------|---------------|--------|------------|-------------|
| S01 | grade_level_calculation.sql | ~10 | 🔴 Not Started | ⬜ No | 2026-06-30 |
| S02 | json_context_extract.sql | ~40 | 🔴 Not Started | ⬜ No | 2026-06-30 |
| S03 | json_catscores_extract.sql | ~15 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| S04 | month_placement_logic.sql | ~20 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| S05 | demographic_joins.sql | ~25 | 🔴 Not Started | ⬜ No | 2026-08-31 |
| S06 | norm_lookup_joins.sql | ~30 | 🔴 Not Started | ⬜ No | 2026-09-30 |

### QA Validation Components (Target: 6)

| ID | Component Name | Lines of Code | Status | Git Commit | Target Date |
|----|---------------|---------------|--------|------------|-------------|
| Q01 | preflight_table_exists.sql | ~10 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| Q02 | preflight_date_range.sql | ~20 | 🔴 Not Started | ⬜ No | 2026-07-31 |
| Q03 | preflight_json_parse.sql | ~25 | 🔴 Not Started | ⬜ No | 2026-08-31 |
| Q04 | checkpoint_row_counts.sql | ~15 | 🔴 Not Started | ⬜ No | 2026-08-31 |
| Q05 | qa_null_rates.sql | ~20 | 🔴 Not Started | ⬜ No | 2026-09-30 |
| Q06 | qa_anomaly_detection.sql | ~25 | 🔴 Not Started | ⬜ No | 2026-09-30 |

**Component Count:** 0/20 complete

---

## Status Legend

- 🔴 **Not Started** - No work begun
- 🟡 **Draft** - Initial version written, needs testing
- 🟢 **In Review** - Testing complete, awaiting peer review
- ✅ **Complete** - Peer reviewed, documented, committed to Git
- ⬜ **Pending** - Not yet started
- ✔️ **Done** - Completed

---

## Critical Path Dependencies

```
F01 (Multi-Product) → E06 (Mississippi) → V16 (MS Final)
                    → E08 (Growth Pairs) → R12 (Multi-Year)
                    → F04 (Longitudinal) → V17 (GAMM Dataset)

F02 (Student Roster) → S05 (Demographic Joins)

F03 (School Hierarchy) → S05 (Demographic Joins)

F05 (QA Dashboard) → Q01-Q06 (All QA Components)
```

**Critical Path:** F01 must be completed FIRST before most other queries can proceed.

---

## Weekly Progress Tracking Template

### Week of [DATE]

**Hours Invested This Week:** _____ hours

**Queries Advanced:**
- [ ] Query ID: _____ (Status: 🔴 → 🟡)
- [ ] Query ID: _____ (Status: 🟡 → 🟢)
- [ ] Query ID: _____ (Status: 🟢 → ✅)

**Components Advanced:**
- [ ] Component ID: _____ (Status: 🔴 → ✅)

**Blockers/Issues:**
1. _____
2. _____

**Next Week Priorities:**
1. _____
2. _____
3. _____

**Manager Check-in Topics:**
- _____

---

## Quarterly Review Template

### Q[X] 2026 Review

**Goal 1 Progress:** ___/15 Snowflake scripts (___%)  
**Goal 2 Progress:** ___/20 reusable components (___%)  
**Goal 3 Progress:** [Mississippi: ___ | Florida: ___ | RFP: ___]  
**Goal 4 Progress:** [Dataset: ___ | Memo: ___]

**Wins This Quarter:**
1. _____
2. _____
3. _____

**Challenges This Quarter:**
1. _____
2. _____

**Adjustments Needed:**
- _____

**Next Quarter Priorities:**
1. _____
2. _____
3. _____

---

## Risk Register

| Risk | Probability | Impact | Mitigation | Owner |
|------|-------------|--------|------------|-------|
| Mississippi timeline slips due to external dependencies | Medium | High | Start early Q2, build in 2-week buffer | Mike |
| GAMM data availability delayed | Medium | Medium | Have backup dataset ready, communicate early | Mike |
| Peer review bottleneck | Medium | Medium | Schedule review time in advance, batch reviews | Mike |
| ADW/Mongo access delayed | Low | Medium | Request access Q3, have alternative examples ready | Mike |
| Competing priorities from VP | Medium | High | Maintain transparent priority list with manager | Manager |

---

## Manager Review Checkpoints

- [ ] **End of Q1 2026** - Review 5 foundation queries, validate solo capability progress
- [ ] **End of Q2 2026** - Review 11 total queries, approve Mississippi draft
- [ ] **End of Q3 2026** - **Solo Flight Certification Decision** (≥15 scripts complete)
- [ ] **End of Q4 2026** - Final review: Mississippi delivered, GAMM memo complete

---

## Git Repository Structure

```
/psychometric-queries/
├── /snowflake/
│   ├── /foundation/
│   │   ├── F01_multi_product_extraction.sql
│   │   ├── F02_student_roster.sql
│   │   ├── F03_school_hierarchy.sql
│   │   ├── F04_longitudinal_growth.sql
│   │   └── F05_data_quality_dashboard.sql
│   ├── /analytics/
│   │   ├── E08_fall_to_spring_pairs.sql
│   │   ├── R12_multi_year_longitudinal.sql
│   │   ├── R13_screening_vs_pm.sql
│   │   └── R14_floor_ceiling_analysis.sql
│   ├── /state-reporting/
│   │   ├── E06_mississippi_state_draft.sql
│   │   ├── E07_florida_blueprint.sql
│   │   ├── E10_generic_state_template.sql
│   │   └── V16_mississippi_state_final.sql
│   ├── /qa/
│   │   ├── F05_data_quality_dashboard.sql
│   │   ├── E11_sample_representativeness.sql
│   │   └── R15_monthly_freshness.sql
│   └── /gamm-validation/
│       ├── V17_gamm_dataset.sql
│       └── V18_gamm_diagnostics.sql
├── /adw/
│   ├── A01_student_roster_extract.sql
│   └── A02_school_hierarchy_extract.sql
├── /mongo/
│   └── M01_test_event_query.js
└── /components/
    ├── /where-clauses/
    │   ├── W01_date_range_filter.sql
    │   ├── W02_grade_band_filter.sql
    │   ├── W03_geography_filter.sql
    │   ├── W04_test_validity_filter.sql
    │   ├── W05_school_list_filter.sql
    │   ├── W06_test_characteristics.sql
    │   ├── W07_student_testing_frequency.sql
    │   └── W08_school_year_alignment.sql
    ├── /select-clauses/
    │   ├── S01_grade_level_calculation.sql
    │   ├── S02_json_context_extract.sql
    │   ├── S03_json_catscores_extract.sql
    │   ├── S04_month_placement_logic.sql
    │   ├── S05_demographic_joins.sql
    │   └── S06_norm_lookup_joins.sql
    └── /qa-validation/
        ├── Q01_preflight_table_exists.sql
        ├── Q02_preflight_date_range.sql
        ├── Q03_preflight_json_parse.sql
        ├── Q04_checkpoint_row_counts.sql
        ├── Q05_qa_null_rates.sql
        └── Q06_qa_anomaly_detection.sql
```

---

## Notes

- All scripts must pass peer code review before counting toward goals
- All scripts must be documented and version-controlled in Git
- Mississippi (V16) is a LEAD project - represents advanced capability
- Florida (E07) is support role - lower complexity but external deadline
- GAMM work (V17, V18) contingent on VP approval and data availability
- ADW/Mongo scripts (A01, A02, M01) are lower priority - Q4 only
- Reusable components extracted FROM queries as they're built, not separate development
