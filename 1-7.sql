-- 1. Вывести информацию обо всех депо, имеющих свободные электрифицированные пути.
SELECT DISTINCT d.*
FROM depots d
JOIN tracks t ON d.depot_number = t.depot_number
WHERE t.is_free = TRUE
  AND t.is_electrified = TRUE;

-- 2. Вывести информацию обо всех свободных путях длиной более 100 м, находящихся в Краснопресненском трамвайном депо.
SELECT t.*
FROM tracks t
JOIN depots d ON t.depot_number = d.depot_number
WHERE d.name ILIKE '%Краснопресненск%'
  AND t.is_free = TRUE
  AND t.track_length > 100;

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием информации о путях в этих депо.
SELECT d.*,
       t.track_number,
       t.purpose,
       t.track_length,
       t.is_free,
       t.is_electrified
INTO info_depo_track
FROM depots d
JOIN tracks t ON d.depot_number = t.depot_number
WHERE t.is_free = TRUE
  AND t.is_electrified = TRUE;

-- 4. Добавить в созданную таблицу депо, в которых нет ни одного пути для ремонта трамваев.
INSERT INTO info_depo_track (depot_number, name, parking_spaces, repair_spaces, address, contact_phone)
SELECT d.depot_number,
       d.name,
       d.parking_spaces,
       d.repair_spaces,
       d.address,
       d.contact_phone
FROM depots d
WHERE NOT EXISTS (
    SELECT 1
    FROM tracks t
    WHERE t.depot_number = d.depot_number
      AND (t.purpose ILIKE '%ремонт%' OR t.purpose ILIKE '%repair%')
);

-- 5. В созданной таблице поменять местами количества парковочных и ремонтных мест во всех депо.
UPDATE info_depo_track
SET parking_spaces = repair_spaces,
    repair_spaces = parking_spaces;

-- 6. Удалить из созданной таблицы все депо, имеющие свободные пути.
DELETE FROM info_depo_track
WHERE depot_number IN (
    SELECT DISTINCT depot_number
    FROM tracks
    WHERE is_free = TRUE
);

-- 7. Посчитать количество путей и среднюю длину пути для каждого депо.
SELECT d.depot_number,
       d.name AS depot_name,
       COUNT(t.track_number) AS tracks_count,
       ROUND(AVG(t.track_length), 2) AS avg_length
FROM depots d
LEFT JOIN tracks t ON d.depot_number = t.depot_number
GROUP BY d.depot_number, d.name
ORDER BY d.depot_number;
