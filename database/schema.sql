-- ============================================================================
-- PEREKONNA PORTFELLIHALDUS - Family Portfolio Management
-- Database Schema
-- ============================================================================
-- Eesmärk: Kahe inimese portfellide jälgimine (sina + abikaasa)
-- Mastaap: Väike (10-100 tehingut aastas)
-- Paigaldus: Kodune server
-- ============================================================================

-- Luba UUID tugi
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- PÕHIANDMED / REFERENCE DATA
-- ============================================================================

-- Valuutad (EUR, USD, jne)
CREATE TABLE valuuta (
  valuuta_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  kood VARCHAR(3) NOT NULL UNIQUE,
  nimi VARCHAR(50) NOT NULL,
  symb VARCHAR(5),
  on_aktiivne BOOLEAN NOT NULL DEFAULT true,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Vara tüübid (aktsia, ETF, võlakiri, jne)
CREATE TABLE vara_tyyp (
  varatyyp_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  kood VARCHAR(20) NOT NULL UNIQUE,
  nimi VARCHAR(50) NOT NULL,
  kirjeldus VARCHAR(255),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Börsid (NASDAQ, NYSE, Tallinna börs, jne)
CREATE TABLE bors (
  bors_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(50) NOT NULL,
  riigi_kood VARCHAR(3),
  koduleht VARCHAR(255),
  on_aktiivne BOOLEAN NOT NULL DEFAULT true,
  valuuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_bors_active ON bors(on_aktiivne) WHERE on_aktiivne = true;

-- ============================================================================
-- FINANTSINSTRUMENDID / FINANCIAL INSTRUMENTS
-- ============================================================================

-- Finantsvara (aktsia, ETF, võlakiri)
CREATE TABLE finantsvara (
  finantsvara_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  isin VARCHAR(15) UNIQUE,
  nimi VARCHAR(100) NOT NULL,
  kirjeldus VARCHAR(512),
  emitent VARCHAR(100),
  on_aktiivne BOOLEAN NOT NULL DEFAULT true,
  varatyyp_id UUID NOT NULL REFERENCES vara_tyyp(varatyyp_id),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_finantsvara_type ON finantsvara(varatyyp_id);
CREATE INDEX idx_finantsvara_active ON finantsvara(on_aktiivne) WHERE on_aktiivne = true;

-- Finantsvara börsil (kus see kaubeldakse)
CREATE TABLE finantsvara_borsil (
  finantsvara_borsil_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  finantsvara_id UUID NOT NULL REFERENCES finantsvara(finantsvara_id),
  bors_id UUID NOT NULL REFERENCES bors(bors_id),
  kaubeldava_ticker VARCHAR(10),
  listimise_kuupaev DATE,
  kaubeldav_valuuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  UNIQUE(finantsvara_id, bors_id)
);

CREATE INDEX idx_finantsvara_borsil_ticker ON finantsvara_borsil(bors_id, kaubeldava_ticker);

-- ============================================================================
-- TURUHINNAD / MARKET PRICES
-- ============================================================================

-- Turuhinnad (päeva lõpu hinnad või reaalajas)
CREATE TABLE turuhind (
  turuhind_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  finantsvara_borsil_id UUID NOT NULL REFERENCES finantsvara_borsil(finantsvara_borsil_id),
  vaatlemise_aeg TIMESTAMPTZ NOT NULL,
  hind NUMERIC(12,4) NOT NULL,
  allikas VARCHAR(100),
  valuuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  UNIQUE(finantsvara_borsil_id, vaatlemise_aeg)
);

CREATE INDEX idx_turuhind_security_time ON turuhind(finantsvara_borsil_id, vaatlemise_aeg DESC);

COMMENT ON TABLE turuhind IS 'Turuhinnad - tavaliselt päeva lõpu hinnad';

-- ============================================================================
-- VALUUTAKURSID / FX RATES
-- ============================================================================

CREATE TABLE valuutakurss (
  valuutakurss_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  laehtevaluuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  sihtvaluuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  aeg TIMESTAMPTZ NOT NULL,
  kurss NUMERIC(12,6) NOT NULL,
  allikas VARCHAR(50),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  CHECK (laehtevaluuta_id != sihtvaluuta_id),
  UNIQUE(laehtevaluuta_id, sihtvaluuta_id, aeg)
);

CREATE INDEX idx_valuutakurss_pair ON valuutakurss(laehtevaluuta_id, sihtvaluuta_id, aeg DESC);

COMMENT ON COLUMN valuutakurss.kurss IS '1 ühik lähtevaluutat = X ühikut sihtvaluutat';

-- ============================================================================
-- KASUTAJAD / USERS
-- ============================================================================

-- Isikud (sina, abikaasa)
CREATE TABLE isik (
  isiku_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(150) NOT NULL,
  isikukood VARCHAR(13) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  telefon VARCHAR(20) NOT NULL,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Kasutajakontod
CREATE TABLE kasutaja (
  kasutaja_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  isiku_id UUID NOT NULL UNIQUE REFERENCES isik(isiku_id),
  kasutajanimi VARCHAR(50) UNIQUE,
  parooli_rasi VARCHAR(255) NOT NULL,
  alates TIMESTAMPTZ NOT NULL DEFAULT now(),
  kuni TIMESTAMPTZ,
  on_aktiivne BOOLEAN NOT NULL DEFAULT true,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_kasutaja_active ON kasutaja(on_aktiivne) WHERE on_aktiivne = true;

-- ============================================================================
-- PORTFELLID / PORTFOLIOS
-- ============================================================================

-- Portfellid (erinevad kontod, näiteks LHV, Swedbank, jne)
CREATE TABLE portfell (
  portfell_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  kasutaja_id UUID NOT NULL REFERENCES kasutaja(kasutaja_id),
  nimi VARCHAR(50) NOT NULL,
  kirjeldus VARCHAR(512),
  riski_tase VARCHAR(20) NOT NULL DEFAULT 'MOODNE',
  on_aktiivne BOOLEAN NOT NULL DEFAULT true,
  pohivaluuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  CHECK (riski_tase IN ('MADAL', 'MOODNE', 'KARGE', 'AGGRESSIIVNE')),
  UNIQUE(kasutaja_id, nimi)
);

CREATE INDEX idx_portfell_kasutaja ON portfell(kasutaja_id);
CREATE INDEX idx_portfell_active ON portfell(on_aktiivne) WHERE on_aktiivne = true;

-- ============================================================================
-- MAAKLERID / BROKERS
-- ============================================================================

CREATE TABLE maakler (
  maakler_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(100) NOT NULL,
  koduleht VARCHAR(100),
  kontakt_email VARCHAR(100),
  standard_komisjonitasu DECIMAL(8,4),
  on_aktiivne BOOLEAN NOT NULL DEFAULT true,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================================
-- TEHINGUD / TRANSACTIONS
-- ============================================================================

-- Tehingu tüübid
CREATE TABLE tehingu_tyyp (
  tehingu_tyyp_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(50) NOT NULL UNIQUE,
  kirjeldus VARCHAR(255),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Tehingud (ostud, müügid)
CREATE TABLE tehing (
  tehing_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfell_id UUID NOT NULL REFERENCES portfell(portfell_id),
  finantsvara_id UUID NOT NULL REFERENCES finantsvara(finantsvara_id),
  maakler_id UUID NOT NULL REFERENCES maakler(maakler_id),
  tehingu_tyyp_id UUID REFERENCES tehingu_tyyp(tehingu_tyyp_id),
  
  tehingu_tegemise_aeg TIMESTAMPTZ NOT NULL,
  kogus NUMERIC(12,6) NOT NULL,
  yhiku_hind NUMERIC(12,4) NOT NULL,
  valuuta_id UUID NOT NULL REFERENCES valuuta(valuuta_id),
  
  vahendustasu NUMERIC(12,4) DEFAULT 0,
  valuutakurss_id UUID REFERENCES valuutakurss(valuutakurss_id),
  
  staatus VARCHAR(50) DEFAULT 'KINNITATUD',
  komentaar VARCHAR(500),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  CHECK (kogus != 0)
);

CREATE INDEX idx_tehing_portfell ON tehing(portfell_id, tehingu_tegemise_aeg DESC);
CREATE INDEX idx_tehing_security ON tehing(finantsvara_id);
CREATE INDEX idx_tehing_date ON tehing(tehingu_tegemise_aeg);

COMMENT ON TABLE tehing IS 'Kõik tehingud (ostud, müügid)';

-- ============================================================================
-- POSITSIOONID PORTFELLIS / POSITIONS
-- ============================================================================

-- Praegused positsioonid portfellis
CREATE TABLE finantsvara_portfellis (
  finantsvara_portfellis_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfell_id UUID NOT NULL REFERENCES portfell(portfell_id),
  finantsvara_id UUID NOT NULL REFERENCES finantsvara(finantsvara_id),
  
  kogus NUMERIC(12,6),
  keskmine_soetushind NUMERIC(12,4),
  esimese_ostu_aeg TIMESTAMPTZ NOT NULL,
  viimase_ostu_aeg TIMESTAMPTZ NOT NULL,
  
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  UNIQUE(portfell_id, finantsvara_id)
);

CREATE INDEX idx_finantsvara_portfellis_portfell ON finantsvara_portfellis(portfell_id);

COMMENT ON TABLE finantsvara_portfellis IS 'Praegused positsioonid - uuendatakse tehingute järgi';

-- ============================================================================
-- TRANSAKTSIOONISEOSED / TRANSACTION LINKS (for cost basis)
-- ============================================================================

CREATE TABLE transaktsiooniseos (
  transaktsiooniseos_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ostu_tehing_id UUID NOT NULL REFERENCES tehing(tehing_id),
  muugi_tehing_id UUID NOT NULL REFERENCES tehing(tehing_id),
  kasutatud_kogus NUMERIC(12,6) NOT NULL,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  
  CHECK (kasutatud_kogus > 0),
  CHECK (ostu_tehing_id != muugi_tehing_id)
);

CREATE INDEX idx_transaktsiooniseos_buy ON transaktsiooniseos(ostu_tehing_id);
CREATE INDEX idx_transaktsiooniseos_sell ON transaktsiooniseos(muugi_tehing_id);

COMMENT ON TABLE transaktsiooniseos IS 'Seob müügitehingud ostutehingutega (FIFO maksuarvestuseks)';

-- ============================================================================
-- TULUD / INCOME
-- ============================================================================

-- Tulu tüübid
CREATE TABLE tulu_tyyp (
  tulu_tyyp_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(50) NOT NULL UNIQUE,
  kirjeldus VARCHAR(255),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Tulud (dividendid, intressid)
CREATE TABLE tulu (
  tulu_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  portfell_id UUID NOT NULL REFERENCES portfell(portfell_id),
  tulu_tyyp_id UUID NOT NULL REFERENCES tulu_tyyp(tulu_tyyp_id),
  finantsvara_id UUID REFERENCES finantsvara(finantsvara_id),
  transaktsiooniseos_id UUID REFERENCES transaktsiooniseos(transaktsiooniseos_id),
  
  summa NUMERIC(12,2) NOT NULL,
  kuupaev DATE NOT NULL,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_tulu_portfell ON tulu(portfell_id, kuupaev DESC);

-- ============================================================================
-- MAKSUD / TAXES
-- ============================================================================

-- Maksu tüübid
CREATE TABLE maksu_tyyp (
  maksu_tyyp_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(50) NOT NULL UNIQUE,
  maksumaar DECIMAL(5,2) NOT NULL,
  kirjeldus VARCHAR(500),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Maksustatud tulud
CREATE TABLE maksustatud_tulu (
  maksustatud_tulu_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tulu_id UUID NOT NULL REFERENCES tulu(tulu_id),
  maksu_tyyp_id UUID NOT NULL REFERENCES maksu_tyyp(maksu_tyyp_id),
  
  kuupaev DATE NOT NULL,
  maksustatav_summa NUMERIC(12,2) NOT NULL,
  kasutatud_maar DECIMAL(5,2) NOT NULL,
  maksu_summa NUMERIC(12,2) NOT NULL,
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================================
-- ÕIGUSED / PERMISSIONS (simplified for family use)
-- ============================================================================

CREATE TABLE kasutajagrupp (
  kasutajagrupp_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(50) NOT NULL UNIQUE,
  kirjeldus VARCHAR(255),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE kasutaja_grupis (
  kasutaja_grupis_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  kasutajagrupp_id UUID NOT NULL REFERENCES kasutajagrupp(kasutajagrupp_id),
  kasutaja_id UUID NOT NULL REFERENCES kasutaja(kasutaja_id),
  alates TIMESTAMPTZ NOT NULL DEFAULT now(),
  kuni TIMESTAMPTZ,
  
  UNIQUE(kasutajagrupp_id, kasutaja_id)
);

CREATE TABLE tegevus (
  tegevus_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nimi VARCHAR(100) NOT NULL UNIQUE,
  kirjeldus VARCHAR(255),
  
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE kasutajagrupi_tegevus (
  kasutajagrupi_tegevus_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  kasutajagrupp_id UUID NOT NULL REFERENCES kasutajagrupp(kasutajagrupp_id),
  tegevus_id UUID NOT NULL REFERENCES tegevus(tegevus_id),
  portfell_id UUID REFERENCES portfell(portfell_id),
  alates TIMESTAMPTZ NOT NULL DEFAULT now(),
  kuni TIMESTAMPTZ,
  
  UNIQUE(kasutajagrupp_id, tegevus_id, portfell_id)
);

-- ============================================================================
-- AUTOMAATSED UPDATED_AT TRIGGERID
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply triggers to tables with updated_at
DROP TRIGGER IF EXISTS trigger_valuuta_updated ON valuuta;
CREATE TRIGGER trigger_valuuta_updated 
  BEFORE UPDATE ON valuuta
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trigger_finantsvara_updated ON finantsvara;
CREATE TRIGGER trigger_finantsvara_updated 
  BEFORE UPDATE ON finantsvara
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trigger_portfell_updated ON portfell;
CREATE TRIGGER trigger_portfell_updated 
  BEFORE UPDATE ON portfell
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trigger_kasutaja_updated ON kasutaja;
CREATE TRIGGER trigger_kasutaja_updated 
  BEFORE UPDATE ON kasutaja
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trigger_isik_updated ON isik;
CREATE TRIGGER trigger_isik_updated 
  BEFORE UPDATE ON isik
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS trigger_finantsvara_portfellis_updated ON finantsvara_portfellis;
CREATE TRIGGER trigger_finantsvara_portfellis_updated 
  BEFORE UPDATE ON finantsvara_portfellis
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

