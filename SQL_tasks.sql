DROP TABLE Prevod CASCADE CONSTRAINTS;
DROP TABLE Vyber CASCADE CONSTRAINTS;
DROP TABLE Vklad CASCADE CONSTRAINTS;
DROP TABLE Disponuje CASCADE CONSTRAINTS;
DROP TABLE Ucet CASCADE CONSTRAINTS;
DROP TABLE Pracovnik CASCADE CONSTRAINTS;
DROP TABLE Klient CASCADE CONSTRAINTS;


CREATE TABLE Klient (
    cislo_klienta INTEGER GENERATED AS IDENTITY PRIMARY KEY,
    jmeno VARCHAR2(20) CONSTRAINT klient_jmeno NOT NULL,
    prijmeni VARCHAR2(20) CONSTRAINT klient_prijmeni NOT NULL,
    tel_cislo VARCHAR2(15),
    cislo_popisne VARCHAR2(20) CONSTRAINT klient_c_popis NOT NULL,
    ulice VARCHAR2(20) CONSTRAINT klient_ulice NOT NULL,
    mesto VARCHAR2(20) CONSTRAINT klient_mesto NOT NULL
);

CREATE TABLE Pracovnik (
    id_zamestnance INTEGER,
    jmeno VARCHAR2(20) CONSTRAINT pracovnik_jmeno NOT NULL,
    prijmeni VARCHAR2(20) CONSTRAINT pracovnik_prijmeni NOT NULL,
    tel_cislo VARCHAR2(15),
    pobocka VARCHAR2(30) CONSTRAINT pracovnik_pobocka NOT NULL,
    rodne_cislo CHAR(11) CONSTRAINT pracovnik_rodne_c NOT NULL,
    pozice VARCHAR2(20) CONSTRAINT pracovnik_pozice NOT NULL,
    sluzeb_kontakt VARCHAR2(15),

    CONSTRAINT PK_pracovnik PRIMARY KEY (id_zamestnance)
);

CREATE TABLE Ucet (
    iban VARCHAR2(24),
    typ VARCHAR2(20) CONSTRAINT ucet_typ NOT NULL,
    zustatek DECIMAL(10,2) CONSTRAINT ucet_zustatek NOT NULL,
    mena CHAR(3) CONSTRAINT ucet_mena NOT NULL,
    cislo_uctu VARCHAR2(24) CONSTRAINT ucet_c_uctu NOT NULL,
    cislo_klienta INTEGER NOT NULL,

    CONSTRAINT PK_ucet PRIMARY KEY (iban),
    CONSTRAINT kontrola_iban CHECK (REGEXP_LIKE(iban, '^(CZ|SK)[0-9]{22}$')),
    CONSTRAINT FK_klient_ucet FOREIGN KEY (cislo_klienta) REFERENCES Klient(cislo_klienta)
);

CREATE TABLE Disponuje (
    cislo_klienta INTEGER,
    iban VARCHAR2(24),

    CONSTRAINT PK_disponuje PRIMARY KEY (cislo_klienta, iban),
    CONSTRAINT FK_klient_disponuje FOREIGN KEY (cislo_klienta) REFERENCES Klient(cislo_klienta),
    CONSTRAINT FK_ucet_disponuje FOREIGN KEY (iban) REFERENCES Ucet(iban)
);

-- Pro reprezentaci generalizace jsme zvolili variantu, kde máme pouze tabulky podtypu.
-- Jelikož jednotlivé vynucujeme u převodu IBAN cílového účtu, nedává smysl, aby tabulky
-- podtypů byly spojené, nebo aby byla pouze jedna tabulka pro všechny operace.
-- Samotná tabulka Operace by byla zbytečná, jelikož jakékoliv další dotazy mířeny na
-- podoperace by musely procházet přes nepotřebného prostředníka.

CREATE TABLE Vklad (
    id_operace INTEGER,
    datum DATE CONSTRAINT vklad_datum NOT NULL,
    castka DECIMAL(10,2) CONSTRAINT vklad_castka NOT NULL,
    cislo_dokladu VARCHAR2(11),

    id_zamestnance INTEGER NOT NULL,
    iban VARCHAR2(24) NOT NULL,
    cislo_klienta INTEGER NOT NULL,

    CONSTRAINT PK_vklad PRIMARY KEY (id_operace),
    CONSTRAINT check_vklad_castka CHECK (castka > 0),
    CONSTRAINT FK_zamestnanec_vklad FOREIGN KEY (id_zamestnance) REFERENCES Pracovnik(id_zamestnance),
    CONSTRAINT FK_ucet_vklad FOREIGN KEY (iban) REFERENCES Ucet(iban),
    CONSTRAINT FK_klient_vklad FOREIGN KEY (cislo_klienta) REFERENCES Klient(cislo_klienta)
);

