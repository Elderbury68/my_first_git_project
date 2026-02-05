/*******************************************************************************
 * QUERY: F01 - Multi-Product Test Extraction
 * 
 * PURPOSE:
 *   General-purpose configurable extraction for any STAR product with flexible
 *   filtering by date, geography, grade, and test characteristics.
 * 
 * SUPPORTED PRODUCTS:
 *   - SR  = Star Reading
 *   - SRS = Star Reading Spanish
 *   - SM  = Star Math
 *   - SMS = Star Math Spanish
 *   - SEL = Star Early Literacy
 * 
 * AUTHOR: Michael P. Dahlin
 * CREATED: 2026-02-03
 * VERSION: 3.0
 * 
 * GOAL ALIGNMENT: Goal 1 (Solo Flight Certification)
 * STATUS: Testing (Draft)
 * 
 * DEPENDENCIES: None (foundation query)
 * 
 * OUTPUTS:
 *   - {TABLE_SUFFIX}_base_filtered   (Tier 2: Early row reduction)
 *   - {TABLE_SUFFIX}_json_extracted  (Tier 3: Parsed JSON)
 *   - {TABLE_SUFFIX}                 (Tier 5: Final typed extraction)
 * 
 * CHANGELOG:
 *   v3.0 (2026-02-04): Fixed case sensitivity, grade_band validation, NULL behavior
 *   v2.5 (2026-02-03): Removed MIN_NUM_ITEMS, clarified scope
 *   v2.4 (2026-02-03): Plain SQL + IDENTIFIER approach
 * 
 * USAGE EXAMPLES: See bottom of file
 *
 * IMPORTANT SCOPE NOTE:
 *   - This SQL script handles extraction and filtering only.
 *   - Downstream R/SAS processing will handle:
 *       • MIN_ITEMS filtering (typically >= 20 items for analytics)
 *       • District/school attribute joins
 *       • Norm table joins
 *       • Demographic enrichment
 ******************************************************************************/

-- ============================================================================ --
-- SECTION: Context
-- Purpose: Ensure temp tables land in the right DB/Schema
-- Inputs:  None
-- Outputs: Session context
-- ============================================================================ --
USE DATABASE DATALAKE;
USE SCHEMA MART_STAR;

-- ============================================================================ --
-- SECTION: Configuration (EDIT ONLY THIS SECTION)
-- Purpose: Single editing surface for all common use cases
-- Rule of thumb:
--   - Most runs: change PRODUCT, SOURCE_TABLE, date window, state/district/school/grade, MODE.
--   - Leave other settings alone unless a study/report explicitly requires them.
-- ============================================================================ --

-- ----------------------------------------------------------------------------
-- PRODUCT SELECTION (REQUIRED)
-- ----------------------------------------------------------------------------
SET PRODUCT = 'SR';
-- Options:
--   'SR'  = Star Reading
--   'SRS' = Star Reading Spanish
--   'SM'  = Star Math
--   'SMS' = Star Math Spanish
--   'SEL' = Star Early Literacy

SET SOURCE_TABLE = 'MART__SR_PLAN_INSTANCE';
-- Mapping:
--   SR  -> MART__SR_PLAN_INSTANCE
--   SRS -> MART__SRS_PLAN_INSTANCE
--   SM  -> MART__SM_PLAN_INSTANCE
--   SMS -> MART__SMS_PLAN_INSTANCE
--   SEL -> MART__SEL_PLAN_INSTANCE
--
-- NOTE:
--   PRODUCT and SOURCE_TABLE must align, or you may filter to zero rows
--   via AppsTag = 'apps_{product}'.

-- ----------------------------------------------------------------------------
-- EXECUTION MODE (RECOMMENDED WORKFLOW)
-- ----------------------------------------------------------------------------
SET MODE = 'sample';
-- Options:
--   'sample' = ~1% random sample for quick testing
--   'full'   = full dataset
--
-- Recommended workflow:
--   1) MODE='sample' to validate config and counts
--   2) MODE='full' for final extraction

-- ----------------------------------------------------------------------------
-- DATE RANGE FILTERS (launchdateutc)
-- ----------------------------------------------------------------------------
SET START_DATE = '2024-08-01';  -- inclusive (>=)
SET END_DATE   = '2025-08-01';  -- exclusive (<)
-- To disable a bound:
--   SET START_DATE = NULL;
--   SET END_DATE   = NULL;

-- ----------------------------------------------------------------------------
-- ALIGNMENT TO NATIONAL/MS PULLS
-- ----------------------------------------------------------------------------
SET REQUIRE_DISTRICT = TRUE;
-- TRUE  = exclude rpclientid IS NULL (common in national comparison pulls)
-- FALSE = allow rpclientid NULL (debug/pilot pulls)

