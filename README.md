# Oracle SQL Database Design

Tento repozitář obsahuje školní projekt zaměřený na návrh a implementaci relační databáze v prostředí **Oracle SQL / PL/SQL**. Projekt řeší databázový systém pro bankovní prostředí, kde se evidují klienti, bankovní účty, pracovníci banky a jednotlivé operace jako vklady, výběry a převody.

Cílem projektu bylo projít celý proces návrhu databáze — od datového modelu a případů užití až po implementaci schématu, SQL dotazy, triggery, uložené procedury, indexy, přístupová práva a materializovaný pohled.

## Využití AI
Toto README bylo vygenerováno umělou inteligencí a zkontrolováno autory (README nebylo součástí zadání). Pro řešení projektu nebyla použita umělá inteligence.

## Obsah projektu

Repozitář obsahuje:

- návrh datového modelu a případů užití,
- SQL skript pro vytvoření databázového schématu,
- ukázková data,
- dotazy nad databází,
- PL/SQL triggery,
- uložené procedury,
- index a ukázku optimalizace pomocí `EXPLAIN PLAN`,
- přístupová práva pro druhého uživatele,
- materializovaný pohled.

## Téma databáze

Projekt modeluje jednoduchý informační systém banky.

V systému vystupují zejména tyto entity:

- klient,
- bankovní účet,
- pracovník banky,
- vklad,
- výběr,
- převod,
- vztah disponenta k účtu.

Klient může vlastnit více účtů a zároveň může být disponentem dalších účtů. Účet má vždy jednoho vlastníka, ale může mít více disponentů. Bankovní pracovník provádí operace na žádost klienta a každá operace je svázána s konkrétním účtem.

Součástí návrhu je také generalizace/specializace operací. Obecný koncept operace je v relačním schématu převeden do samostatných tabulek pro konkrétní typy operací: `Vklad`, `Vyber` a `Prevod`.

## Datový model

Datový model a model případů užití jsou zpracovány v PDF dokumentu.

Model popisuje základní strukturu systému, vztahy mezi entitami a hlavní případy užití. Pracovník banky může například vytvářet a upravovat klienty, zakládat účty, přidávat disponenty a provádět vklady, výběry nebo převody. Plánovač systému zajišťuje vytváření a odesílání výpisů klientům. :contentReference[oaicite:0]{index=0}

## Implementované databázové objekty

SQL skript vytváří tyto hlavní tabulky:

- `Klient`
- `Pracovnik`
- `Ucet`
- `Disponuje`
- `Vklad`
- `Vyber`
- `Prevod`

Databáze obsahuje také integritní omezení, například primární klíče, cizí klíče a `CHECK` omezení. U účtu je kontrolován formát IBANu pomocí regulárního výrazu.

Primární klíč klienta je generován automaticky pomocí identity sloupce.

## SQL dotazy

Projekt obsahuje několik ukázkových dotazů nad databází, například:

- výpis klientů a účtů, které vlastní,
- výpis vkladů a pracovníků, kteří je provedli,
- přehled výběrů včetně klienta, účtu a měny,
- agregované součty výběrů podle klientů,
- počet účtů jednotlivých klientů,
- výpis klientů, kteří provedli alespoň jeden převod,
- výběry provedené pracovníky z konkrétní pobočky.

Dotazy využívají spojení více tabulek, agregační funkce, `GROUP BY`, `EXISTS` i `IN` s vnořeným selectem.

## Triggery

V projektu jsou vytvořeny dva databázové triggery:

### `pricti_k_zustatku_po_vkladu`

Trigger automaticky navýší zůstatek účtu po vložení nového záznamu do tabulky `Vklad`.

### `smazani_pracovnika`

Trigger omezuje smazání pracovníka banky. Pracovníka lze odstranit pouze v případě, že není navázán na provedené operace.

## Uložené procedury

Projekt obsahuje dvě uložené procedury:

### `proved_prevod`

Procedura provede převod mezi účty. Kontroluje existenci účtů, výši částky a následně upravuje zůstatky.

### `vypis_transakce_klienta`

Procedura vypíše transakce konkrétního klienta. Využívá kurzor a demonstruje práci s PL/SQL výstupem pomocí `DBMS_OUTPUT`.

## Optimalizace dotazu

Součástí projektu je také ukázka optimalizace databázového dotazu.

Nejprve je proveden `EXPLAIN PLAN` nad dotazem bez indexu. Poté je vytvořen index:

```sql
CREATE INDEX index_vyber_id_zamestnance
ON Vyber(id_zamestnance);
