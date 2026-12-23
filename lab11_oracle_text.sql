--CZĘŚĆ 1--
--ZADANIE 1--
CREATE TABLE CYTATY AS SELECT * FROM ZTPD.CYTATY;

--ZADANIE 2--
SELECT *
FROM CYTATY
WHERE LOWER(TEKST) LIKE '%optymista%'
AND LOWER(TEKST) LIKE '%pesymista%';

--ZADANIE 3--
CREATE INDEX cytaty_idx ON CYTATY(tekst)
INDEXTYPE IS CTXSYS.CONTEXT;

--ZADANIE 4--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'optymista AND pesymista', 1) > 0;

--ZADANIE 5--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'pesymista NOT optymista', 1) > 0;

--ZADANIE 6--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'NEAR((optymista, pesymista), 3)', 1) > 0;

--ZADANIE 7--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'NEAR((optymista, pesymista), 10)', 1) > 0;

--ZADANIE 8--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'życi%', 1) > 0;

--ZADANIE 9--
SELECT autor, tekst, SCORE(1) AS dopasowanie
FROM CYTATY
WHERE CONTAINS(tekst, 'życi%', 1) > 0;

--ZADANIE 10--
SELECT autor, tekst, SCORE(1) AS dopasowanie
FROM CYTATY
WHERE CONTAINS(tekst, 'życi%', 1) > 0
ORDER BY dopasowanie DESC
FETCH FIRST 1 ROW ONLY;

--ZADANIE 11--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, '?probelm', 1) > 0;

--ZADANIE 12--
INSERT INTO CYTATY (id, autor, tekst)
VALUES (39, 'Bertrand Russell', 'To smutne, że głupcy są tacy pewni siebie, a ludzie rozsądni tacy pełni wątpliwości.');

COMMIT;

--ZADANIE 13--
SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'głupcy', 1) > 0;
--Domyślny indeks typu CONTEXT nie aktualizuje się automatycznie po operacjach DML 
--(INSERT/UPDATE/DELETE) i COMMIT. Nowo dodany wiersz nie został jeszcze zindeksowany.

--ZADANIE 14--
SELECT token_text FROM DR$CYTATY_IDX$I WHERE token_text = 'GŁUPCY';

--ZADANIE 15--
DROP INDEX cytaty_idx;

CREATE INDEX cytaty_idx ON CYTATY(tekst)
INDEXTYPE IS CTXSYS.CONTEXT;

--ZADANIE 16--
SELECT token_text FROM DR$CYTATY_IDX$I WHERE token_text = 'GŁUPCY';

SELECT autor, tekst
FROM CYTATY
WHERE CONTAINS(tekst, 'głupcy', 1) > 0;

--ZADANIE 17--
DROP INDEX cytaty_idx;
DROP TABLE CYTATY;

--CZĘŚĆ 2--
--ZADANIE 1--
CREATE TABLE QUOTES AS SELECT * FROM ZTPD.QUOTES;

--ZADANIE 2--
CREATE INDEX quotes_idx ON QUOTES(text)
INDEXTYPE IS CTXSYS.CONTEXT;

--ZADANIE 3--
SELECT author, text FROM QUOTES WHERE CONTAINS(text, 'work', 1) > 0;
SELECT author, text FROM QUOTES WHERE CONTAINS(text, '$work', 1) > 0;

SELECT author, text FROM QUOTES WHERE CONTAINS(text, 'working', 1) > 0;
SELECT author, text FROM QUOTES WHERE CONTAINS(text, '$working', 1) > 0;

--ZADANIE 4--
SELECT author, text FROM QUOTES WHERE CONTAINS(text, 'it', 1) > 0;
--System nie zwróci żadnych wyników, ponieważ słowo it znajduje się na domyślnej 
--liście stop words (słów pomijanych podczas indeksowania, np. zaimków, przyimków, rodzajników).

--ZADANIE 5--
SELECT * FROM CTX_STOPLISTS;
--CTXSYS.DEFAULT_STOPLIST