-- ----------------------------------------------------------------------------
-- GEOGRAPHIC FILTERS (from JSON Context)
-- CRITICAL: State codes must be UPPERCASE ('WI' not 'wi')
-- ----------------------------------------------------------------------------
SET TARGET_STATE    = NULL;
-- Context.region (e.g., 'WI','CA','TX'); NULL = all states
-- NOTE: Must be uppercase to match data

SET TARGET_DISTRICT = NULL;
-- Context.clientId (string); NULL = all districts
-- NOTE: This is NOT rpclientid. You can require rpclientid and still filter by clientId.

-- ----------------------------------------------------------------------------
-- SCHOOL FILTERS (relational column context_schoolguid)
-- ----------------------------------------------------------------------------
SET TARGET_SCHOOL = NULL;
-- Single school GUID; NULL = all

SET SCHOOL_LIST   = NULL;
-- Comma-separated school GUIDs; NULL = not used
-- Override semantics:
--   If SCHOOL_LIST is NOT NULL, it OVERRIDES TARGET_SCHOOL.

-- ----------------------------------------------------------------------------
-- GRADE FILTERS
-- ----------------------------------------------------------------------------
-- grade_level is computed as (context_gradeid - 1014)
-- Typical grade_level range: -1..12 (PreK=-1, K=0, 1..12).
SET GRADE_BAND = NULL;
-- Options: 'elementary' (0–5), 'middle' (6–8), 'high' (9–12), NULL
-- NOTE: Invalid values will be rejected in preflight validation
-- Override semantics:
--   If GRADE_BAND is set, it OVERRIDES TARGET_GRADE_STR.

SET TARGET_GRADE_STR = '';
-- Optional single grade_level filter as STRING:
--   '-1','0','1',...,'12'
--   '' (empty string) = no grade filter

-- ----------------------------------------------------------------------------
-- TEST CHARACTERISTIC FILTERS (OPTIONAL; USE SPARINGLY)
-- ----------------------------------------------------------------------------
SET CULTURE = 'en-us';
-- context_culture filter; NULL = all cultures
-- Examples: 'en-us','es-mx'

SET TEST_TYPE_STR = '';
-- Optional test type filter as STRING:
--   '0' = screening
--   '1' = progress monitoring
--   ''  = all test types (recommended default)
-- NULL BEHAVIOR: If set to '0' or '1', rows with NULL context_testtype are EXCLUDED.

SET TEST_STATUS_STR = '33';
-- Optional Context.testStatus filter as STRING:
--   '33' = normal completion (recommended)
--   ''   = all statuses (debug only)
-- NULL BEHAVIOR: If set to '33', rows with NULL testStatus are EXCLUDED.

SET NUM_ITEMS_EXACT_STR = '';
-- Optional exact-length filter as STRING (rarely required):
--   '34' (typical SR/SM full), '27' (typical SEL full), '25' abbreviated
--   '' = do not restrict by exact length (recommended)
-- NULL BEHAVIOR: If set to a number, rows with NULL gradingresult_numitems are EXCLUDED.

-- ----------------------------------------------------------------------------
-- TABLE NAME DERIVATION (usually do not edit)
-- ----------------------------------------------------------------------------
SET TABLE_SUFFIX = (
  SELECT
    LOWER($PRODUCT) ||
    CASE WHEN $TARGET_STATE IS NOT NULL THEN '_' || LOWER($TARGET_STATE) ELSE '' END ||
    CASE WHEN $TARGET_DISTRICT IS NOT NULL THEN '_dist' || $TARGET_DISTRICT ELSE '' END ||
    CASE WHEN $SCHOOL_LIST IS NOT NULL THEN '_multi'
         WHEN $TARGET_SCHOOL IS NOT NULL THEN '_school'
         ELSE '' END ||
    CASE WHEN $GRADE_BAND IS NOT NULL THEN '_' || LOWER($GRADE_BAND)
         WHEN NULLIF($TARGET_GRADE_STR,'') IS NOT NULL THEN '_g' || $TARGET_GRADE_STR
         ELSE '' END ||
    '_testTable'
);

-- Intermediate table names (no subqueries; reliable across clients)
SET T_BASE = $TABLE_SUFFIX || '_base_filtered';
SET T_JSON = $TABLE_SUFFIX || '_json_extracted';

-- ============================================================================ --
-- SECTION: Configuration Validation
-- Purpose: Fail fast on invalid config before processing data
-- ============================================================================ --

