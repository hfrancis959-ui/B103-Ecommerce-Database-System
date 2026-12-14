# Library lending practice (learning only)

Run 01 once, then 02 as often as needed. File 03 contains optional negative tests. No destructive reset script is included. Do not run 01 repeatedly against an already populated schema.

Expected baseline: 3 members, 2 authors, 3 books, 3 loans, 2 open loans. `SHOW TABLES` lists four base tables plus one view. The temporary CRUD transaction leaves no temporary row (auto-increment gaps can remain). The index exists, but the optimizer may choose a table scan for a tiny dataset; do not claim a performance gain without evidence.

Relationships: authors to books, members to loans, and books to loans are each one-to-many. This example is deliberately small; copies_available is illustrative and is not automatically updated by loans. It is not a production lending system. Create your own e-commerce relationships, constraints, triggers and test data independently.