CREATE TABLE Vyber (
    id_operace INTEGER,
    datum DATE CONSTRAINT vyber_datum NOT NULL,
    castka DECIMAL(10,2) CONSTRAINT vyber_castka NOT NULL,
    poplatek DECIMAL(10,2),

    id_zamestnance INTEGER NOT NULL,
    iban VARCHAR2(24) NOT NULL,
    cislo_klienta INTEGER NOT NULL,

    CONSTRAINT PK_vyber PRIMARY KEY (id_operace),
    CONSTRAINT check_vyber_castka CHECK (castka > 0),
    CONSTRAINT FK_zamestnanec_vyber FOREIGN KEY (id_zamestnance) REFERENCES Pracovnik(id_zamestnance),
    CONSTRAINT FK_ucet_vyber FOREIGN KEY (iban) REFERENCES Ucet(iban),
    CONSTRAINT FK_klient_vyber FOREIGN KEY (cislo_klienta) REFERENCES Klient(cislo_klienta)
);

CREATE TABLE Prevod (
    id_operace INTEGER,
    datum DATE CONSTRAINT prevod_datum NOT NULL,
    castka DECIMAL(10,2) CONSTRAINT prevod_castka NOT NULL,
    iban_ciloveho VARCHAR2(24) CONSTRAINT prevod_iban_cil NOT NULL,
    var_symbol VARCHAR2(10),
    cislo_ciloveho_uctu VARCHAR2(24) CONSTRAINT prevod_cislo_uctu NOT NULL,

    id_zamestnance INTEGER NOT NULL,
    iban VARCHAR2(24) NOT NULL,
    cislo_klienta INTEGER NOT NULL,

    CONSTRAINT PK_prevod PRIMARY KEY (id_operace),
    CONSTRAINT check_prevod_castka CHECK (castka > 0),
    CONSTRAINT FK_zamestnanec_prevod FOREIGN KEY (id_zamestnance) REFERENCES Pracovnik(id_zamestnance),
    CONSTRAINT FK_ucet_prevod FOREIGN KEY (iban) REFERENCES Ucet(iban),
    CONSTRAINT FK_klient_prevod FOREIGN KEY (cislo_klienta) REFERENCES Klient(cislo_klienta)
);

INSERT INTO Klient (jmeno, prijmeni, tel_cislo, cislo_popisne, ulice, mesto) 
VALUES ('Jan', 'Novak', '+420123456789', '12', 'Hlavni', 'Brno');

INSERT INTO Klient (jmeno, prijmeni, tel_cislo, cislo_popisne, ulice, mesto) 
VALUES ('Marie', 'Dvorakova', '+420777666555', '45', 'Vesela', 'Praha');

INSERT INTO Klient (jmeno, prijmeni, tel_cislo, cislo_popisne, ulice, mesto) 
VALUES ('Lucie', 'Kralova', '+420111222333', '78', 'Lipova', 'Olomouc');

INSERT INTO Klient (jmeno, prijmeni, tel_cislo, cislo_popisne, ulice, mesto) 
VALUES ('Tomas', 'Svoboda', '+420444555666', '101', 'Javorova', 'Ostrava');

INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice) 
VALUES (1, 'Petr', 'Sikovny', '+420987654321', 'Brno-Stred', '800101/1234', 'Pokladnik');

INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice, sluzeb_kontakt) 
VALUES (2, 'Eva', 'Mala', '+420222333444', 'Praha-Centrum', '820505/4321', 'Poradce', '+420800100200');

INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice, sluzeb_kontakt) 
VALUES (3, 'Karel', 'Dlouhy', '+420333444555', 'Olomouc-Hlavni', '790303/9876', 'Manazer', '+420800300400');

INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice, sluzeb_kontakt) 
VALUES (4, 'Jana', 'Cerna', '+420555666777', 'Ostrava-Jih', '850707/6543', 'Pokladnik', '+420800500600');

INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice, sluzeb_kontakt) 
VALUES (5, 'Jan', 'Cerny', '+420555666776', 'Ostrava-Jih', '850707/6545', 'Manazer', '+420800500602');