-- VALIDATION 1: PRODUCT and SOURCE_TABLE alignment
SELECT 
  CASE 
    WHEN $PRODUCT IS NULL THEN '❌ CONFIG ERROR: PRODUCT cannot be NULL'
    WHEN $SOURCE_TABLE IS NULL THEN '❌ CONFIG ERROR: SOURCE_TABLE cannot be NULL'
    WHEN $PRODUCT = 'SR' AND $SOURCE_TABLE != 'MART__SR_PLAN_INSTANCE' 
      THEN '❌ CONFIG ERROR: PRODUCT=SR requires SOURCE_TABLE=MART__SR_PLAN_INSTANCE'
    WHEN $PRODUCT = 'SRS' AND $SOURCE_TABLE != 'MART__SRS_PLAN_INSTANCE' 
      THEN '❌ CONFIG ERROR: PRODUCT=SRS requires SOURCE_TABLE=MART__SRS_PLAN_INSTANCE'
    WHEN $PRODUCT = 'SM' AND $SOURCE_TABLE != 'MART__SM_PLAN_INSTANCE' 
      THEN '❌ CONFIG ERROR: PRODUCT=SM requires SOURCE_TABLE=MART__SM_PLAN_INSTANCE'
    WHEN $PRODUCT = 'SMS' AND $SOURCE_TABLE != 'MART__SMS_PLAN_INSTANCE' 
      THEN '❌ CONFIG ERROR: PRODUCT=SMS requires SOURCE_TABLE=MART__SMS_PLAN_INSTANCE'
    WHEN $PRODUCT = 'SEL' AND $SOURCE_TABLE != 'MART__SEL_PLAN_INSTANCE' 
      THEN '❌ CONFIG ERROR: PRODUCT=SEL requires SOURCE_TABLE=MART__SEL_PLAN_INSTANCE'
    WHEN $PRODUCT NOT IN ('SR','SRS','SM','SMS','SEL')
      THEN '❌ CONFIG ERROR: PRODUCT must be SR, SRS, SM, SMS, or SEL'
    ELSE '✓ PRODUCT/SOURCE_TABLE alignment valid'
  END AS validation_result;

-- VALIDATION 2: GRADE_BAND if set must be valid
SELECT 
  CASE 
    WHEN $GRADE_BAND IS NOT NULL 
         AND $GRADE_BAND NOT IN ('elementary','middle','high')
    THEN '❌ CONFIG ERROR: GRADE_BAND must be elementary, middle, high, or NULL (not: ' || $GRADE_BAND || ')'
    ELSE '✓ GRADE_BAND valid'
  END AS validation_result;

-- VALIDATION 3: TARGET_STATE case warning
SELECT 
  CASE 
    WHEN $TARGET_STATE IS NOT NULL 
         AND $TARGET_STATE != UPPER($TARGET_STATE)
    THEN '⚠️ WARNING: TARGET_STATE should be uppercase. You set: ' || $TARGET_STATE || 
         '. Did you mean: ' || UPPER($TARGET_STATE) || '?'
    ELSE '✓ TARGET_STATE format valid'
  END AS validation_result
WHERE $TARGET_STATE IS NOT NULL;

-- VALIDATION 4: SCHOOL_LIST format check
SELECT 
  CASE 
    WHEN $SCHOOL_LIST IS NOT NULL 
         AND $SCHOOL_LIST LIKE '%  %'
    THEN '⚠️ WARNING: SCHOOL_LIST contains double spaces - may cause match failures'
    WHEN $SCHOOL_LIST IS NOT NULL 
         AND (LENGTH($SCHOOL_LIST) - LENGTH(REPLACE($SCHOOL_LIST, ',', '')) + 1) > 100
    THEN '⚠️ WARNING: SCHOOL_LIST has ' || 
         (LENGTH($SCHOOL_LIST) - LENGTH(REPLACE($SCHOOL_LIST, ',', '')) + 1) || 
         ' schools. Consider filtering differently for performance.'
    ELSE '✓ SCHOOL_LIST format OK'
  END AS validation_result
WHERE $SCHOOL_LIST IS NOT NULL;

