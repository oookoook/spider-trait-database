# Schizomida and Scorpiones update

**This is no longer insert-only.** The two workbooks are authoritative for
unambiguous species and subspecies, subject to the exceptions below. Apply updates records in place,
inserts eligible additions and adds unambiguous Schizomida junior synonyms.
It never deletes records, changes IDs, moves data or replaces existing aliases.
Names absent from the workbooks are not removed.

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
tab-separated result sets (the client may omit empty ones). Start with the
**`protected_id` report** near the end. To extract it from the batch output:

```bash
awk -F '\t' '$1=="order" {show=($2=="protected_id")} show' audit.tsv > linked-review.tsv
less -S linked-review.tsv
```

`data_records` counts all rows directly referencing this ID via `data.taxonomy_id`,
regardless of dataset status. A protected ID can appear for several reasons;
do not sum repeated counts. `stored_name` is the linked taxon, `flagged_name`
the name under review. Check `decision`: `genus_transfer` permits a linked
rename and `family_transfer` changes only the family. A unique direct match
can still receive a new junior synonym.
The focused report lists concerns only, not every linked taxon.

### Other results

- Duplicate name candidates across both orders, including names absent from
  the workbooks. `direct_ids` and `alias_ids` identify the matching taxa.
- `alias_only_name`: no direct match, only a synonym. Check `year_conflict = 1`
  first: the workbook and the synonym's target have different publication
  years. `NULL` means a year is missing. Only a verified variant can be renamed.
- Synonym matches (including aliases of directly matched names), invalid taxa
  and metadata differences by Excel row. Check `data_records` on each target.
- `candidate_name`: possible matches with reasons below. Read `decision`:
  `held` requires manual review, `protected` is linked, `rename` is scheduled,
  and `insert` creates a separate species for an approved historical combination.
- `decision` / `taxonomy_id`: exact before/after list of proposed updates and
  renames. `genus_transfer` counts toward `to_rename`, `family_transfer` toward `to_update`.
- `junior_name`: proposed synonym additions and conflicts (see below).
- `held_name`: one row for each workbook name excluded from the plan.
  `review_candidate` refers to the `candidate_name` details above.
  `multiple_matches` means several IDs match one name; `competing_claims`
  means multiple workbook rows claim the same ID. `redirected` shows the
  existing `valid_id` and does not reactivate the taxon.
- Summary per order: `unchanged + protected + held + to_update + to_rename + to_insert` equals
  `workbook_names` (394 Schizomida and 2,925 Scorpiones). Excel row 2767
  (*Paruroctonus bantai bantai*) is excluded in favor of *Paruroctonus bantai*.
  The separate *P. bantai saratoga* entry remains in scope.
  `protected` counts uniquely resolved linked rows except approved transfers. Ambiguous
  matches remain `held` even if one or more candidate IDs are linked.
- Only the `to_insert` rows appear in the final list. Check these before applying.

| Hold reason | What to verify within the same order |
| --- | --- |
| `similar_spelling` | One letter added, removed, substituted or swapped with its neighbor in a stored name or alias. Species are compared within a genus; subspecies within a species. |
| `existing_trinomial` | A proposed binomial is already the first two words of a longer name. Check for a misparsed subspecies. |
| `possible_genus_change` | Same species epithet and publication year under another genus. |
| `possible_old_combination` | An alias with that epithet under another genus points back to the proposed genus, but the target year differs or is unknown. |
| `family_conflict` | A valid record in this genus uses another family. All conflicting IDs are listed. |
| `missing_genus` | No valid genus-level record exists. The import does not create higher ranks. |
| `known_variant` | A previous spelling or combination from the explicit candidate list is present. |
| `deferred` | The pehuenche case is excluded pending review. |

These checks flag candidates, not confirmed duplicates. Compare `matched_name`
with `stored_name` (the target of an alias), authorship and the workbook row.
Resolve confirmed issues separately and rerun the audit. Unresolved holds
can remain while you apply the other additions. An empty database will hold
all rows because it lacks genus records.

### Replacement and synonym rules

Existing authors and years are preserved, including on renames. Differences
remain visible for review; only new records receive workbook authorship.
The workbook spelling `Hemiiscorpidae` is corrected to `Hemiscorpiidae` in
staging. Leave *Urophonius pehuenche* and its *Brachistosternus pehuenche*
alias unchanged.

Schizomida row 321 is corrected from *Rowlandius ufbi* to *Rowlandius ufpi*.
Keep the existing taxon and its authorship. Do not add the misspelling.

The following five Scorpiones are approved as **separate species**. The
`approved_old_combination` exception applies only to the listed historical
alias and target. Neither is changed. Other conflicts still block insertion.

| New species | Historical alias | Existing target |
| --- | --- | --- |
| Gint insolitus | Buthus insolitus | Gint gubanensis |
| Hottentotta asimii | Buthotus asimii | Hottentotta arenaceus |
| Hottentotta syrticus | Buthus syrticus | Hottentotta stockwelli |
| Reddyanus kanak | Isometrus kanak | Reddyanus justi |
| Pandinops boschisi | Pandinus boschisi | Pandinops bellicosus |

The only linked renames are the transfers from *Neochactas* to
*Auyantepuia* for **fravalae, gaillardi, kelleri, mottai, parvulus and sissomi**.
Only genus and full name change; IDs and data links stay intact.

