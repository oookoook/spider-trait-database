# Schizomida and Scorpiones update

Run these Bash commands from the repository root against a UTF-8 database
with [order-tables.sql](../order-tables.sql) already applied. Replace `YOUR_USER`
and adjust the host and database if needed. `-p` prompts for the password.
Do not use `--force`: the client must stop on SQL errors.

```bash
cd db/sql/arachind-taxa
set -o pipefail
db=(mysql --default-character-set=utf8mb4 --batch -h localhost -u YOUR_USER -p spider_traits_db)
```

## 1. Audit only

```bash
"${db[@]}" < update-schizomida-scorpiones.sql > audit.tsv
less -S audit.tsv
```

The [audit](update-schizomida-scorpiones.sql) uses temporary tables that
disappear when `mysql` exits. It makes no permanent changes. Review the
tab-separated result sets (the client may omit empty ones):

- Duplicate name candidates across both orders, including names absent from
  the workbooks. `direct_ids` and `alias_ids` identify the matching taxa.
- Synonym matches, invalid taxa and metadata differences by Excel row.
- Workbook totals (394 Schizomida and 2,926 Scorpiones) and `to_insert` counts.
- All proposed additions, including two subspecies if missing.

## 2. Recheck and apply

Back up the database and pause taxonomy edits. If the data changed since
review, repeat the audit first. The following command recalculates the list
and **immediately inserts** missing names without another confirmation.

```bash
cat update-schizomida-scorpiones.sql apply-schizomida-scorpiones.sql \
  | "${db[@]}" > apply.tsv && tail -n 2 apply.tsv
```

`cat` feeds both files to one fresh connection so the [apply step](apply-schizomida-scorpiones.sql)
can use the temporary tables. Do not run it separately or pipe the historical
seed files into this command. Existing records and aliases are left unchanged.
Compare `inserted_taxa` with the sum of the reviewed `to_insert` counts.
Repeat step 1 to verify both `to_insert` counts are zero; previously reported
duplicates and metadata differences may remain.