-- ============================================================================ --
-- SECTION: Run Banner (self-describing run)
-- ============================================================================ --
SELECT
  '================================================================================' AS banner,
  'PIPELINE START: STAR Test Data Extraction (Multi-Product)' AS step,
  'Product: ' || $PRODUCT AS c1,
  'Source: ' || $SOURCE_TABLE AS c2,
  'Mode: ' || $MODE AS c3,
  'Date Range: ' || COALESCE($START_DATE,'ALL') || ' to ' || COALESCE($END_DATE,'ALL') AS c4,
  'State (Context.region): ' || COALESCE($TARGET_STATE,'ALL') AS c5,
  'District (Context.clientId): ' || COALESCE($TARGET_DISTRICT,'ALL') AS c6,
  'Require rpclientid: ' || IFF($REQUIRE_DISTRICT,'TRUE','FALSE') AS c7,
  'School filter: ' || CASE
      WHEN $SCHOOL_LIST IS NOT NULL THEN 'SCHOOL_LIST (' || (LENGTH($SCHOOL_LIST) - LENGTH(REPLACE($SCHOOL_LIST, ',', '')) + 1) || ')'
      WHEN $TARGET_SCHOOL IS NOT NULL THEN 'TARGET_SCHOOL (single)'
      ELSE 'ALL'
    END AS c8,
  'Grade filter: ' || COALESCE($GRADE_BAND, IFF(NULLIF($TARGET_GRADE_STR,'') IS NULL,'ALL',$TARGET_GRADE_STR)) AS c9,
  'TEST_TYPE: ' || IFF(NULLIF($TEST_TYPE_STR,'') IS NULL,'ALL',$TEST_TYPE_STR) AS c10,
  'TEST_STATUS: ' || IFF(NULLIF($TEST_STATUS_STR,'') IS NULL,'ALL',$TEST_STATUS_STR) AS c11,
  'NUM_ITEMS_EXACT: ' || IFF(NULLIF($NUM_ITEMS_EXACT_STR,'') IS NULL,'OFF',$NUM_ITEMS_EXACT_STR) AS c12,
  'Outputs: final=' || $TABLE_SUFFIX || ', base=' || $T_BASE || ', json=' || $T_JSON AS c13,
  '================================================================================' AS footer;

-- ============================================================================ --
-- SECTION: Preflight Checks (cheap)
-- ============================================================================ --

-- PREFLIGHT 1: table readable & non-empty (bounded)
SELECT
  'PREFLIGHT 1: Source table readable & non-empty (bounded)' AS check_name,
  IFF(EXISTS (SELECT 1 FROM IDENTIFIER($SOURCE_TABLE) LIMIT 1),
      '✓ PASSED',
      '❌ FAILED') AS status;

-- PREFLIGHT 2: date range has some rows (bounded)
SELECT
  'PREFLIGHT 2: Date range has rows (bounded to 10k)' AS check_name,
  COUNT(*) AS rows_in_sample_window,
  CASE
    WHEN $START_DATE IS NULL AND $END_DATE IS NULL THEN '⚪ SKIPPED (no date filter)'
    WHEN COUNT(*) = 0 THEN '⚠️ WARNING (no rows found in first 10k meeting date bounds)'
    ELSE '✓ PASSED'
  END AS status
FROM (
  SELECT 1
  FROM IDENTIFIER($SOURCE_TABLE)
  WHERE ($START_DATE IS NULL OR launchdateutc >= TO_TIMESTAMP($START_DATE))
    AND ($END_DATE   IS NULL OR launchdateutc <  TO_TIMESTAMP($END_DATE))
  LIMIT 10000
);

-- PREFLIGHT 3: JSON parses & key presence (bounded)
WITH s AS (
  SELECT TRY_PARSE_JSON(json_data) AS j
  FROM IDENTIFIER($SOURCE_TABLE)
  WHERE json_data IS NOT NULL
    AND ($START_DATE IS NULL OR launchdateutc >= TO_TIMESTAMP($START_DATE))
    AND ($END_DATE   IS NULL OR launchdateutc <  TO_TIMESTAMP($END_DATE))
  LIMIT 1000
),
agg AS (
  SELECT
    COUNT(*) AS total,
    COUNT_IF(j IS NOT NULL) AS parsed_ok,
    COUNT_IF(j:Context IS NOT NULL) AS has_context,
    COUNT_IF(j:GradingResult IS NOT NULL) AS has_grading
  FROM s
)
SELECT
  'PREFLIGHT 3: JSON parse & keys (bounded to 1k)' AS check_name,
  total,
  parsed_ok,
  has_context,
  has_grading,
  ROUND(100.0 * parsed_ok / NULLIF(total,0), 1) AS pct_parsed_ok,
  ROUND(100.0 * has_context / NULLIF(total,0), 1) AS pct_has_context,
  CASE
    WHEN total = 0 THEN '⚠️ WARNING (no JSON rows in sample)'
    WHEN (100.0 * parsed_ok / NULLIF(total,0)) < 90 THEN '⚠️ WARNING (<90% parse)'
    WHEN (100.0 * has_context / NULLIF(total,0)) < 90 THEN '⚠️ WARNING (<90% have Context)'
    ELSE '✓ PASSED'
  END AS status
FROM agg;

-- ============================================================================ --
-- SECTION: Tier 2 Base Filtering (Checkpoint 1)
-- Purpose: Early row reduction using cheap relational filters + config semantics
-- Output:  TEMP TABLE IDENTIFIER($T_BASE)
-- ============================================================================ --

