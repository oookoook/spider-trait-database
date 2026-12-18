-- Run immediately after update-schizomida-scorpiones.sql in the same connection.
-- Use a batch client without --force. Disconnect on error to roll back.
START TRANSACTION;

-- The six approved transfers change only the genus and displayed name.
UPDATE taxonomy t JOIN targets a ON a.taxonomy_id = t.id
SET t.genus = a.genus, t.full_name = a.full_name
WHERE a.decision = 'genus_transfer' AND t.genus = 'Neochactas'
  AND t.valid = 1 AND t.valid_id IS NULL;
SET @transferred_taxa = ROW_COUNT();

-- The six approved family changes preserve all other fields and data links.
UPDATE taxonomy t JOIN targets a ON a.taxonomy_id = t.id
SET t.family = a.family
WHERE a.decision = 'family_transfer' AND t.valid = 1 AND t.valid_id IS NULL;
SET @transferred_taxa = @transferred_taxa + ROW_COUNT();

-- Recheck live links for every other change.
UPDATE taxonomy t JOIN targets a ON a.taxonomy_id = t.id
LEFT JOIN `data` d ON d.taxonomy_id = t.id
SET t.family = a.family, t.genus = a.genus, t.species = a.species,
    t.subspecies = a.subspecies, t.full_name = a.full_name
WHERE a.decision IN ('update', 'rename') AND d.taxonomy_id IS NULL
  AND t.valid = 1 AND t.valid_id IS NULL;
SET @updated_taxa = ROW_COUNT() + @transferred_taxa;

INSERT INTO taxonomy (`order`, family, genus, species, subspecies, author, `year`, valid, full_name)
SELECT `order`, family, genus, species, subspecies, author, `year`, 1, full_name
FROM ready_species
ORDER BY `order`, excel_row;
SET @inserted_taxa = ROW_COUNT();

-- Resolve newly inserted IDs by accepted name, not by AUTO_INCREMENT order.
INSERT INTO taxonomy_name (taxonomy_id, name, valid)
SELECT t.id, p.junior_name, 1
FROM synonym_plan p
JOIN taxonomy t ON t.`order` = 'Schizomida' AND t.valid = 1 AND t.valid_id IS NULL
  AND ((p.target_id IS NOT NULL AND t.id = p.target_id)
    OR (p.target_id IS NULL AND BINARY t.full_name = p.accepted_name))
WHERE p.decision = 'add'
ORDER BY p.excel_row, p.junior_name;
SET @added_synonyms = ROW_COUNT();
COMMIT;

SELECT @updated_taxa AS updated_taxa, @inserted_taxa AS inserted_taxa, @added_synonyms AS added_synonyms;

DROP TEMPORARY TABLE concerns, discrepancies, duplicate_names,
    synonym_plan, accepted_names, junior_counts, junior_names, targets,
    claim_counts, claims, variant_candidates, variants, data_links;
DROP TEMPORARY TABLE ready_species, review_reasons, genus_members, unmatched_species,
    name_matches, existing_species_names, incoming_species;
