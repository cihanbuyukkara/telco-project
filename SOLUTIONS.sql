-- ============================================================
-- SOLUTIONS.sql - Telco Project
-- i2i Systems - Oracle XE
-- ============================================================


-- ============================================================
-- 1.1 'Kobiye Destek' tarifesine abone olan müşterileri listele.
-- ============================================================
-- Bu sorguda CUSTOMERS ve TARIFFS tablolarını TARIFF_ID üzerinden birleştiriyoruz.
-- WHERE koşulunda tarife adını 'Kobiye Destek' olarak filtreliyoruz.
-- Böylece sadece bu tarifeye kayıtlı olan müşterilerin tüm bilgilerini elde ediyoruz.
SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       c.SIGNUP_DATE,
       t.NAME AS TARIFF_NAME
  FROM CUSTOMERS c
  JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
 WHERE t.NAME = 'Kobiye Destek';


-- ============================================================
-- 1.2 'Kobiye Destek' tarifesine abone olan en yeni müşteriyi bul.
-- ============================================================
-- Öncelikle 1.1'deki gibi 'Kobiye Destek' tarifesine sahip müşterileri filtreliyoruz.
-- Ardından SIGNUP_DATE alanına göre azalan sırada (en yeniden en eskiye) sıralıyoruz.
-- FETCH FIRST 1 ROW ONLY ile yalnızca en son kayıt olan tek müşteriyi döndürüyoruz.
SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       c.SIGNUP_DATE,
       t.NAME AS TARIFF_NAME
  FROM CUSTOMERS c
  JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
 WHERE t.NAME = 'Kobiye Destek'
 ORDER BY c.SIGNUP_DATE DESC
 FETCH FIRST 1 ROW ONLY;


-- ============================================================
-- 2.1 Müşteriler arasındaki tarife dağılımını bul.
-- ============================================================
-- CUSTOMERS tablosunu TARIFFS ile birleştirerek her müşterinin hangi tarifede olduğunu belirliyoruz.
-- GROUP BY ile tarife adına göre gruplama yapıp, COUNT fonksiyonu ile her gruptaki müşteri sayısını hesaplıyoruz.
-- Sonuçları müşteri sayısına göre azalan sırada sıralayarak en popüler tarife en üstte görünür.
SELECT t.NAME AS TARIFF_NAME,
       COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
  FROM CUSTOMERS c
  JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
 GROUP BY t.NAME
 ORDER BY CUSTOMER_COUNT DESC;


-- ============================================================
-- 3.1 İlk kayıt olan (en eski tarihli) müşterileri tespit et.
-- ============================================================
-- En erken kayıt tarihini bulmak için alt sorgu (subquery) kullanıyoruz.
-- MIN(SIGNUP_DATE) ile tüm müşteriler arasındaki en eski kayıt tarihini elde ediyoruz.
-- Dış sorguda bu tarihe eşit SIGNUP_DATE değerine sahip tüm müşterileri listeliyoruz;
-- çünkü aynı gün kayıt olan birden fazla müşteri olabilir ve ID sırası tarih sırasını yansıtmayabilir.
SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       c.SIGNUP_DATE
  FROM CUSTOMERS c
 WHERE c.SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS);


-- ============================================================
-- 3.2 En eski müşterilerin şehirlere göre dağılımını bul.
-- ============================================================
-- Önceki sorguda bulduğumuz en eski kayıt tarihine sahip müşterileri tekrar filtreliyoruz.
-- Bu sefer GROUP BY CITY ile şehir bazında gruplama yaparak her şehirde kaç tane erken kayıtlı müşteri olduğunu sayıyoruz.
-- ORDER BY CUSTOMER_COUNT DESC ile en fazla erken müşteriye sahip şehirler en üstte sıralanır.
SELECT c.CITY,
       COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
  FROM CUSTOMERS c
 WHERE c.SIGNUP_DATE = (SELECT MIN(SIGNUP_DATE) FROM CUSTOMERS)
 GROUP BY c.CITY
 ORDER BY CUSTOMER_COUNT DESC;


-- ============================================================
-- 4.1 MONTHLY_STATS tablosunda kaydı eksik olan müşterilerin ID'lerini bul.
-- ============================================================
-- Her müşterinin bu aya ait bir MONTHLY_STATS kaydı olması beklenmektedir.
-- LEFT JOIN kullanarak CUSTOMERS tablosundaki tüm müşterileri MONTHLY_STATS ile eşleştiriyoruz.
-- ms.CUSTOMER_ID IS NULL koşulu ile MONTHLY_STATS'ta karşılığı olmayan, yani kaydı eksik olan müşterileri tespit ediyoruz.
SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY
  FROM CUSTOMERS c
  LEFT JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
 WHERE ms.CUSTOMER_ID IS NULL
 ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 4.2 Eksik kaydı olan müşterilerin şehirlere göre dağılımını bul.