CREATE OR REPLACE TEMP TABLE IDENTIFIER($T_BASE) AS
SELECT
  id, json_data, AppsTag, AssigneeId, CompletedDateUtc,
  context_bpname, context_culture, context_gradeid, context_schoolguid,
  context_startscore, context_testtype, extendedproperties_adjraschsem,
  EXTENDEDPROPERTIES_CATSCORES, extendedproperties_gp, extendedproperties_sssem,
  gradingresult_nativescore, gradingresult_normalizedscore,
  gradingresult_numcorrect, gradingresult_numitems, gradingresult_scoreadjustment,
  groupid, launchdateutc, ownerid, plantype, rpclientid, schoolyearid, state_name,
  launchdateutc AS launch_ts,
  CompletedDateUtc AS completed_ts
FROM IDENTIFIER($SOURCE_TABLE)
WHERE 1=1
  -- core "real test attempt" constraints
  AND LOWER(plantype) = 'activity'
  AND LOWER(state_name) = 'completed'
  AND LOWER(AppsTag) = ('apps_' || LOWER($PRODUCT))
  AND gradingresult_nativescore IS NOT NULL

  -- alignment toggle
  AND (NOT $REQUIRE_DISTRICT OR rpclientid IS NOT NULL)

  -- date window
  AND ($START_DATE IS NULL OR launchdateutc >= TO_TIMESTAMP($START_DATE))
  AND ($END_DATE   IS NULL OR launchdateutc <  TO_TIMESTAMP($END_DATE))

  -- test characteristic filters with explicit NULL handling
  -- TEST_TYPE_STR filter: 
  --   '' = include all rows (including NULL testtype)
  --   '0','1' = include only matching values AND EXCLUDE NULL testtype
  AND (
    NULLIF($TEST_TYPE_STR, '') IS NULL  -- No filter
    OR (
      context_testtype IS NOT NULL 
      AND TRY_TO_NUMBER(context_testtype) = TRY_TO_NUMBER(NULLIF($TEST_TYPE_STR, ''))
    )
  )
  
  -- NUM_ITEMS_EXACT_STR filter:
  --   '' = include all rows (including NULL numitems)
  --   '34','27', etc = include only exact match AND EXCLUDE NULL numitems
  AND (
    NULLIF($NUM_ITEMS_EXACT_STR, '') IS NULL  -- No filter
    OR (
      gradingresult_numitems IS NOT NULL
      AND TRY_TO_NUMBER(gradingresult_numitems) = TRY_TO_NUMBER(NULLIF($NUM_ITEMS_EXACT_STR, ''))
    )
  )
  
  AND ($CULTURE IS NULL OR LOWER(context_culture) = LOWER($CULTURE))

  -- JSON-based testStatus filter with explicit NULL handling
  -- TEST_STATUS_STR filter:
  --   '' = include all rows (including NULL testStatus)
  --   '33' = include only matching values AND EXCLUDE NULL testStatus
  AND (
    NULLIF($TEST_STATUS_STR, '') IS NULL  -- No filter
    OR (
      TRY_PARSE_JSON(json_data):Context.testStatus IS NOT NULL
      AND TRY_PARSE_JSON(json_data):Context.testStatus::NUMBER = TRY_TO_NUMBER(NULLIF($TEST_STATUS_STR, ''))
    )
  )

  -- grade override semantics:
  -- If GRADE_BAND is set, ignore TARGET_GRADE_STR.
  -- Invalid GRADE_BAND values are rejected (ELSE FALSE prevents silent failures)
  AND (
        ($GRADE_BAND IS NOT NULL AND
          CASE $GRADE_BAND
            WHEN 'elementary' THEN (context_gradeid - 1014) BETWEEN 0 AND 5
            WHEN 'middle'     THEN (context_gradeid - 1014) BETWEEN 6 AND 8
            WHEN 'high'       THEN (context_gradeid - 1014) BETWEEN 9 AND 12
            ELSE FALSE  -- Reject invalid GRADE_BAND values
          END
        )
        OR
        ($GRADE_BAND IS NULL AND (
          NULLIF($TARGET_GRADE_STR,'') IS NULL
          OR (context_gradeid - 1014) = TRY_TO_NUMBER(NULLIF($TARGET_GRADE_STR,''))
        ))
      )

  -- school override semantics:
  -- If SCHOOL_LIST is set, ignore TARGET_SCHOOL.
  AND (
        ($SCHOOL_LIST IS NOT NULL AND context_schoolguid IN (
          SELECT TRIM(VALUE) FROM TABLE(SPLIT_TO_TABLE($SCHOOL_LIST, ','))
        ))
        OR
        ($SCHOOL_LIST IS NULL AND ($TARGET_SCHOOL IS NULL OR context_schoolguid = $TARGET_SCHOOL))
      )

  -- sample mode
  AND ($MODE = 'full' OR UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) < 0.01)
;

