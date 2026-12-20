# Database changes

How every change to a database's structure or data gets written, reviewed,
tested and applied. Read this before any ticket that touches the database.

Projects apply changes in one of two ways. **The rules are the same for
both**; only the last step (applying) differs.

| Way | Who applies a change | Example |
|---|---|---|
| **A. Migration tool** | A tool runs the scripts in order and records which have run | EF Core migrations, DbUp, Flyway |
| **B. By hand** | The Owner runs each script on the database | A React front end and a C# back end where changes are run as SQL scripts |

Examples below are for **SQL Server / Azure SQL** and **PostgreSQL**.

---

## The rules (both ways)

1. **Every change is a file in the repository,** in the same pull request as
   the code that needs it. Nobody changes a shared database with SQL that
   isn't in a file in the repository, not even a "quick fix".
2. **AI agents never run anything on a shared database** (development
   server, test, staging or production). They write the script and prove it
   on a throwaway database on their own machine. **The Owner applies it.**
3. **Scripts are numbered and run in order:** `0001-...`, `0002-...`. Once a
   script has run on a shared database it is **never edited**: fix it with a
   new script. Before that, correct it in place.
4. **The code works before and after the script runs.** The app and the
   database are never updated at exactly the same moment, so:
   - **Add before you remove.** Add a column as optional, fill it, then make
     it required in a later script.
   - **Rename in steps:** add the new name, copy the data, switch the code,
     drop the old name in a later release.
   - **Drop last,** only after no released code uses it.
5. **Each script checks before it acts and stops on any error.** It runs
   inside a transaction, refuses to run twice, and checks what it expects
   (for example "the column doesn't exist yet").
6. **Each script says how to undo it.** An undo script, or a sentence saying
   why there isn't one and what to restore from instead (for example "drops
   data: restore from the backup taken before running").
7. **Changes to data are scripts too.** An `UPDATE` or `DELETE` first runs as a
   `SELECT` with the same `WHERE`, and the script stops if the count isn't
   what was expected.
8. **The database guards the facts; the code guards the steps.**
   - In the database: required fields (`NOT NULL`), links between tables
     (foreign keys), no duplicates (unique), allowed values (check).
   - In the code: what a user may do and in what order ("an order can't be
     cancelled after it ships").
   - **No triggers** that start business work. Rules hidden in the database
     are hard to find and change. Use one only with the Owner's approval and a
     written reason.
9. **The app's login gets only what it needs.** It reads and writes data; it
   doesn't change tables. Changes are run with a separate login the Owner
   holds.
10. **Secrets stay out:** no connection string or password in the repository,
    a script, a ticket or a log.
11. **Big tables need care.** Adding an index or a required column to a large
    table can lock it. Say so in the pull request, and the Owner runs it at a
    quiet time.

---

## Writing a script

Name: `db/scripts/0007-add-customer-phone.sql` (the next free number and a
few words). If someone else's pull request takes your number first, renumber
yours before it's merged. The Reviewer checks.

Each script starts with three comment lines:
```sql
-- What: adds an optional phone number to customers.
-- Why: ticket #42.
-- Undo: 0007-add-customer-phone.undo.sql
```

**SQL Server / Azure SQL**
```sql
SET XACT_ABORT ON;   -- any error rolls everything back
BEGIN TRANSACTION;

IF EXISTS (SELECT 1 FROM dbo.schema_change_log WHERE script_number = 7)
    THROW 50000, 'Script 0007 has already been applied.', 1;

ALTER TABLE dbo.customer ADD phone nvarchar(30) NULL;

INSERT INTO dbo.schema_change_log (script_number, script_name, applied_by)
VALUES (7, '0007-add-customer-phone', SUSER_SNAME());

COMMIT;
```

**PostgreSQL**
```sql
BEGIN;

DO $$ BEGIN
    IF EXISTS (SELECT 1 FROM schema_change_log WHERE script_number = 7) THEN
        RAISE EXCEPTION 'Script 0007 has already been applied.';
    END IF;
END $$;

ALTER TABLE customer ADD COLUMN phone varchar(30) NULL;

INSERT INTO schema_change_log (script_number, script_name, applied_by)
VALUES (7, '0007-add-customer-phone', current_user);

COMMIT;
```

A few things can't run inside a transaction (PostgreSQL's
`CREATE INDEX CONCURRENTLY`, for example). Put each in a script of its own and
say so in its first comment.

