-- ============================================================================
-- KASULIKUD VAATED / USEFUL VIEWS
-- ============================================================================

-- Viimased turuhinnad (Latest market prices)
CREATE OR REPLACE VIEW v_viimased_hinnad AS
SELECT DISTINCT ON (fb.finantsvara_id)
  fb.finantsvara_id,
  f.nimi AS vara_nimi,
  f.isin,
  fb.kaubeldava_ticker AS ticker,
  b.nimi AS bors_nimi,
  t.hind AS viimane_hind,
  t.vaatlemise_aeg AS hinna_aeg,
  v.kood AS valuuta
FROM finantsvara_borsil fb
JOIN finantsvara f ON fb.finantsvara_id = f.finantsvara_id
JOIN bors b ON fb.bors_id = b.bors_id
LEFT JOIN turuhind t ON fb.finantsvara_borsil_id = t.finantsvara_borsil_id
LEFT JOIN valuuta v ON t.valuuta_id = v.valuuta_id
WHERE f.on_aktiivne = true
ORDER BY fb.finantsvara_id, t.vaatlemise_aeg DESC NULLS LAST;

COMMENT ON VIEW v_viimased_hinnad IS 'Näitab viimased turuhindad iga väärtpaberi kohta';

-- Avatud positsioonid turuväartusega (Open positions with market value)
CREATE OR REPLACE VIEW v_avatud_positsioonid AS
SELECT 
  fp.finantsvara_portfellis_id,
  p.portfell_id,
  p.nimi AS portfelli_nimi,
  k.kasutajanimi,
  i.nimi AS omaniku_nimi,
  f.finantsvara_id,
  f.nimi AS vara_nimi,
  f.isin,
  vt.nimi AS vara_tyyp,
  fp.kogus,
  fp.keskmine_soetushind,
  (fp.kogus * fp.keskmine_soetushind) AS soetusvaartus,
  vh.viimane_hind AS turuhind,
  (fp.kogus * COALESCE(vh.viimane_hind, 0)) AS turuvaartus,
  ((fp.kogus * COALESCE(vh.viimane_hind, 0)) - (fp.kogus * fp.keskmine_soetushind)) AS realiseerimata_kasum,
  CASE 
    WHEN fp.keskmine_soetushind > 0 AND vh.viimane_hind IS NOT NULL
    THEN (((fp.kogus * vh.viimane_hind) - (fp.kogus * fp.keskmine_soetushind)) / (fp.kogus * fp.keskmine_soetushind) * 100)
    ELSE 0 
  END AS kasum_protsent,
  vh.valuuta,
  fp.esimese_ostu_aeg,
  fp.viimase_ostu_aeg
FROM finantsvara_portfellis fp
JOIN portfell p ON fp.portfell_id = p.portfell_id
JOIN kasutaja k ON p.kasutaja_id = k.kasutaja_id
JOIN isik i ON k.isiku_id = i.isiku_id
JOIN finantsvara f ON fp.finantsvara_id = f.finantsvara_id
JOIN vara_tyyp vt ON f.varatyyp_id = vt.varatyyp_id
LEFT JOIN v_viimased_hinnad vh ON fp.finantsvara_id = vh.finantsvara_id
WHERE fp.kogus > 0
ORDER BY turuvaartus DESC NULLS LAST;

COMMENT ON VIEW v_avatud_positsioonid IS 'Kõik avatud positsioonid koos turuväärtuse ja kasumiga';

-- Portfelli kokkuvõte (Portfolio summary)
CREATE OR REPLACE VIEW v_portfelli_kokkuvote AS
SELECT 
  p.portfell_id,
  p.nimi AS portfelli_nimi,
  k.kasutajanimi,
  i.nimi AS omaniku_nimi,
  COUNT(DISTINCT fp.finantsvara_id) FILTER (WHERE fp.kogus > 0) AS varade_arv,
  COALESCE(SUM(fp.kogus * fp.keskmine_soetushind), 0) AS kogu_soetus,
  COALESCE(SUM(fp.kogus * vh.viimane_hind), 0) AS kogu_turuvaartus,
  COALESCE(SUM((fp.kogus * vh.viimane_hind) - (fp.kogus * fp.keskmine_soetushind)), 0) AS kogu_realiseerimata_kasum,
  CASE 
    WHEN SUM(fp.kogus * fp.keskmine_soetushind) > 0 
    THEN (SUM((fp.kogus * vh.viimane_hind) - (fp.kogus * fp.keskmine_soetushind)) / 
          SUM(fp.kogus * fp.keskmine_soetushind) * 100)
    ELSE 0 
  END AS tootlus_protsent,
  v.kood AS pohivaluuta,
  p.riski_tase,
  p.on_aktiivne