INSERT INTO Ucet (iban, typ, zustatek, mena, cislo_uctu, cislo_klienta) 
VALUES ('CZ1234567890123456789012', 'Bezny', 50000.00, 'CZK', '1234567890', 1);

INSERT INTO Ucet (iban, typ, zustatek, mena, cislo_uctu, cislo_klienta) 
VALUES ('CZ1234567890123499999012', 'Sporici', 5555.00, 'CZK', '1234999990', 1);

INSERT INTO Ucet (iban, typ, zustatek, mena, cislo_uctu, cislo_klienta) 
VALUES ('CZ9876543210987654321098', 'Sporici', 15000.00, 'CZK', '9876543210', 2);

INSERT INTO Ucet (iban, typ, zustatek, mena, cislo_uctu, cislo_klienta) 
VALUES ('CZ1111222233334444555566', 'Bezny', 22000.00, 'CZK', '1111222233', 3);

INSERT INTO Ucet (iban, typ, zustatek, mena, cislo_uctu, cislo_klienta) 
VALUES ('CZ6666555544443333222211', 'Studentsky', 8000.00, 'CZK', '6666555544', 4);

INSERT INTO Disponuje (cislo_klienta, iban) 
VALUES (2, 'CZ1234567890123456789012');

INSERT INTO Disponuje (cislo_klienta, iban) 
VALUES (3, 'CZ1234567890123456789012');

INSERT INTO Disponuje (cislo_klienta, iban) 
VALUES (4, 'CZ9876543210987654321098');

INSERT INTO Disponuje (cislo_klienta, iban) 
VALUES (1, 'CZ1111222233334444555566');

INSERT INTO Vklad (id_operace, datum, castka, id_zamestnance, iban, cislo_klienta) 
VALUES (1, DATE '2001-01-01', 1000.00, 1, 'CZ1234567890123456789012', 1);

INSERT INTO Vklad (id_operace, datum, castka, cislo_dokladu, id_zamestnance, iban, cislo_klienta) 
VALUES (2, DATE '2001-01-03', 3000.00, 'DOKLAD1001', 2, 'CZ9876543210987654321098', 1);

INSERT INTO Vklad (id_operace, datum, castka, cislo_dokladu, id_zamestnance, iban, cislo_klienta) 
VALUES (3, DATE '2001-01-04', 1500.00, 'DOKLAD1002', 3, 'CZ1111222233334444555566', 1);

INSERT INTO Vklad (id_operace, datum, castka, cislo_dokladu, id_zamestnance, iban, cislo_klienta) 
VALUES (4, DATE '2001-01-05', 2000.00, 'DOKLAD1003', 4, 'CZ6666555544443333222211', 4);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (5, DATE '2001-01-01', 500.00, 20.00, 1, 'CZ1234567890123456789012', 2);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (6, DATE '2001-01-03', 700.00, 15.00, 2, 'CZ9876543210987654321098', 2);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (7, DATE '2001-01-04', 1200.00, 10.00, 3, 'CZ1111222233334444555566', 3);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (8, DATE '2001-01-05', 400.00, 5.00, 4, 'CZ6666555544443333222211', 4);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (20, DATE '2001-01-05', 200.00, 5.00, 3, 'CZ6666555544443333222211', 4);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (21, DATE '2001-01-05', 500.00, 5.00, 2, 'CZ6666555544443333222211', 4);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (22, DATE '2001-01-05', 100.00, 5.00, 1, 'CZ6666555544443333222211', 4);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (23, DATE '2001-01-05', 100.00, 5.00, 1, 'CZ6666555544443333222211', 4);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (10, DATE '2001-01-01', 1000.00, 20.00, 1, 'CZ1234567890123456789012', 2);

INSERT INTO Vyber (id_operace, datum, castka, poplatek, id_zamestnance, iban, cislo_klienta) 
VALUES (11, DATE '2001-01-03', 5000.00, 15.00, 5, 'CZ9876543210987654321098', 4);

INSERT INTO Prevod (id_operace, datum, castka, iban_ciloveho, var_symbol, cislo_ciloveho_uctu, id_zamestnance, iban, cislo_klienta) 
VALUES (9, DATE '2001-01-02', 2500.00, 'CZ9876543210987654321098', '2026001', '9876543210', 1, 'CZ1234567890123456789012', 1);