--ZADANIE 6--
SELECT * FROM CTX_STOPWORDS WHERE spw_stoplist = 'DEFAULT_STOPLIST';

--ZADANIE 7--
DROP INDEX quotes_idx;

CREATE INDEX quotes_idx ON QUOTES(text)
INDEXTYPE IS CTXSYS.CONTEXT
PARAMETERS ('STOPLIST CTXSYS.EMPTY_STOPLIST');

--ZADANIE 8--
SELECT author, text FROM QUOTES WHERE CONTAINS(text, 'it', 1) > 0;
--Tym razem system zwróci wyniki, ponieważ żadne słowa nie są 
--już odfiltrowywane przy indeksowaniu.

--ZADANIE 9--
SELECT author, text
FROM QUOTES
WHERE CONTAINS(text, 'fool AND humans',1) > 0;

--ZADANIE 10--
SELECT author, text
FROM QUOTES
WHERE CONTAINS(text, 'fool AND computer',1) > 0;

--ZADANIE 11--
SELECT author, text 
FROM QUOTES 
WHERE CONTAINS(text, '(fool AND humans) WITHIN SENTENCE', 1) > 0;
--Błąd oznacza, że domyślny indeks nie rozpoznaje jeszcze podziału tekstu 
--na zdania, więc nie wie, gdzie kończy się jedno zdanie, a zaczyna kolejne.

--ZADANIE 12--
DROP INDEX quotes_idx;

--ZADANIE 13--
BEGIN
  CTX_DDL.CREATE_SECTION_GROUP('nullgroup', 'NULL_SECTION_GROUP');
  CTX_DDL.ADD_SPECIAL_SECTION('nullgroup', 'SENTENCE');
  CTX_DDL.ADD_SPECIAL_SECTION('nullgroup', 'PARAGRAPH');
END;
/

--ZADANIE 14--
CREATE INDEX quotes_idx ON QUOTES(text)
INDEXTYPE IS CTXSYS.CONTEXT
PARAMETERS ('SECTION GROUP nullgroup');

--ZADANIE 15--
SELECT author, text 
FROM QUOTES 
WHERE CONTAINS(text, '(fool AND humans) WITHIN SENTENCE', 1) > 0;

SELECT author, text 
FROM QUOTES 
WHERE CONTAINS(text, '(fool AND computer) WITHIN SENTENCE', 1) > 0;

--ZADANIE 16--
SELECT author, text
FROM QUOTES
WHERE CONTAINS(text, 'humans', 1) > 0;
--Tak, system zwróci też cytaty z non-humans, ponieważ domyślnie myślnik jest
--traktowany jak spacja i rozbija ten wyraz na dwa osobne słowa: non oraz humans.

--ZADANIE 17--
DROP INDEX quotes_idx;

BEGIN
  CTX_DDL.CREATE_PREFERENCE('lex_z_m', 'BASIC_LEXER');
  CTX_DDL.SET_ATTRIBUTE('lex_z_m', 'printjoins', '-');
END;
/

CREATE INDEX quotes_idx ON QUOTES(text)
INDEXTYPE IS CTXSYS.CONTEXT
PARAMETERS ('LEXER lex_z_m');

--ZADANIE 18--
SELECT author, text
FROM QUOTES
WHERE CONTAINS(text, 'humans', 1) > 0;
--Nie, tym razem system nie zwróci non-humans, ponieważ ustawiliśmy myślnik jako 
--część słowa i całe wyrażenie zostało zapisane w indeksie jako jeden, osobny wyraz.

--ZADANIE 19--
SELECT author, text
FROM QUOTES
WHERE CONTAINS(text, 'non\-humans', 1) > 0;

--ZADANIE 20--
DROP INDEX quotes_idx;
DROP TABLE QUOTES;

BEGIN
  CTX_DDL.DROP_PREFERENCE('lex_z_m');
  CTX_DDL.DROP_SECTION_GROUP('nullgroup');
END;
/