Six family changes are approved even for linked species: *Ananteris balzanii*,
*A. franckei*, *A. mauryi* and *A. otavianoi* from Ananteridae to Buthidae;
*Aops oncodactylus* and *Urodacus planimanus* from Scorpionidae to Urodacidae.
For *Ananteris inini* and *A. penitente*, existing Ananteridae records do not
block insertion under Buthidae. All other conflict checks still apply.

A rename requires an explicit old/new pair in `variants`,
matching structured and stored names, matching year and author (ignoring
punctuation, case and accents), and a single target without competing workbook
claims. Similar spelling alone never authorizes a rename.

The SQL contains 204 distinct junior-name/Excel-row pairs from the Schizomida
workbook. Unnamed specimens, misidentifications, homonyms, qualified usages
and citation-only text are excluded. Only `add` creates a `taxonomy_name`
link. Existing links are not duplicated. `multiple_targets`, `accepted_name`,
`name_conflict` and `unresolved_target` require review. A null `target_id` for
an `add` means the accepted taxon will be inserted in this transaction.

## 2. Recheck and apply

Back up the database and pause taxonomy edits and data imports. If the data changed since
review, repeat the audit first. The following command recalculates the list
and **immediately applies** the changes in one transaction without confirmation.

```bash
cat update-schizomida-scorpiones.sql apply-schizomida-scorpiones.sql \
  | "${db[@]}" > apply.tsv && tail -n 2 apply.tsv
```

`cat` feeds both files to one fresh connection so the [apply step](apply-schizomida-scorpiones.sql)
can use the temporary tables. Do not run it separately or pipe the historical
seed files into this command. Compare `updated_taxa` with `to_update + to_rename`,
`inserted_taxa` with `to_insert` (summed across orders), and `added_synonyms`
with `synonyms_to_add`. Repeat step 1 and review any remaining actions before
another apply. Holds, protected records and conflicts can remain.

## Separate operation: resolve direct-name / synonym collisions

[resolve-synonym-collisions.sql](resolve-synonym-collisions.sql) is independent
of the workbook import. It uses only the live database and covers every named
order **except Araneae**. Unknown (NULL or blank) orders are skipped. Matches
never cross orders. Run this cleanup before rerunning the workbook audit.
Use the Bash `db` array above and a fresh connection for each command. Do not
concatenate it with the workbook scripts.

```bash
"${db[@]}" < resolve-synonym-collisions.sql > collisions.tsv
less -S collisions.tsv
```

Review **every `convert` row**. This operation treats the alias target as
accepted even if the workbook lists both names as accepted. A unique mapping
does not prove scientific synonymy. The report covers all ranks, including
genus records (`sp.`), and shows per-order and overall conversion totals.
Several different source names can independently point to the same accepted
taxon. Sharing a target is not a conflict: aliases without a matching direct
name stay in `taxonomy_name`.

For example, if *Androctonus australis* (81696) is an alias of
*Androctonus tihamicus* (81729), the script sets `valid = 0, valid_id = 81729`
on 81696 and removes the matching alias from 81729. IDs are resolved live,
not hardcoded. Neither taxonomy row is deleted. Data records stay linked to
their original IDs, and unrelated aliases are unchanged.

Names without a unique direct ID and a unique different alias target, inactive
records, non-exact spellings, cycles and chains are held. Repeated identical
alias rows for one target are listed separately and removed together.

After backup, with taxonomy edits paused, apply only if the preview is correct:

```bash
"${db[@]}" --init-command='SET @apply_synonym_collisions = 1' \
  < resolve-synonym-collisions.sql > collisions-applied.tsv && tail -n 2 collisions-applied.tsv
```

Apply recalculates the plan and commits immediately. Compare `redirected_taxa`
and `deleted_aliases` with the preview totals. Repeat the preview to verify
zero remaining conversions. Rerun the workbook audit before any further import.

## Separate operation: merge the eight direct duplicate pairs from audit.6

[merge-direct-duplicates.sql](merge-direct-duplicates.sql) is restricted to
the eight reviewed ID pairs in Opiliones and Solifugae. Preview first:

```bash
"${db[@]}" < merge-direct-duplicates.sql > direct-duplicates.tsv
less -S direct-duplicates.tsv
```

`lower_records` and `higher_records` count live `data` rows for the lower
and higher ID respectively. Keep the ID with more records; ties (including
two zeros) keep the lower ID. Review the second table for differences in
authorship, family and other metadata: **only the survivor's metadata remains**.
Changed groups (including already merged pairs), inactive or redirected
taxa, removal candidates with WSC identifiers and incoming redirects from
other orders are held. Check every `merge` before applying.

Back up first, pause all writes including imports, and use a fresh batch
connection without `--force`. Apply recalculates the counts, moves data,
staged imports, aliases and incoming redirects to the survivor, then deletes
the other taxonomy row in the same transaction.

```bash
"${db[@]}" --init-command='SET @apply_direct_duplicates = 1' \
  < merge-direct-duplicates.sql > direct-duplicates-applied.tsv
```

Compare `moved_data` with the sum of `records_to_move` and `deleted_taxa`
with the number of `merge` rows. Repeat the collision preview to verify.