--1. spojeni dvou tabulek
-- vypis vsech klientu a uctu ktere vlastni
SELECT K.jmeno, K.prijmeni, U.iban
FROM Klient K, Ucet U
WHERE K.cislo_klienta = U.cislo_klienta;

--2. spojeni dvou tabulek
-- vypis vkladu a jaky pracovnik je provedl
SELECT P.jmeno, P.prijmeni, V.castka, V.datum 
FROM Vklad V
JOIN Pracovnik P ON V.id_zamestnance=P.id_zamestnance;


--1. spojeni tri tabulek
--podrobnosti vsech vyberu z bankomat, obsahuje jmeno, prijmeni, datum, castka, poplaten, iban, mena
SELECT K.jmeno, K.prijmeni, V.datum, V.castka, V.poplatek, U.iban, U.mena 
FROM Vyber V
JOIN Klient K ON V.cislo_klienta=K.cislo_klienta
JOIN Ucet U ON V.iban=U.iban;

--1.GROUP BY
-- kolik vybrali celkove jednotlivy uzivatele 
SELECT K.jmeno, K.prijmeni, V.cislo_klienta, SUM(V.castka) vybrano_celkem
FROM Vyber V, Klient K
WHERE K.cislo_klienta = V.cislo_klienta
GROUP BY V.cislo_klienta, K.jmeno, K.prijmeni;

--2.GROUP BY
--pocet uctu na kazdeho uzivatele
SELECT K.jmeno, K.prijmeni, K.cislo_klienta, COUNT(U.iban) AS pocet_uctu
FROM Klient K
JOIN Ucet U ON K.cislo_klienta = U.cislo_klienta
GROUP BY K.cislo_klienta, K.jmeno, K.prijmeni;

--EXISTS
--vypis uzivatelu, kteri provedli aspon jeden prevod
SELECT K.jmeno, K.prijmeni
FROM Klient K
WHERE EXISTS (SELECT *
              FROM Prevod P
              WHERE P.cislo_klienta=K.cislo_klienta);
              
--IN
--vybery realizovane na pobocce 'Ostrava-Jih'
SELECT V.id_operace, V.castka
FROM Vyber V
WHERE  V.id_zamestnance IN 
                            (SELECT P.id_zamestnance
                            FROM Pracovnik P
                            WHERE P.pobocka='Ostrava-Jih');



-- trigger na update zustatku na uctu pri vkladu
CREATE OR REPLACE TRIGGER pricti_k_zustatku_po_vkladu
BEFORE INSERT ON Vklad
FOR EACH ROW
BEGIN

    IF :new.castka <= 0 then
        RAISE_APPLICATION_ERROR(-20001, 'Castka musi byt vetsi nez 0.');
    END IF;

    IF :new.datum > SYSDATE then
        RAISE_APPLICATION_ERROR(-20002, 'Datum, nesmi byt v budoucnosti.');
    END IF;

    UPDATE Ucet
    SET zustatek = zustatek + :new.castka
    WHERE iban=:new.iban;
END;
/
--demonstrace triggeru
SELECT iban, zustatek FROM Ucet WHERE iban = 'CZ1234567890123456789012';
--vklad
INSERT INTO Vklad (id_operace, datum, castka, id_zamestnance, iban, cislo_klienta)
VALUES (12, DATE '2026-04-25', 500.00,  1, 'CZ1234567890123456789012', 1);
--vypsani aktualizovaneho zustatku
SELECT iban, zustatek FROM Ucet WHERE iban = 'CZ1234567890123456789012';


-- trigger smazat lze jen pracovnika, ktery neprovedl zadanou transakci
CREATE OR REPLACE TRIGGER smazani_pracovnika
BEFORE DELETE ON Pracovnik
FOR EACH ROW
DECLARE
    pocet_vkladu INTEGER := 0;
    pocet_vyberu INTEGER := 0;
    pocet_prevodu INTEGER := 0;
BEGIN
    SELECT COUNT(*)
    INTO pocet_vkladu
    FROM Vklad
    WHERE id_zamestnance = :old.id_zamestnance;

    SELECT COUNT(*)
    INTO pocet_vyberu
    FROM Vyber
    WHERE id_zamestnance = :old.id_zamestnance;

    SELECT COUNT(*)
    INTO pocet_prevodu
    FROM Prevod
    WHERE id_zamestnance = :old.id_zamestnance;

    IF pocet_vkladu > 0 OR pocet_vyberu > 0 OR pocet_prevodu > 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Pracovnika nelze smazat');
    END IF;
