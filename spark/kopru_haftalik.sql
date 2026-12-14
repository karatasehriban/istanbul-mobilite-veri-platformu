
-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma

-- Adım 1. Haftalık tabloyu oluştur
CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT
    b.kopru,
    b.tarih,
    b.saat,
    b.ort_arac,
    g.ort_arac AS gecen_hafta,
    ROUND(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
    ON b.kopru = g.kopru
    AND b.saat = g.saat
    AND g.tarih = date_sub(b.tarih, 7);

-- Adım 2. Saat 03.00'te en çok değişen köprü
SELECT
    kopru,
    ROUND(AVG(ABS(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;

-- Performans notu

-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti?
-- Cevap: Spark BroadcastHashJoin yöntemini seçmiştir.
-- Plan çıktısında BroadcastHashJoin satırında görülmüştür.
-- Küçük boyutlu veri tarafı diğer işlemcilere yayınlanarak
-- JOIN işlemi gerçekleştirilir.

-- 2. Kaç dosya? Partition ekler miydiniz?
-- Cevap: Tablo 1 dosyadan oluşmaktadır.
-- Ortalama dosya boyutu 258,8 KB'dır.
-- Veri hacmi küçük olduğu için partition eklemezdim.

-- 3. Gece trafiğine hangi köprüde en az güvenilebilir?
-- Cevap: Yavuz Sultan Selim Köprüsü.
-- Ortalama mutlak trafik değişimi 13,1'dir.