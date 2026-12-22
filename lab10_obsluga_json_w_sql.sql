--ZADANIE 1--
SELECT JSON_OBJECT(
    'idZesp' VALUE z.id_zesp,
    'nazwa' VALUE INITCAP(z.nazwa),
    'adres' VALUE INITCAP(z.adres)
    RETURNING JSON
) AS dokument_zespolu
FROM ztpd.zespoly z;

--ZADANIE 2--
SELECT JSON_OBJECT(
    'idPrac' VALUE p.id_prac,
    'nazwisko' VALUE INITCAP(p.nazwisko),
    'etat' VALUE LOWER(p.etat),
    'placaPod' VALUE p.placa_pod,
    'placaDod' VALUE p.placa_dod
    NULL ON NULL
    RETURNING JSON
) AS pracownik_json
FROM ztpd.pracownicy p
WHERE p.id_zesp = 10;
    
SELECT JSON_OBJECT(
    'idPrac' VALUE p.id_prac,
    'nazwisko' VALUE INITCAP(p.nazwisko),
    'etat' VALUE LOWER(p.etat),
    'placaPod' VALUE p.placa_pod,
    'placaDod' VALUE p.placa_dod
    ABSENT ON NULL
    RETURNING JSON
) AS pracownik_json
FROM ztpd.pracownicy p
WHERE p.id_zesp = 10;

--ZADANIE 3--
--A--
SELECT JSON_ARRAYAGG(
    INITCAP(p.nazwisko)
    ORDER BY p.id_prac
    RETURNING JSON
) AS nazwiska
FROM ztpd.pracownicy p
WHERE p.id_zesp = 10;

--B--
SELECT JSON_ARRAYAGG(
    JSON_OBJECT(
        'idPrac' VALUE p.id_prac,
        'nazwisko' VALUE INITCAP(p.nazwisko),
        'etat' VALUE LOWER(p.etat),
        'placaPod' VALUE p.placa_pod,
        'placaDod' VALUE p.placa_dod
        ABSENT ON NULL
        RETURNING JSON
    )
    ORDER BY p.id_prac
    RETURNING JSON
) AS pracownicy
FROM ztpd.pracownicy p
WHERE p.id_zesp = 10;

--ZADANIE 4--
SELECT JSON_OBJECT(
    'idZesp' VALUE z.id_zesp,
    'nazwa' VALUE INITCAP(z.nazwa),
    'adres' VALUE INITCAP(z.adres),
    'pracownicy' VALUE COALESCE(
        (SELECT JSON_ARRAYAGG(
            JSON_OBJECT(
                'idPrac' VALUE p.id_prac,
                'nazwisko' VALUE INITCAP(p.nazwisko),
                'etat' VALUE LOWER(p.etat),
                'placaPod' VALUE p.placa_pod,
                'placaDod' VALUE p.placa_dod
                ABSENT ON NULL
                RETURNING JSON
            )
            ORDER BY p.id_prac
            RETURNING JSON
        )
        FROM ztpd.pracownicy p
        WHERE p.id_zesp = z.id_zesp),
       JSON_ARRAY(RETURNING JSON) 
    )
    RETURNING JSON
) AS dokument
FROM ztpd.zespoly z
ORDER BY z.id_zesp;

--ZADANIE 5--
CREATE TABLE zespoly_json (
id NUMBER(4) PRIMARY KEY,
dane JSON NOT NULL
);

--ZADANIE 6--
INSERT INTO zespoly_json (id, dane)
SELECT 
    z.id_zesp,
    JSON_OBJECT(
        'idZesp' VALUE z.id_zesp,
        'nazwa' VALUE INITCAP(z.nazwa),
        'adres' VALUE INITCAP(z.adres),
        'pracownicy' VALUE COALESCE(
            (SELECT JSON_ARRAYAGG(
                JSON_OBJECT(
                    'idPrac' VALUE p.id_prac,
                    'nazwisko' VALUE INITCAP(p.nazwisko),
                    'etat' VALUE LOWER(p.etat),
                    'placaPod' VALUE p.placa_pod,
                    'placaDod' VALUE p.placa_dod
                    ABSENT ON NULL
                    RETURNING JSON
                )
                ORDER BY p.id_prac
                RETURNING JSON
            )
            FROM ztpd.pracownicy p
            WHERE p.id_zesp = z.id_zesp),
           JSON_ARRAY(RETURNING JSON) 
        )
        RETURNING JSON
    )
FROM ztpd.zespoly z;

SELECT *
FROM zespoly_json;

COMMIT;

--ZADANIE 7--
--a--
SELECT 
JSON_VALUE(dane, '$.nazwa') AS nazwa,
JSON_VALUE(dane, '$.adres') AS adres,
JSON_QUERY(dane, '$.pracownicy') AS pracownicy
FROM zespoly_json;

--b--
SELECT
id,
JSON_QUERY(dane, '$.pracownicy[0]') AS pierwszy_pracownik,
JSON_VALUE(dane, '$.pracownicy[0].nazwisko') AS nazwisko
FROM zespoly_json
WHERE id IN (10,50);

--c--
SELECT
id,
JSON_VALUE(dane, '$.pracownicy[0].placaPod' RETURNING NUMBER) AS placa_pierwszego
FROM zespoly_json
WHERE JSON_VALUE(dane, '$.pracownicy[0].placaPod' RETURNING NUMBER) > 1000;

--ZADANIE 8--
--a--
SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*].placaDod');

--b--
SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*]?(@.nazwisko == "Marek")');

--c--
SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[1]');

--d--
SELECT id, JSON_VALUE(dane, '$.nazwa') AS nazwa
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*]?(@.etat == "profesor" && @.placaPod > 1000)');

