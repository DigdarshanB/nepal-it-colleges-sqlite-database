SQLite Database (High-normal-form) — Usage Notes

Files:
- nepal_it_colleges_5nf.db     (open in DB Browser for SQLite or DBeaver)
- schema_5nf.sql              (high-normal-form schema + view v_offerings)
- queries_5nf.sql             (ready-to-run insight queries)
- it_colleges_with_fees.csv   (source dataset used to build the DB)

How to use (DB Browser for SQLite):
1) Open DB Browser for SQLite.
2) File → Open Database → select nepal_it_colleges_5nf.db
3) Go to the "Execute SQL" tab.
4) Open queries_5nf.sql, copy a query, and run it.
   Tip: Query the view v_offerings to avoid writing JOINs.

Normalization notes (bulletproof rationale):
- Atomic lookup tables: ownership_type, program_category, affiliation, program, fee, duration.
- Location is normalized hierarchically: province → district → municipality → location.
- Independent relationships are separated: college_affiliation and college_location.
- Multivalued attributes are separated via offering_program (many-to-many).
- Analysts can still query a single view (v_offerings) without learning the underlying joins.
