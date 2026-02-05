\# Reusable Query Components



\*\*Purpose:\*\* Copy-paste library of standardized query patterns



---



\## How to Use This Library



\*\*Components are NOT callable modules.\*\* They are documented code snippets you copy/paste into your queries.



\### Workflow:

1\. Open the component file (e.g., `W02\_grade\_band\_filter.sql`)

2\. Read the documentation header

3\. Copy the SQL code block

4\. Paste into your query's WHERE/SELECT clause

5\. Customize parameters as needed



\### Example:



\*\*Step 1:\*\* Open `/components/where-clauses/W03\_geography\_filter.sql`



\*\*Step 2:\*\* Copy this block:

```sql

-- Geography filters (case-normalized)

AND ($TARGET\_STATE IS NULL OR UPPER(jdata:Context.region::STRING) = UPPER($TARGET\_STATE))

AND ($TARGET\_DISTRICT IS NULL OR jdata:Context.clientId::STRING = $TARGET\_DISTRICT)

```



\*\*Step 3:\*\* Paste into your query



---



\## Component Types



\### WHERE Clause Components (`/where-clauses/`)

Standardized filtering patterns:

\- W01: Date range filtering

\- W02: Grade band filtering (elementary/middle/high)

\- W03: Geography filtering (state/district)

\- W04: Test validity filtering

\- W05: School list filtering

\- W06: Test characteristics filtering

\- W07: Student testing frequency

\- W08: School year alignment



\### SELECT Clause Components (`/select-clauses/`)

Standardized extraction patterns:

\- S01: Grade level calculation

\- S02: JSON context extraction

\- S03: JSON CATSCORES extraction

\- S04: Month placement logic

\- S05: Demographic joins

\- S06: Norm lookup joins



\### QA Validation Components (`/qa-validation/`)

Standardized quality checks:

\- Q01: Preflight - table exists

\- Q02: Preflight - date range validation

\- Q03: Preflight - JSON parsing

\- Q04: Checkpoint - row counts

\- Q05: QA - null rates

\- Q06: QA - anomaly detection



---



\## Component Status



\*\*Current:\*\* \[X]/20 components documented



See `/docs/tracking/2026\_Query\_Library\_Master\_Registry.md` for complete status.



---



\## Contributing New Components



\### When to Create a Component:

\- You've copied the same pattern 3+ times

\- The pattern is 10+ lines of complex logic

\- The pattern implements a common use case

\- The pattern enforces a quality standard



\### How to Create a Component:

1\. Copy the code from your working query

2\. Add documentation header (purpose, parameters, usage, examples)

3\. List which queries use this pattern

4\. Save to appropriate subfolder

5\. Update this README

6\. Commit to Git



\### Documentation Template:

```sql

/\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*

&nbsp;\* COMPONENT: \[Component Name] (\[ID])

&nbsp;\* 

&nbsp;\* PURPOSE: \[One-sentence description]

&nbsp;\* 

&nbsp;\* PARAMETERS:

&nbsp;\*   $PARAM1 - \[Description]

&nbsp;\*   $PARAM2 - \[Description]

&nbsp;\* 

&nbsp;\* USAGE: \[Where to paste this - WHERE clause, SELECT clause, etc.]

&nbsp;\* 

&nbsp;\* EXAMPLES:

&nbsp;\*   \[Show 1-2 usage examples]

&nbsp;\* 

&nbsp;\* USED BY:

&nbsp;\*   - F01: Multi-Product Test Extraction

&nbsp;\*   - E06: Mississippi State Reporting

&nbsp;\* 

&nbsp;\* VERSION: 1.0

&nbsp;\* CREATED: \[Date]

&nbsp;\* AUTHOR: Michael P. Dahlin

&nbsp;\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*/



-- \[SQL CODE BLOCK HERE]

```



---



\## Questions?



Contact: Michael P. Dahlin (mdahlin@renaissance.com)

