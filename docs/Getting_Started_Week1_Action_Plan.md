# Getting Started: Week 1 Action Plan

**Your First Week (February 3-7, 2026)**

---

## Overview

You now have a comprehensive tracking system for reaching Goals 1-4. This guide tells you **exactly what to do this week** to launch the plan successfully.

---

## Week 1 Objectives

1. ✅ Finalize F01 (Multi-Product Test Extraction) - your template is 90% done
2. 📋 Set up tracking system
3. 📅 Schedule key reviews/meetings for Q1
4. 🎯 Validate feasibility with manager

**Expected time investment:** 12-15 hours

---

## Monday, February 3, 2026

### Morning (2 hours): Review & Organize

**Task 1: Read all tracking documents** (30 min)
- [ ] Read `2026_Query_Library_Master_Registry.md` (overview)
- [ ] Read `Query_Specs_Foundation_F01-F05.md` (your Q1 work)
- [ ] Skim `2026_Timeline_and_Tracking_Templates.md` (tracking)

**Task 2: Set up tracking files** (30 min)
- [ ] Create folder: `2026_Query_Library_Project/`
- [ ] Copy all `.md` files to this folder
- [ ] Create weekly log file: `Weekly_Logs_2026.md`
- [ ] Paste first weekly tracking template (from Timeline doc)

**Task 3: Calendar setup** (1 hour)
- [ ] Block 10 hours/week recurring: "Query Library Development"
  - Suggested: M/W/F 9-11am, Tu/Th 1-3pm (protect these!)
- [ ] Schedule Q1 manager review: Late March 2026
- [ ] Schedule peer review sessions: Monthly starting March

### Afternoon (3 hours): F01 Testing

**Task 4: F01 Sample Mode Testing** (3 hours)
- [ ] Open your revised F01 script (version 3.0 from today)
- [ ] Run Test 1 from Query_Specs_Foundation doc:
  ```sql
  SET PRODUCT = 'SR';
  SET SOURCE_TABLE = 'MART__SR_PLAN_INSTANCE';
  SET TARGET_STATE = 'WI';
  SET TARGET_GRADE_STR = '6';
  SET MODE = 'sample';
  ```
- [ ] Verify:
  - [ ] Query completes in <2 minutes
  - [ ] Configuration validation passes (4 checks)
  - [ ] Preflight checks pass (3 checks)
  - [ ] Checkpoint metrics display correctly
  - [ ] Final output table created successfully
  - [ ] Grade distribution shows only grade 6
- [ ] Document results in F01 test log
- [ ] Fix any errors (budget 1-2 hours for fixes)

**End of Day:** Update weekly log with progress

---

## Tuesday, February 4, 2026

### Morning (2 hours): F01 Full Mode Testing

**Task 5: F01 Full Mode Test** (2 hours)
- [ ] Run Test 2:
  ```sql
  SET PRODUCT = 'SR';
  SET GRADE_BAND = 'elementary';
  SET TARGET_STATE = NULL;  -- National
  SET MODE = 'full';
  ```
- [ ] Verify:
  - [ ] Query completes in <15 minutes
  - [ ] Row count in millions (reasonable for national elementary)
  - [ ] Grade distribution shows grades 0-5
  - [ ] Memory usage acceptable (<16GB)
- [ ] Document performance metrics

### Afternoon (3 hours): F01 Edge Case Testing

**Task 6: Validation Tests** (3 hours)
- [ ] Run Test 3 (invalid GRADE_BAND):
  ```sql
  SET GRADE_BAND = 'elementry';  -- Typo
  ```
  - [ ] Verify: Validation preflight FAILS with clear error
- [ ] Run Test 4 (case sensitivity):
  ```sql
  SET TARGET_STATE = 'wi';  -- Lowercase
  ```
  - [ ] Verify: Warning message appears
- [ ] Test NULL behavior: Set `TEST_TYPE_STR='0'` and verify rows with NULL testtype are excluded
- [ ] Test SCHOOL_LIST with formatting issues
- [ ] Document all results

**End of Day:** F01 should be fully tested and working

---

## Wednesday, February 5, 2026

### Morning (2 hours): F01 Documentation

**Task 7: Complete F01 Documentation** (2 hours)
- [ ] Add inline comments explaining each tier
- [ ] Create troubleshooting guide for common errors
- [ ] Add 3-5 copy/paste usage examples
- [ ] Write README for query (purpose, inputs, outputs, examples)

### Afternoon (2 hours): Git Setup & First Commit

**Task 8: Git Repository Setup** (2 hours)
- [ ] If not already done: Initialize Git repo for queries
- [ ] Create folder structure (from Master Registry):
  ```
  /psychometric-queries/
    /snowflake/
      /foundation/
    /components/
    /docs/
  ```
- [ ] Add F01 to `/snowflake/foundation/F01_multi_product_extraction.sql`
- [ ] Add README for F01
- [ ] Commit with message:
  ```
  feat: Add F01 Multi-Product Test Extraction (v3.0)
  
  - Configurable extraction for SR/SRS/SM/SMS/SEL
  - Geography/grade/test characteristic filtering
  - 4 validation preflights
  - 5-tier structure with QA checks
  - Fully tested in sample and full modes
  
  Goal 1 progress: 1/15 scripts (7%)
  ```
- [ ] If using team Git: Create pull request for peer review

**End of Day:** F01 is documented and committed

---

## Thursday, February 6, 2026

### Morning (2 hours): Manager Check-in

