# Popis projektu

Cílem řešeného projektu je **návrh a implementace relační databáze** na zvolené téma. Projekt se řeší ve **dvoučlenných týmech**. Je možné pokračovat na projektu z předmětu IUS. Pokud se studenti rozhodnou v projektu z IUS nepokračovat, vyberou si příslušné téma ze seznamu témat.

Zvolené téma není potřeba předem hlásit, ale všechny výsledky musí obsahovat **název zvoleného tématu** například jako komentář v SQL skriptech, nebo vyznačený v diagramech či dokumentaci.

Projekt se skládá ze **čtyř částí**, které se odevzdávají ve stanovených termínech do IS VUT.

Všechny SQL skripty musí být určeny pro systém řízení báze dat **Oracle 12c** a musí umožňovat opakované spuštění, tedy odstranění a opětovné vytvoření objektů databáze a jejich dat.

Část projektu s diagramy se odevzdává jako **jeden PDF soubor**. Části projektu se SQL skripty se odevzdávají jednotlivě jako **jeden textový soubor v kódování UTF-8**.

---

## 1. část — Datový model (ERD) a model případů užití

První část obsahuje:

- datový model,
- model případů užití,
- stručný popis datového modelu.

Datový model zachycuje strukturu dat a požadavky na data v databázi. Může být vyjádřen jako:

- UML diagram tříd,
- ER diagram,
- Crow's Foot notace.

Model případů užití má být vyjádřen jako UML diagram případů užití a má reprezentovat požadavky na funkcionalitu aplikace využívající navrženou databázi.

Datový model musí obsahovat alespoň jeden vztah **generalizace/specializace**, tedy například obecnou entitu a její specializovanou podentitu.

Z popisu musí být zřejmý význam jednotlivých entitních a vztahových množin.

---

## 2. část — SQL skript pro vytvoření objektů schématu databáze

Druhá část obsahuje SQL skript, který:

- vytvoří základní objekty databázového schématu,
- vytvoří tabulky,
- definuje integritní omezení,
- definuje primární a cizí klíče,
- naplní tabulky ukázkovými daty.

Schéma databáze musí odpovídat datovému modelu z první části projektu.

### Povinné požadavky

Databázové schéma musí obsahovat alespoň jeden sloupec se speciálním omezením hodnot, například:

- rodné číslo,
- IČ,
- IČPE,
- ISBN,
- ISSN,
- číslo bankovního účtu.

Platnost hodnot má být zajištěna pomocí `CHECK` integritního omezení.

Dále musí být v relační databázi vhodně realizován vztah generalizace/specializace. Zvolený způsob převodu generalizace/specializace do relačního schématu musí být stručně vysvětlen v komentáři SQL kódu.

Skript musí také obsahovat automatické generování hodnot primárního klíče některé tabulky, například pomocí sekvence.

---

## 3. část — SQL skript s dotazy SELECT

Třetí část obsahuje SQL skript, který:

1. vytvoří základní objekty databázového schématu,
2. naplní tabulky ukázkovými daty,
3. provede několik dotazů `SELECT`.

Skript musí obsahovat minimálně **7 dotazů**:

- alespoň 2 dotazy využívající spojení dvou tabulek,
- alespoň 1 dotaz využívající spojení tří tabulek,
- alespoň 2 dotazy s klauzulí `GROUP BY` a agregační funkcí,
- alespoň 1 dotaz obsahující predikát `EXISTS`,
- alespoň 1 dotaz obsahující predikát `IN` s vnořeným selectem.

U každého dotazu musí být v komentáři SQL kódu popsáno, jaká data dotaz hledá a jakou má funkci v aplikaci.

---

## 4. část — SQL skript pro vytvoření pokročilých objektů schématu databáze

Čtvrtá část obsahuje SQL skript, který:

1. vytvoří základní objekty databázového schématu,
2. naplní tabulky ukázkovými daty,
3. vytvoří pokročilé databázové objekty,
4. předvede jejich použití pomocí ukázkových příkazů a dotazů.

### Povinné prvky

Skript musí obsahovat:

- alespoň 2 netriviální databázové triggery včetně jejich předvedení,
- alespoň 2 netriviální uložené procedury včetně jejich předvedení,
- alespoň jedno použití kurzoru,
- alespoň jedno ošetření výjimek,
- alespoň jedno použití proměnné typu `%TYPE` nebo `%ROWTYPE`,
- explicitní vytvoření alespoň jednoho indexu,
- dotaz, na který má vytvořený index vliv,
- alespoň jedno použití `EXPLAIN PLAN`,
- definici přístupových práv pro druhého člena týmu,
- alespoň jeden materializovaný pohled patřící druhému členovi týmu,
- jeden komplexní dotaz `SELECT` využívající `WITH` a `CASE`.

### EXPLAIN PLAN

Použití `EXPLAIN PLAN` musí být provedeno pro dotaz, který obsahuje:

- spojení alespoň dvou tabulek,
- agregační funkci,
- klauzuli `GROUP BY`.

Na obhajobě musí být vysvětleno:

- jak probíhá plán provedení dotazu,
- jaké prostředky jsou použity pro jeho urychlení,
- jak by bylo možné dotaz dále optimalizovat,
- jak se změnil plán po provedené optimalizaci.

Typickým příkladem je:

1. provedení `EXPLAIN PLAN` bez indexu,
2. vytvoření indexu,
3. zopakování `EXPLAIN PLAN`,
4. porovnání výsledků.

---

## Volitelné nadstandardní prvky

Řešení může obsahovat i další prvky nad rámec povinného zadání. Ty mohou být hodnoceny jako nadstandardní.

Příklady nadstandardního řešení:

- klientská aplikace v libovolném programovacím jazyce,
- aplikace odpovídající případům užití z první části projektu,
- ukázky transakčního zpracování,
- ukázka atomicity transakcí,
- ukázka souběžného přístupu více uživatelů,
- ukázka zamykání.

---

## Obhajoba projektu

Součástí čtvrté části je závěrečná obhajoba projektu.

Cílem obhajoby je:

- zdůvodnit prezentované řešení,
- diskutovat zvolené návrhové a implementační postupy,
- prokázat samostatnou práci,
- vysvětlit libovolnou část projektu na požádání.

Doporučuje se připravit si krátké poznámky k obhajobě, zejména k části s `EXPLAIN PLAN`.

Pro ladění PL/SQL kódu lze použít:

```sql
DBMS_OUTPUT.put_line(...);
