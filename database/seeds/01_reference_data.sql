-- ============================================================================
-- PÕHIANDMED / REFERENCE DATA (Seed Data)
-- ============================================================================
-- This file contains initial reference data for the database
-- Safe to run multiple times (uses ON CONFLICT)
-- ============================================================================

BEGIN;

-- Valuutad (Currencies)
INSERT INTO valuuta (kood, nimi, symb, on_aktiivne) VALUES
  ('EUR', 'Euro', '€', true),
  ('USD', 'USA dollar', '$', true),
  ('GBP', 'Suurbritannia nael', '£', true),
  ('SEK', 'Rootsi kroon', 'kr', true),
  ('NOK', 'Norra kroon', 'kr', true)
ON CONFLICT (kood) DO NOTHING;

-- Vara tüübid (Asset types)
INSERT INTO vara_tyyp (kood, nimi, kirjeldus) VALUES
  ('AKTSIA', 'Aktsia', 'Ettevõtte aktsia'),
  ('ETF', 'ETF', 'Börsil kaubeldav fond'),
  ('VOLAKIRI', 'Võlakiri', 'Võlakiri'),
  ('FOND', 'Fond', 'Investeerimisfond'),
  ('SULARAHA', 'Sularaha', 'Rahapositsioon')
ON CONFLICT (kood) DO NOTHING;

-- Tehingu tüübid (Transaction types)
INSERT INTO tehingu_tyyp (nimi, kirjeldus) VALUES
  ('Ost', 'Väärtpaberite ostmine'),
  ('Müük', 'Väärtpaberite müük'),
  ('Ülekanne sisse', 'Väärtpaberite sissekanne'),
  ('Ülekanne välja', 'Väärtpaberite väljakanne'),
  ('Dividend', 'Dividendi maksmine'),
  ('Split', 'Aktsiate split')
ON CONFLICT (nimi) DO NOTHING;

-- Tulu tüübid (Income types)
INSERT INTO tulu_tyyp (nimi, kirjeldus) VALUES
  ('Dividend', 'Aktsiate dividendid'),
  ('Intress', 'Võlakirjade intressid'),
  ('Kapitalikasum', 'Müügist saadud kasum'),
  ('Kapitalikahjum', 'Müügist saadud kahjum')
ON CONFLICT (nimi) DO NOTHING;

-- Maksu tüübid (Tax types - Estonian)
INSERT INTO maksu_tyyp (nimi, maksumaar, kirjeldus) VALUES
  ('Tulumaks', 20.00, 'Eesti tulumaks (20%)'),
  ('Kinnipeetav maks', 15.00, 'Välisriigi kinnipeetav maks')
ON CONFLICT (nimi) DO NOTHING;

-- Kasutajagrupid (User groups)
INSERT INTO kasutajagrupp (nimi, kirjeldus) VALUES
  ('Administraatorid', 'Täielikud õigused'),
  ('Perekond', 'Vaatamis- ja redigeerimisõigused')
ON CONFLICT (nimi) DO NOTHING;

-- Tegevused (Actions)
INSERT INTO tegevus (nimi, kirjeldus) VALUES
  ('Vaata portfelli', 'Portfelli vaatamine'),
  ('Muuda portfelli', 'Portfelli muutmine'),
  ('Lisa tehing', 'Tehingu lisamine'),
  ('Kustuta tehing', 'Tehingu kustutamine'),
  ('Vaata aruandeid', 'Aruannete vaatamine')
ON CONFLICT (nimi) DO NOTHING;

COMMIT;