---

## Testing a change (the Coder, before the pull request)

1. **Build a throwaway database from nothing:** run every script in order on
   an empty database on your own machine (SQL Server LocalDB or a container;
   PostgreSQL in a container).
2. Run your new script, then **run it again: it must refuse.**
3. Run the app's tests against that database.
4. Run the undo script, check the database is back as it was, and run the
   script once more.
5. In the pull request, fill in the database section of the template.

CI does step 1 on every pull request when the project has a database test
step, so a script that doesn't run on a fresh database fails the check.

---

## Applying a change

### A. With a migration tool
The tool records what has run in its own history table and runs the rest in
order. The Owner runs it for shared databases as part of a release (not on
merge), after the backup below. The rules above still apply: one change per
migration, add before remove, review the SQL it generates.

### B. By hand (the Owner)

**Once per database,** create the log of applied scripts:

SQL Server:
```sql
CREATE TABLE dbo.schema_change_log (
    script_number int           NOT NULL PRIMARY KEY,
    script_name   nvarchar(200) NOT NULL,
    applied_at    datetime2     NOT NULL DEFAULT SYSUTCDATETIME(),
    applied_by    nvarchar(128) NOT NULL
);
```
PostgreSQL:
```sql
CREATE TABLE schema_change_log (
    script_number int         PRIMARY KEY,
    script_name   text        NOT NULL,
    applied_at    timestamptz NOT NULL DEFAULT now(),
    applied_by    text        NOT NULL
);
```

**For each script, in number order:**
1. **Check what has run:** `SELECT * FROM schema_change_log ORDER BY script_number;`
   Run only the missing numbers, lowest first.
2. **Back up first.** SQL Server: a full backup, or on Azure SQL note the time
   for point-in-time restore. PostgreSQL: `pg_dump`, or your host's snapshot.
3. **Try it on a copy** of production (restored from that backup) when the
   change is large, touches data, or locks a big table.
4. **Run it, stopping on the first error:**
   - SQL Server: `sqlcmd -b -i 0007-add-customer-phone.sql` (plus your server
     and sign-in options), or open it in SSMS / Azure Data Studio and run it.
   - PostgreSQL: `psql -v ON_ERROR_STOP=1 -f 0007-add-customer-phone.sql`
     (plus your connection options).
5. **Check it:** the new row is in `schema_change_log`, and the app works.
6. **Record it** on the ticket: which database, when, and that it passed.

**Order with the code:** an "add" script runs **before** the code that uses it
is released. A "remove" script runs **after** no released code uses the
thing it removes.

---

## Starting this on a project that already exists

1. **Snapshot what's there today** as `0000-baseline.sql` (SQL Server:
   Generate Scripts in SSMS; PostgreSQL: `pg_dump --schema-only`). Don't run
   it on production: it records the starting point and builds test databases.
2. **Create `schema_change_log`** on each shared database, and add a row for
   `0000`.
3. **From then on, every change is a numbered script** under these rules.
4. Later, if the project moves to a migration tool, the numbered scripts make
   that move straightforward.

---

## In a pull request that changes the database

The pull request answers:
- What the script changes, and which ticket wants it.
- **Before or after** the code is released, and why.
- Tested on a fresh database: ran once, refused a second time, undo worked.
- Size and locking: does it touch a large table?
- Who runs it, and when (the Owner, at release).

The Reviewer checks every rule above, and that the code works both before and
after the script.
