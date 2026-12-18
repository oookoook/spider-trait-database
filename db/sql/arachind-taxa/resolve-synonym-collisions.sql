-- Database-only cleanup for all named orders except Araneae. Preview by default.
-- For apply, use a
-- fresh batch connection with SET @apply_synonym_collisions = 1 before this
-- file, stop on errors, and pause taxonomy edits (see the update README).
SET NAMES utf8mb4;
SET @apply_synonym_collisions = COALESCE(@apply_synonym_collisions, 0);

CREATE TEMPORARY TABLE collision_names (
    `order` VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    taxon_id INT NOT NULL,
    alias_id INT,
    INDEX (`order`, name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;

INSERT INTO collision_names
SELECT `order`, TRIM(REGEXP_REPLACE(full_name, '[[:space:]]+', ' ')), id, NULL
FROM taxonomy
WHERE LOWER(TRIM(`order`)) NOT IN ('', 'araneae') AND TRIM(full_name) <> ''
UNION ALL
SELECT t.`order`, TRIM(REGEXP_REPLACE(n.name, '[[:space:]]+', ' ')), t.id, n.id
FROM taxonomy_name n JOIN taxonomy t ON t.id = n.taxonomy_id
WHERE LOWER(TRIM(t.`order`)) NOT IN ('', 'araneae') AND TRIM(n.name) <> '';

-- Uniqueness is per name within an order, not per destination. Different
-- synonyms may share a target. Count inactive matches before deciding.
CREATE TEMPORARY TABLE collision_groups AS
SELECT `order`, name,
       MIN(IF(alias_id IS NULL, taxon_id, NULL)) AS source_id,
       COUNT(IF(alias_id IS NULL, 1, NULL)) AS direct_count,
       COUNT(DISTINCT IF(alias_id IS NOT NULL, taxon_id, NULL)) AS target_count,
       GROUP_CONCAT(DISTINCT IF(alias_id IS NULL, taxon_id, NULL) ORDER BY taxon_id) AS direct_ids,
       GROUP_CONCAT(DISTINCT IF(alias_id IS NOT NULL, taxon_id, NULL) ORDER BY taxon_id) AS target_ids
FROM collision_names
GROUP BY `order`, name
HAVING COUNT(DISTINCT taxon_id) > 1;

SELECT `order`, name AS held_name, direct_ids, target_ids,
       CASE WHEN direct_count = 0 THEN 'no_direct_taxon'
            WHEN direct_count > 1 THEN 'multiple_direct_taxa'
            ELSE 'multiple_targets' END AS reason
FROM collision_groups
WHERE direct_count <> 1 OR target_count <> 1
ORDER BY `order`, name;

-- A taxon that is both a source and a destination connects two edges.
-- Hold both sides, including paths through an ambiguous name or a cycle.
CREATE TEMPORARY TABLE collision_sources (PRIMARY KEY (taxon_id)) AS
SELECT DISTINCT n.taxon_id
FROM collision_names n JOIN collision_groups g USING (`order`, name)
WHERE n.alias_id IS NULL AND g.target_count > 0;

CREATE TEMPORARY TABLE collision_destinations (PRIMARY KEY (taxon_id)) AS
SELECT DISTINCT n.taxon_id
FROM collision_names n JOIN collision_groups g USING (`order`, name)
WHERE n.alias_id IS NOT NULL AND g.direct_count > 0;

CREATE TEMPORARY TABLE collision_plan (PRIMARY KEY (alias_id)) AS
SELECT g.`order`, n.alias_id, s.id AS source_id, s.full_name AS source_name,
       t.id AS target_id, t.full_name AS target_name,
       (SELECT COUNT(*) FROM `data` d WHERE d.taxonomy_id = s.id) AS source_records,
       (SELECT COUNT(*) FROM `data` d WHERE d.taxonomy_id = t.id) AS target_records,
       CASE WHEN s.valid_id IS NOT NULL OR t.valid_id IS NOT NULL
              OR next_source.taxon_id IS NOT NULL OR previous_target.taxon_id IS NOT NULL
              OR EXISTS (SELECT 1 FROM taxonomy child WHERE child.valid_id = s.id)
            THEN 'held_chain'
            WHEN s.valid <> 1 OR t.valid <> 1 OR a.valid <> 1 OR COALESCE(TRIM(t.full_name), '') = ''
            THEN 'held_inactive'
            WHEN BINARY s.full_name <> BINARY a.name THEN 'held_spelling'
            ELSE 'convert' END AS decision
FROM collision_groups g
JOIN collision_names n USING (`order`, name)
JOIN taxonomy_name a ON a.id = n.alias_id
JOIN taxonomy s ON s.id = g.source_id
JOIN taxonomy t ON t.id = n.taxon_id
LEFT JOIN collision_sources next_source ON next_source.taxon_id = t.id
LEFT JOIN collision_destinations previous_target ON previous_target.taxon_id = s.id
WHERE g.direct_count = 1 AND g.target_count = 1 AND s.id <> t.id;

SELECT * FROM collision_plan ORDER BY `order`, source_name, alias_id;
SELECT `order`, COUNT(DISTINCT source_id) AS taxa_to_redirect, COUNT(*) AS aliases_to_delete
FROM collision_plan WHERE decision = 'convert'
GROUP BY `order` ORDER BY `order`;
SELECT COUNT(DISTINCT source_id) AS taxa_to_redirect, COUNT(*) AS aliases_to_delete
FROM collision_plan WHERE decision = 'convert';

UPDATE taxonomy s JOIN collision_plan p ON p.source_id = s.id
JOIN taxonomy t ON t.id = p.target_id
JOIN taxonomy_name a ON a.id = p.alias_id AND a.taxonomy_id = t.id
SET s.valid = 0, s.valid_id = t.id
WHERE @apply_synonym_collisions = 1 AND p.decision = 'convert'
  AND s.`order` = t.`order` AND LOWER(TRIM(s.`order`)) NOT IN ('', 'araneae')
  AND s.valid = 1 AND s.valid_id IS NULL AND t.valid = 1 AND t.valid_id IS NULL
  AND a.valid = 1 AND BINARY a.name = BINARY s.full_name;
SET @redirected_taxa = ROW_COUNT();

DELETE a FROM taxonomy_name a
JOIN collision_plan p ON p.alias_id = a.id AND p.target_id = a.taxonomy_id
JOIN taxonomy s ON s.id = p.source_id AND s.valid = 0 AND s.valid_id = p.target_id
JOIN taxonomy t ON t.id = p.target_id AND t.`order` = s.`order`
WHERE @apply_synonym_collisions = 1 AND p.decision = 'convert'
  AND LOWER(TRIM(s.`order`)) NOT IN ('', 'araneae')
  AND BINARY a.name = BINARY s.full_name;
SET @deleted_aliases = ROW_COUNT();
COMMIT;

SELECT @redirected_taxa AS redirected_taxa, @deleted_aliases AS deleted_aliases;
DROP TEMPORARY TABLE collision_plan, collision_sources, collision_destinations,
    collision_groups, collision_names;
SET @apply_synonym_collisions = 0;