FROM portfell p
JOIN kasutaja k ON p.kasutaja_id = k.kasutaja_id
JOIN isik i ON k.isiku_id = i.isiku_id
JOIN valuuta v ON p.pohivaluuta_id = v.valuuta_id
LEFT JOIN finantsvara_portfellis fp ON p.portfell_id = fp.portfell_id AND fp.kogus > 0
LEFT JOIN v_viimased_hinnad vh ON fp.finantsvara_id = vh.finantsvara_id
WHERE p.on_aktiivne = true
GROUP BY p.portfell_id, p.nimi, k.kasutajanimi, i.nimi, v.kood, p.riski_tase, p.on_aktiivne;

COMMENT ON VIEW v_portfelli_kokkuvote IS 'Portfellide kokkuvõte perekonnale';

-- Perekonna kogu vara (Total family wealth)
CREATE OR REPLACE VIEW v_perekonna_varandus AS
SELECT 
  COUNT(DISTINCT p.portfell_id) AS portfellide_arv,
  COUNT(DISTINCT k.kasutaja_id) AS kasutajate_arv,
  COUNT(DISTINCT fp.finantsvara_id) FILTER (WHERE fp.kogus > 0) AS unikaalsete_varade_arv,
  COALESCE(SUM(fp.kogus * fp.keskmine_soetushind), 0) AS kogu_investeeritud,
  COALESCE(SUM(fp.kogus * vh.viimane_hind), 0) AS kogu_turuvaartus,
  COALESCE(SUM((fp.kogus * vh.viimane_hind) - (fp.kogus * fp.keskmine_soetushind)), 0) AS kogu_kasum,
  CASE 
    WHEN SUM(fp.kogus * fp.keskmine_soetushind) > 0 
    THEN (SUM((fp.kogus * vh.viimane_hind) - (fp.kogus * fp.keskmine_soetushind)) / 
          SUM(fp.kogus * fp.keskmine_soetushind) * 100)
    ELSE 0 
  END AS keskmine_tootlus_protsent
FROM portfell p
JOIN kasutaja k ON p.kasutaja_id = k.kasutaja_id
LEFT JOIN finantsvara_portfellis fp ON p.portfell_id = fp.portfell_id AND fp.kogus > 0
LEFT JOIN v_viimased_hinnad vh ON fp.finantsvara_id = vh.finantsvara_id
WHERE p.on_aktiivne = true;

COMMENT ON VIEW v_perekonna_varandus IS 'Kogu perekonna vara kokkuvõte';

-- Tehingute ajalugu (Transaction history)
CREATE OR REPLACE VIEW v_tehingute_ajalugu AS
SELECT 
  t.tehing_id,
  t.tehingu_tegemise_aeg,
  p.nimi AS portfell,
  i.nimi AS omanik,
  f.nimi AS vara,
  f.isin,
  tt.nimi AS tehingu_tyyp,
  t.kogus,
  t.yhiku_hind,
  (ABS(t.kogus) * t.yhiku_hind) AS summa,
  t.vahendustasu,
  v.kood AS valuuta,
  m.nimi AS maakler,
  t.staatus,
  t.komentaar
FROM tehing t
JOIN portfell p ON t.portfell_id = p.portfell_id
JOIN kasutaja k ON p.kasutaja_id = k.kasutaja_id
JOIN isik i ON k.isiku_id = i.isiku_id
JOIN finantsvara f ON t.finantsvara_id = f.finantsvara_id
LEFT JOIN tehingu_tyyp tt ON t.tehingu_tyyp_id = tt.tehingu_tyyp_id
JOIN valuuta v ON t.valuuta_id = v.valuuta_id
JOIN maakler m ON t.maakler_id = m.maakler_id
ORDER BY t.tehingu_tegemise_aeg DESC;

COMMENT ON VIEW v_tehingute_ajalugu IS 'Kõik tehingud kronoloogilises järjekorras';