-- Tier 2 checkpoint metrics
SELECT
  'CHECKPOINT 1: Base filtering complete' AS checkpoint,
  COUNT(*) AS rowcount_base_filtered,
  COUNT(DISTINCT AssigneeId) AS unique_students,
  COUNT(DISTINCT context_schoolguid) AS unique_schools,
  COUNT(DISTINCT (context_gradeid - 1014)) AS unique_grades,
  COUNT_IF(rpclientid IS NULL) AS null_rpclientid_rows
FROM IDENTIFIER($T_BASE);

-- Optional fail-fast message (manual stop if needed)
SELECT
  CASE
    WHEN COUNT(*) = 0 THEN '❌ PIPELINE FAILED: 0 rows after base filtering (check config).'
    ELSE '✓ Base filtering OK: ' || COUNT(*) || ' rows'
  END AS validation_result
FROM IDENTIFIER($T_BASE);

-- ============================================================================ --
-- SECTION: Tier 3 JSON Extraction (Checkpoint 2)
-- Purpose: Parse JSON once; select needed keys; apply JSON-based geo filters
-- Output:  TEMP TABLE IDENTIFIER($T_JSON) with rn for dedupe
-- ============================================================================ --

CREATE OR REPLACE TEMP TABLE IDENTIFIER($T_JSON) AS
WITH json_parsed AS (
  SELECT
    id,
    TRY_PARSE_JSON(json_data) AS jdata,
    AppsTag, AssigneeId, completed_ts, context_bpname, context_culture,
    context_gradeid, context_schoolguid, context_startscore, context_testtype,
    extendedproperties_adjraschsem,
    TRY_PARSE_JSON(EXTENDEDPROPERTIES_CATSCORES) AS catscores,
    extendedproperties_gp, extendedproperties_sssem,
    gradingresult_nativescore, gradingresult_normalizedscore,
    gradingresult_numcorrect, gradingresult_numitems, gradingresult_scoreadjustment,
    groupid, launch_ts, ownerid, plantype, rpclientid, schoolyearid, state_name
  FROM IDENTIFIER($T_BASE)
  WHERE json_data IS NOT NULL
)
SELECT
  id AS activityId,
  jdata:ActivityTag::STRING AS activityTag,
  AppsTag,
  AssigneeId,
  completed_ts AS completedDateUTC,

  -- Context keys
  jdata:Context.agePlacement::STRING AS context_agePlacement,
  jdata:Context.bpId::STRING AS context_bpId,
  context_bpname,
  jdata:Context.bpVer::STRING AS context_bpVer,
  jdata:Context.brancherVer::STRING AS context_brancherVer,
  jdata:Context.calibItems::STRING AS context_calibItems,
  context_culture,
  jdata:Context.diagModeOn::STRING AS context_diagModeOn,
  jdata:Context.GP::STRING AS context_GP,
  jdata:Context.GPv2::STRING AS context_GPv2,
  context_gradeid,
  (context_gradeid - 1014) AS grade_level,
  jdata:Context.inputType::STRING AS context_inputType,
  jdata:Context.instLevel::STRING AS context_instLevel,
  jdata:Context.normCountryCode::STRING AS context_normCountryCode,
  jdata:Context.osInfo::STRING AS osInfo,
  jdata:Context.pseuGrd::STRING AS context_pseuGrd,
  jdata:Context.resDur::STRING AS context_resDur,
  jdata:Context.resumeCount::STRING AS context_resumeCount,
  context_schoolguid,
  jdata:Context.scorerVer::STRING AS context_scorerVer,
  jdata:Context.showDemoVid::STRING AS context_showDemoVid,
  jdata:Context.showTraining::STRING AS context_showTraining,
  jdata:Context.stAge::STRING AS context_studentAge,
  context_startscore,
  jdata:Context.testStatus::STRING AS context_testStatus,
  context_testtype,
  jdata:Context.ttlDur::STRING AS context_ttlDur,
  jdata:Context.useAudio::STRING AS context_useAudio,
  jdata:Context.useExtTime::STRING AS context_useExtTime,
  jdata:Context.watermark::STRING AS context_watermark,

  -- Geo keys from JSON (case-normalized for matching)
  UPPER(jdata:Context.region::STRING) AS context_state,
  jdata:Context.clientId::STRING AS context_district,
  jdata:Context.country::STRING AS context_country,

  -- CATSCORES (parsed once)
  extendedproperties_adjraschsem,
  catscores:Total.AbilityEstimate::STRING AS UnadjustedRasch,
  catscores:Total.SEM::STRING AS UnadjustedRaschSEM,
  catscores:Total.Fit::STRING AS TotalFit,
  catscores:Total.TotalElapsedTime::STRING AS TotalElapsedTime,

  -- Raw scoring fields
  extendedproperties_gp,
  extendedproperties_sssem,
  gradingresult_nativescore,
  gradingresult_normalizedscore,
  gradingresult_numcorrect,
  gradingresult_numitems,
  gradingresult_scoreadjustment,
  jdata:GradingResult.ExtendedProperties.uncappedAbilityEst::STRING AS uncappedAbilityEst,

  groupid,
  launch_ts AS launchdateutc,
  ownerid, plantype, rpclientid, schoolyearid, state_name,

  ROW_NUMBER() OVER (PARTITION BY id ORDER BY completed_ts DESC) AS rn
