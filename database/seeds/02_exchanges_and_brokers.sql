-- ============================================================================
-- BÖRSID JA MAAKLERID / EXCHANGES AND BROKERS
-- ============================================================================
-- Populaarsed börsid ja maaklerid
-- ============================================================================

BEGIN;

-- Populaarsed börsid (Common exchanges)
-- Note: Requires currencies to be seeded first
INSERT INTO bors (nimi, riigi_kood, koduleht, on_aktiivne, valuuta_id) VALUES
  ('NASDAQ', 'US', 'https://www.nasdaq.com', true, (SELECT valuuta_id FROM valuuta WHERE kood = 'USD')),
  ('NYSE', 'US', 'https://www.nyse.com', true, (SELECT valuuta_id FROM valuuta WHERE kood = 'USD')),
  ('Tallinna Börs', 'EE', 'https://nasdaqbaltic.com', true, (SELECT valuuta_id FROM valuuta WHERE kood = 'EUR')),
  ('Stockholmi Börs', 'SE', 'https://www.nasdaqomxnordic.com', true, (SELECT valuuta_id FROM valuuta WHERE kood = 'SEK')),
  ('London Stock Exchange', 'GB', 'https://www.londonstockexchange.com', true, (SELECT valuuta_id FROM valuuta WHERE kood = 'GBP'))
ON CONFLICT DO NOTHING;

-- Populaarsed maaklerid (Common brokers in Estonia)
INSERT INTO maakler (nimi, koduleht, kontakt_email, standard_komisjonitasu, on_aktiivne) VALUES
  ('LHV Pank', 'https://www.lhv.ee', 'info@lhv.ee', 0.20, true),
  ('Swedbank', 'https://www.swedbank.ee', 'info@swedbank.ee', 0.30, true),
  ('SEB Pank', 'https://www.seb.ee', 'info@seb.ee', 0.25, true),
  ('Interactive Brokers', 'https://www.interactivebrokers.com', 'info@ibkr.com', 0.005, true)
ON CONFLICT DO NOTHING;

COMMIT;

