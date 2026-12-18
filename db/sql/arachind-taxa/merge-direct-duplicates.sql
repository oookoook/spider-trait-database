-- Only the eight multiple_direct_taxa pairs in audit.6. Preview by default.
-- Run in a fresh batch connection with writes paused; see the update README.
SET NAMES utf8mb4;
SET @apply_direct_duplicates = COALESCE(@apply_direct_duplicates, 0);

CREATE TEMPORARY TABLE duplicate_pairs (
    `order` VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    lower_id INT PRIMARY KEY,
    higher_id INT NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO duplicate_pairs VALUES
('Opiliones', 'Nemaspela Pretneri', 87469, 87470),
('Solifugae', 'Blossia Falcifera Var.', 86889, 86997),
('Solifugae', 'Daesia Brunnipes', 86853, 86884),
('Solifugae', 'Daesia Fuscipes', 86854, 86858),
('Solifugae', 'Eremobates Geniculatus', 86935, 86938),
('Solifugae', 'Eremospina Fusca Sensu', 87484, 87485),
('Solifugae', 'Rhagodessa Judaicus', 87270, 87289),
('Solifugae', 'Solpuga Dentatidens', 87309, 87318);

START TRANSACTION;

-- Recheck the whole name group, not just the two historical IDs.
CREATE TEMPORARY TABLE duplicate_counts AS
SELECT p.*,
       (SELECT COUNT(*) FROM `data` d WHERE d.taxonomy_id = p.lower_id) AS lower_records,
       (SELECT COUNT(*) FROM `data` d WHERE d.taxonomy_id = p.higher_id) AS higher_records,
       COUNT(CASE WHEN t.id IN (p.lower_id, p.higher_id) THEN 1 END) AS matching_ids,
       COUNT(t.id) AS group_size
FROM duplicate_pairs p
LEFT JOIN taxonomy t
  ON CONVERT(t.`order` USING utf8mb4) COLLATE utf8mb4_unicode_ci = p.`order`
 AND CONVERT(TRIM(REGEXP_REPLACE(t.full_name, '[[:space:]]+', ' ')) USING utf8mb4)
     COLLATE utf8mb4_unicode_ci = p.name
GROUP BY p.`order`, p.name, p.lower_id, p.higher_id;

CREATE TEMPORARY TABLE duplicate_plan AS
SELECT c.*, k.id AS keep_id, r.id AS remove_id,
       CASE WHEN c.matching_ids <> 2 OR c.group_size <> 2 THEN 'held_changed_group'
            WHEN k.valid <> 1 OR r.valid <> 1 OR k.valid_id IS NOT NULL OR r.valid_id IS NOT NULL
              OR r.wsc_lsid IS NOT NULL OR r.valid_wsc_lsid IS NOT NULL THEN 'held_taxon_status'
            WHEN EXISTS (SELECT 1 FROM taxonomy t WHERE t.valid_id = r.id
                         AND NOT (t.`order` <=> r.`order`)) THEN 'held_cross_order'
            ELSE 'merge' END AS decision
FROM duplicate_counts c
LEFT JOIN taxonomy k ON k.id = IF(c.lower_records >= c.higher_records, c.lower_id, c.higher_id)
LEFT JOIN taxonomy r ON r.id = IF(c.lower_records >= c.higher_records, c.higher_id, c.lower_id);

SELECT `order`, name, lower_id, lower_records, higher_id, higher_records, decision,
       IF(decision = 'merge', keep_id, NULL) AS keep_id,
       IF(decision = 'merge', remove_id, NULL) AS remove_id,
       IF(decision = 'merge', LEAST(lower_records, higher_records), 0) AS records_to_move
FROM duplicate_plan ORDER BY `order`, name;

SELECT t.id, t.`order`, t.full_name, t.family, t.genus, t.species, t.subspecies,
       t.author, t.year, t.valid, t.valid_id,
       (SELECT COUNT(*) FROM taxonomy_name n WHERE n.taxonomy_id = t.id) AS aliases,
       (SELECT COUNT(*) FROM `import` i WHERE i.taxonomy_id = t.id) AS staged_records,
       (SELECT COUNT(*) FROM taxonomy child WHERE child.valid_id = t.id) AS incoming_redirects
FROM duplicate_pairs p JOIN taxonomy t ON t.id IN (p.lower_id, p.higher_id)
ORDER BY p.name, t.id;

DELETE FROM duplicate_plan WHERE decision <> 'merge' OR @apply_direct_duplicates <> 1;

UPDATE `data` d JOIN duplicate_plan p ON d.taxonomy_id = p.remove_id
SET d.taxonomy_id = p.keep_id;
SET @moved_data = ROW_COUNT();

UPDATE `import` i JOIN duplicate_plan p ON i.taxonomy_id = p.remove_id
SET i.taxonomy_id = p.keep_id;
SET @moved_imports = ROW_COUNT();

UPDATE taxonomy_name n JOIN duplicate_plan p ON n.taxonomy_id = p.remove_id
SET n.taxonomy_id = p.keep_id;
SET @moved_aliases = ROW_COUNT();

UPDATE taxonomy t JOIN duplicate_plan p ON t.valid_id = p.remove_id
SET t.valid_id = p.keep_id;
SET @moved_redirects = ROW_COUNT();

DELETE t FROM taxonomy t JOIN duplicate_plan p ON t.id = p.remove_id;
SET @deleted_taxa = ROW_COUNT();
COMMIT;

SELECT @moved_data AS moved_data, @moved_imports AS moved_imports,
       @moved_aliases AS moved_aliases, @moved_redirects AS moved_redirects,
       @deleted_taxa AS deleted_taxa;
DROP TEMPORARY TABLE duplicate_plan, duplicate_counts, duplicate_pairs;
SET @apply_direct_duplicates = 0;