FROM json_parsed
WHERE 1=1
  AND jdata IS NOT NULL
  -- Geography filters (case-normalized)
  AND ($TARGET_STATE IS NULL OR UPPER(jdata:Context.region::STRING) = UPPER($TARGET_STATE))
  AND ($TARGET_DISTRICT IS NULL OR jdata:Context.clientId::STRING = $TARGET_DISTRICT)
;

SELECT
  'CHECKPOINT 2: JSON extraction complete' AS checkpoint,
  COUNT(*) AS rowcount_json_extracted,
  SUM(IFF(rn > 1, 1, 0)) AS duplicates_found,
  COUNT(DISTINCT context_state) AS unique_states,
  COUNT(DISTINCT context_district) AS unique_districts
FROM IDENTIFIER($T_JSON);

-- ============================================================================ --
-- SECTION: Tier 4 Data Quality Validation
-- Purpose: Null rates + basic anomalies (rn=1)
-- ============================================================================ --

WITH null_checks AS (
  SELECT
    COUNT(*) AS total_rows,
    SUM(IFF(UnadjustedRasch IS NULL, 1, 0)) AS missing_rasch,
    SUM(IFF(context_GP IS NULL, 1, 0)) AS missing_gp,
    SUM(IFF(context_studentAge IS NULL, 1, 0)) AS missing_age,
    SUM(IFF(TotalElapsedTime IS NULL, 1, 0)) AS missing_time
  FROM IDENTIFIER($T_JSON)
  WHERE rn = 1
)
SELECT
  'QA_CHECK_NULL_VALUES' AS check_name,
  total_rows,
  missing_rasch || ' (' || ROUND(100.0 * missing_rasch / NULLIF(total_rows,0), 1) || '%)' AS missing_rasch_pct,
  missing_gp    || ' (' || ROUND(100.0 * missing_gp    / NULLIF(total_rows,0), 1) || '%)' AS missing_gp_pct,
  missing_age   || ' (' || ROUND(100.0 * missing_age   / NULLIF(total_rows,0), 1) || '%)' AS missing_age_pct,
  missing_time  || ' (' || ROUND(100.0 * missing_time  / NULLIF(total_rows,0), 1) || '%)' AS missing_time_pct
FROM null_checks;

WITH anomaly_checks AS (
  SELECT
    COUNT(*) AS total_rows,
    SUM(IFF(TRY_TO_NUMBER(gradingresult_numcorrect) > TRY_TO_NUMBER(gradingresult_numitems), 1, 0)) AS impossible_scores,
    SUM(IFF(TRY_TO_NUMBER(gradingresult_numcorrect) < 0, 1, 0)) AS negative_scores,
    SUM(IFF(TRY_TO_NUMBER(TotalElapsedTime) < 0, 1, 0)) AS negative_time
  FROM IDENTIFIER($T_JSON)
  WHERE rn = 1
)
SELECT
  'QA_CHECK_ANOMALIES' AS check_name,
  impossible_scores,
  negative_scores,
  negative_time,
  CASE
    WHEN (impossible_scores + negative_scores + negative_time) = 0 THEN '✓ No anomalies detected'
    ELSE '⚠️ Anomalies found - investigate'
  END AS status
FROM anomaly_checks;

-- ============================================================================ --
-- SECTION: Tier 5 Final Output Table Creation
-- Purpose: Create final TEMP table with typed numeric fields (rn=1)
-- Output:  TEMP TABLE IDENTIFIER($TABLE_SUFFIX)
-- Note:    MIN_ITEMS filtering should be applied in downstream R/SAS processing
-- ============================================================================ --