-- ============================================================
-- 4.1'deki mantığı aynı şekilde LEFT JOIN ve IS NULL filtresiyle uyguluyoruz.
-- Bu sefer sonuçları şehir bazında gruplamak için GROUP BY CITY kullanıyoruz.
-- Her şehirdeki eksik kayıtlı müşteri sayısını COUNT ile hesaplayıp, azalan sırada sıralıyoruz.
SELECT c.CITY,
       COUNT(c.CUSTOMER_ID) AS MISSING_COUNT
  FROM CUSTOMERS c
  LEFT JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
 WHERE ms.CUSTOMER_ID IS NULL
 GROUP BY c.CITY
 ORDER BY MISSING_COUNT DESC;


-- ============================================================
-- 5.1 Veri (data) limitinin en az %75'ini kullanan müşterileri bul.
-- ============================================================
-- CUSTOMERS, TARIFFS ve MONTHLY_STATS tablolarını birleştirerek her müşterinin veri limitini ve kullanımını bir araya getiriyoruz.
-- DATA_LIMIT > 0 koşuluyla sıfır limitli tarifeleri (bölme hatasını önlemek için) dışarıda bırakıyoruz.
-- DATA_USAGE >= DATA_LIMIT * 0.75 koşuluyla limitinin en az yüzde yetmiş beşini kullanan müşterileri filtreliyoruz.
SELECT c.CUSTOMER_ID,
       c.NAME,
       t.NAME AS TARIFF_NAME,
       t.DATA_LIMIT,
       ms.DATA_USAGE,
       ROUND((ms.DATA_USAGE / t.DATA_LIMIT) * 100, 2) AS USAGE_PERCENTAGE
  FROM CUSTOMERS c
  JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
  JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
 WHERE t.DATA_LIMIT > 0
   AND ms.DATA_USAGE >= t.DATA_LIMIT * 0.75
 ORDER BY USAGE_PERCENTAGE DESC;


-- ============================================================
-- 5.2 Tüm paket limitlerini (data, dakika, SMS) tamamen tüketen müşterileri bul.
-- ============================================================
-- Üç tabloyu birleştirerek her müşterinin tarife limitleri ile gerçek kullanımını karşılaştırıyoruz.
-- Bir müşterinin paketini tamamen tüketmiş sayılması için DATA_USAGE >= DATA_LIMIT,
-- MINUTE_USAGE >= MINUTE_LIMIT ve SMS_USAGE >= SMS_LIMIT koşullarının üçünün de aynı anda sağlanması gerekir.
-- Limiti sıfır olan tarifelerde ilgili koşul zaten sağlanmış olacağından ekstra kontrol gerekmez.
SELECT c.CUSTOMER_ID,
       c.NAME,
       t.NAME AS TARIFF_NAME,
       t.DATA_LIMIT,
       ms.DATA_USAGE,
       t.MINUTE_LIMIT,
       ms.MINUTE_USAGE,
       t.SMS_LIMIT,
       ms.SMS_USAGE
  FROM CUSTOMERS c
  JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
  JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
 WHERE ms.DATA_USAGE   >= t.DATA_LIMIT
   AND ms.MINUTE_USAGE >= t.MINUTE_LIMIT
   AND ms.SMS_USAGE    >= t.SMS_LIMIT
 ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 6.1 Ödenmemiş (UNPAID) faturası olan müşterileri bul.
-- ============================================================
-- CUSTOMERS ile MONTHLY_STATS tablolarını CUSTOMER_ID üzerinden birleştiriyoruz.
-- PAYMENT_STATUS alanını 'UNPAID' değerine göre filtreleyerek ödenmemiş faturası olan müşterileri buluyoruz.
-- Sonuçları CUSTOMER_ID'ye göre sıralayarak düzenli bir liste elde ediyoruz.
SELECT c.CUSTOMER_ID,
       c.NAME,
       c.CITY,
       ms.PAYMENT_STATUS
  FROM CUSTOMERS c
  JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
 WHERE ms.PAYMENT_STATUS = 'UNPAID'
 ORDER BY c.CUSTOMER_ID;


-- ============================================================
-- 6.2 Tüm ödeme durumlarının tarifelere göre dağılımını bul.
-- ============================================================
-- Üç tabloyu birleştirerek her müşterinin tarifesini ve ödeme durumunu bir arada görüyoruz.
-- GROUP BY ile tarife adı ve ödeme durumu çiftine göre gruplama yaparak her kombinasyondaki müşteri sayısını hesaplıyoruz.
-- ORDER BY ile önce tarife adına, sonra ödeme durumuna göre sıralayarak okunaklı bir çapraz dağılım tablosu oluşturuyoruz.
SELECT t.NAME AS TARIFF_NAME,
       ms.PAYMENT_STATUS,
       COUNT(c.CUSTOMER_ID) AS CUSTOMER_COUNT
  FROM CUSTOMERS c
  JOIN TARIFFS t ON c.TARIFF_ID = t.TARIFF_ID
  JOIN MONTHLY_STATS ms ON c.CUSTOMER_ID = ms.CUSTOMER_ID
 GROUP BY t.NAME, ms.PAYMENT_STATUS
 ORDER BY t.NAME, ms.PAYMENT_STATUS;
