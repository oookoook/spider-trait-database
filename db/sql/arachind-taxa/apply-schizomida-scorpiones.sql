-- Run immediately after update-schizomida-scorpiones.sql in the same connection.
-- APPLY: one insert-only statement, no changes to existing IDs or references.
INSERT INTO taxonomy (`order`, family, genus, species, subspecies, author, `year`, valid, full_name)
SELECT `order`, family, genus, species, subspecies, author, `year`, 1, full_name
FROM missing_species
ORDER BY `order`, excel_row;
SELECT ROW_COUNT() AS inserted_taxa;

DROP TEMPORARY TABLE missing_species, existing_species_names, incoming_species;