CREATE OR REPLACE TEMP TABLE IDENTIFIER($TABLE_SUFFIX) AS
SELECT
  activityId, activityTag, AppsTag, AssigneeId, completedDateUTC,
  context_agePlacement, context_bpId, context_bpname, context_bpVer,
  context_brancherVer, context_calibItems, context_culture, context_diagModeOn,
  context_GP, context_GPv2, context_gradeid, grade_level,
  context_inputType, context_instLevel, context_normCountryCode, osInfo,
  context_pseuGrd, context_resDur, context_resumeCount, context_schoolguid,
  context_scorerVer, context_showDemoVid, context_showTraining, context_studentAge,
  context_startscore, context_testStatus, context_testtype, context_ttlDur,
  context_useAudio, context_useExtTime, context_watermark,
  context_state, context_district, context_country,

  extendedproperties_adjraschsem,
  TRY_CAST(UnadjustedRasch AS NUMBER(10,6))    AS UnadjustedRasch,
  TRY_CAST(UnadjustedRaschSEM AS NUMBER(10,6)) AS UnadjustedRaschSEM,
  TRY_CAST(TotalFit AS NUMBER(10,6))           AS TotalFit,
  TRY_CAST(TotalElapsedTime AS INTEGER)        AS TotalElapsedTime,

  extendedproperties_gp, extendedproperties_sssem,
  TRY_CAST(gradingresult_nativescore AS NUMBER(10,6))       AS gradingresult_nativescore,
  TRY_CAST(gradingresult_normalizedscore AS NUMBER(10,6))   AS gradingresult_normalizedscore,
  TRY_CAST(gradingresult_numcorrect AS INTEGER)             AS gradingresult_numcorrect,
  TRY_CAST(gradingresult_numitems AS INTEGER)               AS gradingresult_numitems,
  TRY_CAST(gradingresult_scoreadjustment AS NUMBER(10,6))   AS gradingresult_scoreadjustment,
  TRY_CAST(uncappedAbilityEst AS NUMBER(10,6))              AS uncappedAbilityEst,

  groupid, launchdateutc, ownerid, plantype, rpclientid, schoolyearid, state_name
FROM IDENTIFIER($T_JSON)
WHERE rn = 1
;

-- Final metrics
SELECT
  'FINAL_METRICS' AS label,
  COUNT(*) AS final_rowcount,
  COUNT(DISTINCT AssigneeId) AS unique_students,
  COUNT(DISTINCT context_schoolguid) AS unique_schools,
  COUNT(DISTINCT grade_level) AS unique_grades,
  COUNT(DISTINCT context_state) AS unique_states,
  COUNT(DISTINCT context_district) AS unique_districts,
  MIN(completedDateUTC) || ' to ' || MAX(completedDateUTC) AS completed_date_range
FROM IDENTIFIER($TABLE_SUFFIX);

-- Grade distribution
SELECT
  grade_level,
  COUNT(*) AS test_count,
  COUNT(DISTINCT AssigneeId) AS student_count
FROM IDENTIFIER($TABLE_SUFFIX)
WHERE grade_level IS NOT NULL
GROUP BY grade_level
ORDER BY grade_level;

-- Top states distribution (if not state-filtered)
SELECT
  context_state,
  COUNT(*) AS test_count,
  COUNT(DISTINCT context_schoolguid) AS school_count,
  COUNT(DISTINCT context_district) AS district_count
FROM IDENTIFIER($TABLE_SUFFIX)
WHERE context_state IS NOT NULL
GROUP BY context_state
ORDER BY test_count DESC
LIMIT 10;

SELECT
  '================================================================================' AS banner,
  'PIPELINE COMPLETE: STAR Test Data Extraction (Multi-Product)' AS result,
  'Final TEMP table: ' || $TABLE_SUFFIX AS output1,
  'Intermediate TEMP tables: ' || $T_BASE || ', ' || $T_JSON AS output2,
  'Mode: ' || $MODE AS mode,
  'NEXT STEP: Apply MIN_ITEMS filter (typically >= 20) in R/SAS processing' AS reminder,
  '================================================================================' AS footer;

-- ============================================================================ --
-- SECTION: Configuration Examples (copy/paste into Configuration section)
-- ============================================================================ --
/*
-- EXAMPLE 1: National SR full-year
SET PRODUCT='SR';
SET SOURCE_TABLE='MART__SR_PLAN_INSTANCE';
SET START_DATE='2024-08-01';
SET END_DATE='2025-08-01';
SET MODE='full';

-- EXAMPLE 2: SR Wisconsin grade 6
SET TARGET_STATE='WI';
SET GRADE_BAND=NULL;
SET TARGET_GRADE_STR='6';
SET MODE='full';

-- EXAMPLE 3: SMS California elementary
SET PRODUCT='SMS';
SET SOURCE_TABLE='MART__SMS_PLAN_INSTANCE';
SET TARGET_STATE='CA';
SET GRADE_BAND='elementary';
SET TARGET_GRADE_STR='';
SET MODE='full';

-- EXAMPLE 4: Multi-school cohort
SET SCHOOL_LIST='guid1,guid2,guid3';
SET TARGET_SCHOOL=NULL;
SET MODE='full';

-- EXAMPLE 5: Screening-only
SET TEST_TYPE_STR='0';
SET MODE='full';

-- EXAMPLE 6: Exact length only (only when required)
SET NUM_ITEMS_EXACT_STR='34';

-- EXAMPLE 7: Debug-only (allow rpclientid missing)
SET REQUIRE_DISTRICT=FALSE;
*/