END;
/

-- smazani pracovnika bez operaci
INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice, sluzeb_kontakt)
VALUES (33, 'Testovaci', 'Typek', '+420999888777', 'Brno', '900101/1111', 'Pokladnik', '+420800999111');

DELETE FROM Pracovnik
WHERE id_zamestnance = 33;

-- smazani pracaovnika s operacemi
INSERT INTO Pracovnik (id_zamestnance, jmeno, prijmeni, tel_cislo, pobocka, rodne_cislo, pozice, sluzeb_kontakt)
VALUES (44, 'Testovaci', 'Typka', '+420999888776', 'Brno', '900101/1112', 'Pokladnik', '+420800999112');

INSERT INTO Vklad (id_operace, datum, castka, cislo_dokladu, id_zamestnance, iban, cislo_klienta)
VALUES (13, DATE '2026-04-25', 250.00, 'DOKLAD2002', 44, 'CZ1234567890123499999012', 1);

DELETE FROM Pracovnik
WHERE id_zamestnance = 44;

--procedura, ktera provede prevod, tzn. zkontroluje ibany, castku a aktualizuje ceny
CREATE OR REPLACE PROCEDURE proved_prevod(
    iban_zdroj IN Ucet.iban%TYPE,
    iban_cil in Ucet.iban%TYPE,
    obnos IN Ucet.zustatek%TYPE)
IS prostredky Ucet.zustatek%TYPE;
BEGIN
    IF obnos <= 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Castka musi byt vetsi nez 0');
    END iF;

    IF iban_zdroj = iban_cil THEN
        RAISE_APPLICATION_ERROR(-20005, 'Zdrojovy ucet nesmi byt zaroven i cilovy');
    END IF;

    SELECT zustatek
    INTO prostredky
    FROM Ucet
    WHERE iban = iban_zdroj;

    IF prostredky < obnos THEN
        RAISE_APPLICATION_ERROR(-20006, 'Nedostatek prostredku na uctu');
    END IF;

    UPDATE Ucet
    SET zustatek = zustatek - obnos
    WHERE iban=iban_zdroj;

    UPDATE Ucet
    SET zustatek = zustatek + obnos
    WHERE iban=iban_cil;

EXCEPTION
  WHEN no_data_found THEN
    RAISE_APPLICATION_ERROR(-20007, 'Nenasel se cilovy nebo zdrojovy ucet');

END;
/

-- demostrace prevodu
SELECT iban, zustatek
FROM Ucet
WHERE iban IN ('CZ1234567890123456789012', 'CZ9876543210987654321098');

BEGIN
    proved_prevod('CZ1234567890123456789012', 'CZ9876543210987654321098', 1000);
END;
/

SELECT iban, zustatek
FROM Ucet
WHERE iban IN ('CZ1234567890123456789012', 'CZ9876543210987654321098');


-- procedura ktera vypise vsechny transakce uctu
CREATE OR REPLACE PROCEDURE vypis_transakce_klienta(c_klienta IN Klient.cislo_klienta%TYPE)
IS
    CURSOR cursor_transakce IS 
        SELECT datum, castka, 'VKLAD' AS typ_operace
        FROM Vklad
        WHERE cislo_klienta = c_klienta

        UNION ALL

        SELECT datum, castka, 'VYBER' AS typ_operace
        FROM Vyber
        WHERE cislo_klienta = c_klienta

        UNION ALL

        SELECT datum, castka, 'PREVOD' AS typ_operace
        FROM Prevod
        WHERE cislo_klienta = c_klienta
        ORDER BY datum;

BEGIN
    FOR zaznam IN cursor_transakce LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Datum: ' || TO_CHAR(zaznam.datum, 'DD.MM.YYYY') ||
            ', typ: ' || zaznam.typ_operace ||
            ', castka: ' || zaznam.castka);
    END LOOP;
END;
/

--demonstrace 
BEGIN
    vypis_transakce_klienta(1);
END;
/


--demonstrace explain planu pred optimalizaci
EXPLAIN PLAN FOR
SELECT P.pobocka, SUM(V.castka) AS celkem_vybery
FROM Vyber V
JOIN Pracovnik P ON V.id_zamestnance = P.id_zamestnance
GROUP BY P.pobocka;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

--index pro sloupec id_zamestnance
CREATE INDEX index_vyber_id_zamestnance
ON Vyber(id_zamestnance);