**Task 9: Schedule 30-min Manager Meeting** (2 hours including prep + meeting)
- [ ] Prepare agenda:
  1. Show F01 completed and committed to Git
  2. Walk through 2026 Query Library plan
  3. Discuss feasibility (489 hours over 12 months)
  4. Confirm Mississippi (E06/V16) timeline and priority
  5. Confirm RFP Evidence Gap scope (Goal 3)
  6. Request: protect 10 hrs/week for query development
  7. Request: monthly peer review time
  8. Schedule Q1 manager review (late March)
- [ ] Have Master Registry document ready to share
- [ ] Document manager feedback and action items

### Afternoon (2 hours): Plan Next Queries

**Task 10: F02/F03/F04 Planning** (2 hours)
- [ ] Review Query Specs for F02, F03, F04
- [ ] Identify blockers:
  - [ ] F02: Which student demographics tables exist? Ask data engineering
  - [ ] F03: School hierarchy source? Check with team
  - [ ] F04: Can reuse F01 directly? Plan approach
- [ ] Create task lists for each query
- [ ] Email data engineering for table access confirmation

**End of Day:** Next 3 queries scoped and blocked

---

## Friday, February 7, 2026

### Morning (2 hours): Peer Review Setup

**Task 11: Peer Review Planning** (1 hour)
- [ ] Identify 2-3 team members who can peer review
- [ ] Email introducing query library project
- [ ] Request: 1-hour review session per month (starting March)
- [ ] Share F01 script for initial feedback (optional)

**Task 12: Update Tracking** (1 hour)
- [ ] Fill out complete Week 1 tracking template
- [ ] Update Master Registry:
  - [ ] F01: 🟡 Draft → ✅ Complete
  - [ ] Add Git commit hash
- [ ] Calculate Goal 1 progress: 1/15 = 7%
- [ ] Prepare next week's priorities

### Afternoon (1 hour): Week 1 Retrospective

**Task 13: Reflect & Plan** (1 hour)
- [ ] What went well this week?
- [ ] What was harder than expected?
- [ ] Any concerns about the 12-month plan?
- [ ] Adjustments needed to timeline?
- [ ] Write brief summary for manager

**Task 14: Week 2 Planning**
- [ ] Set Week 2 goals:
  - [ ] Start F02 (Student Roster) - 6 hours
  - [ ] Start F03 (School Hierarchy) - 4 hours
  - [ ] Total: 10 hours (achievable)

---

## Week 1 Success Criteria

By end of Friday, you should have:
- ✅ F01 fully tested, documented, and committed to Git
- ✅ Tracking system operational
- ✅ Manager aligned on 2026 plan
- ✅ Peer reviewers identified
- ✅ Next 3 queries (F02/F03/F04) scoped
- ✅ Weekly tracking habit established

---

## Week 2-4 Preview (February 10 - March 7, 2026)

### Week 2: Start F02 & F03
- F02 Student Roster: Discovery, table exploration, draft query
- F03 School Hierarchy: Discovery, draft query
- Goal: Both queries in 🟡 Draft status

### Week 3: Finalize F02 & F03
- F02: Testing, peer review, documentation, Git commit
- F03: Testing, peer review, documentation, Git commit
- Goal: Both queries ✅ Complete

### Week 4: Start F04 Longitudinal
- F04: Build from F01 template, add sequencing logic
- Goal: F04 in 🟡 Draft status

**By end of March:** All 5 foundation queries complete → Q1 Milestone achieved

---

## Quick Wins to Build Momentum

1. **F01 is 90% done** - Just needs testing and documentation
2. **F02/F03 are similar** - Roster queries, can copy patterns
3. **F04 reuses F01** - Extend rather than rebuild
4. **F05 reuses F01** - QA checks extracted from F01

**You're not starting from zero. You have a template. Now execute.**

---

## Troubleshooting

**"I don't have 10 hours/week for query work"**
- Escalate to manager immediately
- Discuss priority trade-offs
- May need to adjust timeline or reduce scope

**"F01 testing uncovered major bugs"**
- Budget extra 4-6 hours this week to fix
- Push F02 start to Week 2
- Update tracking to reflect delay

**"Manager wants different priorities"**
- Get clarity on what takes precedence
- Update Master Registry priority column
- Adjust timeline if needed
- Document agreed-upon changes

**"I need more clarity on Mississippi requirements"**
- Schedule meeting with Product/PM in early March
- Start general planning for E06
- Build dependency list
- Protect May-June timeline for focused work

---

## Confidence Check

**On a scale of 1-10, how confident are you that you can:**
1. Finish F01 testing this week? _____
2. Build F02/F03/F04 by end of March? _____
3. Invest 10 hrs/week consistently? _____
4. Deliver Mississippi (E06/V16) on time? _____
5. Complete all 15 scripts by Q3? _____

**If any answer is <7:** Discuss with manager. Adjust plan accordingly.

---

## Final Thought

**You've got this.** The plan is aggressive but achievable. The key is:
1. **Protect your 10 hours/week** - This is your #1 priority
2. **Start with F01** - It's 90% done, build confidence
3. **Reuse ruthlessly** - Copy/paste from F01 whenever possible
4. **Communicate early** - Escalate blockers immediately
5. **Track weekly** - Visibility prevents surprises

By next Friday (Feb 7), you'll have F01 complete and momentum. By end of March, you'll have 5 scripts and 33% of Goal 1 done.

**One query at a time. One week at a time. You'll get there.**

---

## This Week's Mantra

**"Finish F01. Build momentum. Execute the plan."**

═══════════════════════════════════════════════════════════════════