--ZADANIE 9--
--a--
SELECT jt.id_zesp, jt.nazwa, jt.adres, jt.pracownicy
FROM zespoly_json z,
     JSON_TABLE(z.dane, '$'
         COLUMNS (
             id_zesp NUMBER(4) PATH '$.idZesp',
             nazwa VARCHAR2(50) PATH '$.nazwa',
             adres VARCHAR2(50) PATH '$.adres',
             pracownicy CLOB FORMAT JSON PATH '$.pracownicy'
         )
     ) jt;
     
--b--
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(z.dane, '$.pracownicy[*]'
         COLUMNS (
             id_prac NUMBER(4) PATH '$.idPrac',
             nazwisko VARCHAR2(50) PATH '$.nazwisko',
             etat VARCHAR2(50) PATH '$.etat',
             placa_pod NUMBER(8,2) PATH '$.placaPod',
             placa_dod NUMBER(8,2) PATH '$.placaDod'
         )
     ) jt;
     
--c--
SELECT jt.etat, COUNT(*) AS liczba_pracownikow
FROM zespoly_json z,
     JSON_TABLE(z.dane, '$.pracownicy[*]'
         COLUMNS (
             etat VARCHAR2(50) PATH '$.etat'
         )
     ) jt
GROUP BY jt.etat
ORDER BY liczba_pracownikow DESC, jt.etat ASC;

--ZADANIE 10--
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(z.dane, '$'
         COLUMNS (
             nazwa VARCHAR2(50) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
                 COLUMNS (
                     id_prac NUMBER(4) PATH '$.idPrac',
                     nazwisko VARCHAR2(50) PATH '$.nazwisko',
                     etat VARCHAR2(50) PATH '$.etat',
                     placa_pod NUMBER(8,2) PATH '$.placaPod',
                     placa_dod NUMBER(8,2) PATH '$.placaDod'
                 )
         )
     ) jt;
     
--ZADANIE 11--
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(z.dane, '$'
         COLUMNS (
             nazwa VARCHAR2(50) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
                 COLUMNS (
                     pozycja FOR ORDINALITY,
                     id_prac NUMBER(4) PATH '$.idPrac',
                     nazwisko VARCHAR2(50) PATH '$.nazwisko',
                     etat VARCHAR2(50) PATH '$.etat',
                     placa_pod NUMBER(8,2) PATH '$.placaPod',
                     placa_dod NUMBER(8,2) PATH '$.placaDod'
                 )
         )
     ) jt
ORDER BY z.id, jt.pozycja;

--ZADANIE 12--
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(z.dane, '$'
         COLUMNS (
             nazwa VARCHAR2(50) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
                 COLUMNS (
                     pozycja FOR ORDINALITY,
                     id_prac NUMBER(4) PATH '$.idPrac',
                     nazwisko VARCHAR2(50) PATH '$.nazwisko',
                     etat VARCHAR2(50) PATH '$.etat',
                     placa_pod NUMBER(8,2) PATH '$.placaPod',
                     placa_dod NUMBER(8,2) PATH '$.placaDod',
                     ma_place_dod VARCHAR(5) EXISTS PATH '$.placaDod'
                 )
         )
     ) jt
ORDER BY z.id, jt.pozycja;

--ZADANIE 13--
SELECT 
    id,
    JSON_QUERY(
        dane, 
        '$.pracownicy[*].nazwisko' 
        WITH WRAPPER 
        EMPTY ARRAY ON EMPTY
    ) AS nazwiska
FROM zespoly_json
ORDER BY id;

--ZADANIE 14--
SELECT JSON_VALUE(dane, '$.pracownicy[1].placaDod' RETURNING NUMBER) AS placa_dod
FROM zespoly_json
WHERE id = 10;

--ZADANIE 15--
--A--
SELECT JSON_VALUE(dane, '$.pracownicy[1].placaDod' RETURNING NUMBER ERROR ON ERROR) AS placa_dod
FROM zespoly_json
WHERE id = 10;

--B--
SELECT JSON_VALUE(dane, '$.pracownicy[1].placaDod' RETURNING NUMBER NULL ON ERROR) AS placa_dod
FROM zespoly_json
WHERE id = 10;

--C--
SELECT JSON_VALUE(dane, '$.pracownicy[1].placaDod' RETURNING NUMBER ERROR ON ERROR NULL ON EMPTY) AS placa_dod
FROM zespoly_json
WHERE id = 10;

--D--
SELECT JSON_VALUE(dane, '$.pracownicy[1].placaDod' RETURNING NUMBER ERROR ON ERROR DEFAULT 0 ON EMPTY) AS placa_dod
FROM zespoly_json
WHERE id = 10;

--NULL ON ERROR ukrywa wszystkie błędy (w tym np. zły typ danych), 
--ERROR ON ERROR NULL ON EMPTY zwraca NULL wyłącznie wtedy, gdy brakuje szukanego pola,
--a w przypadku innych błędów zgłasza wyjątek

--ZADANIE 16--
SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
FROM zespoly_json
WHERE id = 10;

--ZADANIE 17--
WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
    FROM zespoly_json
    WHERE id = 10
)
SELECT tekst_json 
FROM dokumenty;

--ZADANIE 18--
WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
    FROM zespoly_json
    WHERE id = 10
)
SELECT tekst_json 
FROM dokumenty
WHERE tekst_json IS JSON STRICT;

--ZADANIE 19--
WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS tekst_json
    FROM zespoly_json
    WHERE id = 10
)
SELECT JSON_VALUE(JSON(tekst_json), '$.idZesp' RETURNING NUMBER) AS id_zesp
FROM dokumenty
WHERE tekst_json IS JSON STRICT;