-- demonstrace opimalizace
EXPLAIN PLAN FOR
SELECT P.pobocka, SUM(V.castka) AS celkem_vybery
FROM Vyber V
JOIN Pracovnik P ON V.id_zamestnance = P.id_zamestnance
GROUP BY P.pobocka;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);


-- Rozrazeni klientu na zaklade poctu jejich operaci na aktivni a mene aktivni
WITH Vklady AS (
    SELECT cislo_klienta, COUNT(*) AS pocet, SUM(castka) AS castka
    FROM Vklad
    GROUP BY cislo_klienta
),
Vybery AS (
    SELECT cislo_klienta, COUNT(*) AS pocet, SUM(castka) AS castka
    FROM Vyber
    GROUP BY cislo_klienta
),
Prevody AS (
    SELECT cislo_klienta, COUNT(*) AS pocet, SUM(castka) AS castka
    FROM Prevod
    GROUP BY cislo_klienta
)
SELECT
    K.cislo_klienta,
    K.jmeno,
    K.prijmeni,
    COALESCE(VK.pocet, 0) AS pocet_vkladu,
    COALESCE(VB.pocet, 0) AS pocet_vyberu,
    COALESCE(PR.pocet, 0) AS pocet_prevodu,
    COALESCE(VK.pocet, 0) + COALESCE(VB.pocet, 0) + COALESCE(PR.pocet, 0) AS celkem_operaci,
    COALESCE(VK.castka, 0) + COALESCE(VB.castka, 0) + COALESCE(PR.castka, 0) AS celkova_castka,
    CASE
        WHEN COALESCE(VK.pocet, 0) + COALESCE(VB.pocet, 0) + COALESCE(PR.pocet, 0) > 2 THEN 'Aktivni klient'
        ELSE 'Malo aktivni klient'
    END AS aktivita
FROM Klient K
LEFT JOIN Vklady VK ON K.cislo_klienta = VK.cislo_klienta
LEFT JOIN Vybery VB ON K.cislo_klienta = VB.cislo_klienta
LEFT JOIN Prevody PR ON K.cislo_klienta = PR.cislo_klienta
ORDER BY celkem_operaci DESC;

--udeleni prav
GRANT SELECT, INSERT, DELETE ON Klient    TO xkonecd00;
GRANT SELECT, INSERT, DELETE ON Pracovnik TO xkonecd00;
GRANT SELECT, INSERT, DELETE ON Ucet      TO xkonecd00;
GRANT SELECT, INSERT, DELETE ON Disponuje TO xkonecd00;
GRANT SELECT, INSERT, DELETE ON Vklad     TO xkonecd00;
GRANT SELECT, INSERT, DELETE ON Vyber     TO xkonecd00;
GRANT SELECT, INSERT, DELETE ON Prevod    TO xkonecd00;


SELECT cislo_klienta, celkovy_zustatek 
FROM xkonecd00.MV_Zustatky;

-- xmacekd00 prida dalsi ucet k jednomu z klientu
INSERT INTO Ucet (iban, typ, zustatek, mena, cislo_uctu, cislo_klienta)
VALUES ('CZ2222333344445555666677', 'Bezny', 30000.00, 'CZK', '2222333344', 1);

-- xkonecd00 stale vidi starou tabulku
SELECT cislo_klienta, celkovy_zustatek 
FROM xkonecd00.MV_Zustatky;

-- xmacekd00 commitnul zmeny
COMMIT;

-- xkonecd00 vidi zmeny
SELECT cislo_klienta, celkovy_zustatek 
FROM xkonecd00.MV_Zustatky;

DELETE FROM Ucet WHERE iban = 'CZ2222333344445555666677';
COMMIT;



-- materializovany pohled, musi byt spusteno pod xkonecd00
DROP MATERIALIZED VIEW MV_Zustatky;

CREATE MATERIALIZED VIEW MV_Zustatky
REFRESH ON COMMIT AS
    SELECT K.cislo_klienta, K.jmeno, K.prijmeni, K.mesto, COUNT(U.iban) AS pocet_uctu, SUM(U.zustatek) AS celkovy_zustatek
    FROM xmacekd00.Klient K
    JOIN xmacekd00.Ucet U ON K.cislo_klienta = U.cislo_klienta
    GROUP BY K.cislo_klienta, K.jmeno, K.prijmeni, K.mesto;

SELECT * FROM MV_Zustatky ORDER BY celkovy_zustatek DESC;

GRANT SELECT ON MV_Zustatky TO xmacekd00;

