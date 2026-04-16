-- ============================================================
-- TABLE CREATION SCRIPTS - Telco Project
-- i2i Systems - Oracle XE
-- ============================================================

-- ============================================================
-- 1. TARIFFS Tablosu
-- Tarife bilgilerini tutar: ad, aylık ücret ve paket limitleri.
-- ============================================================
CREATE TABLE TARIFFS (
    TARIFF_ID   NUMBER(10)     PRIMARY KEY,
    NAME        VARCHAR2(100)  NOT NULL,
    MONTHLY_FEE NUMBER(10, 2)  NOT NULL,
    DATA_LIMIT  NUMBER(10)     NOT NULL,
    MINUTE_LIMIT NUMBER(10)    NOT NULL,
    SMS_LIMIT   NUMBER(10)     NOT NULL
);

-- ============================================================
-- 2. CUSTOMERS Tablosu
-- Müşteri bilgilerini tutar: ad, şehir, kayıt tarihi ve tarife.
-- TARIFF_ID üzerinden TARIFFS tablosuna FK bağlantısı vardır.
-- ============================================================
CREATE TABLE CUSTOMERS (
    CUSTOMER_ID NUMBER(10)     PRIMARY KEY,
    NAME        VARCHAR2(100)  NOT NULL,
    CITY        VARCHAR2(100)  NOT NULL,
    SIGNUP_DATE DATE           NOT NULL,
    TARIFF_ID   NUMBER(10)     NOT NULL,
    CONSTRAINT FK_CUSTOMERS_TARIFF
        FOREIGN KEY (TARIFF_ID) REFERENCES TARIFFS (TARIFF_ID)
);

CREATE INDEX IDX_CUSTOMERS_TARIFF_ID ON CUSTOMERS (TARIFF_ID);
CREATE INDEX IDX_CUSTOMERS_CITY ON CUSTOMERS (CITY);
CREATE INDEX IDX_CUSTOMERS_SIGNUP_DATE ON CUSTOMERS (SIGNUP_DATE);

-- ============================================================
-- 3. MONTHLY_STATS Tablosu
-- Aylık kullanım istatistiklerini tutar: data, dakika, SMS ve ödeme durumu.
-- CUSTOMER_ID üzerinden CUSTOMERS tablosuna FK bağlantısı vardır.
-- ============================================================
CREATE TABLE MONTHLY_STATS (
    ID              NUMBER(10)     PRIMARY KEY,
    CUSTOMER_ID     NUMBER(10)     NOT NULL,
    DATA_USAGE      NUMBER(12, 2)  DEFAULT 0,
    MINUTE_USAGE    NUMBER(10)     DEFAULT 0,
    SMS_USAGE       NUMBER(10)     DEFAULT 0,
    PAYMENT_STATUS  VARCHAR2(20)   NOT NULL,
    CONSTRAINT FK_MONTHLY_STATS_CUSTOMER
        FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS (CUSTOMER_ID)
);

CREATE INDEX IDX_MONTHLY_STATS_CUSTOMER_ID ON MONTHLY_STATS (CUSTOMER_ID);
CREATE INDEX IDX_MONTHLY_STATS_PAYMENT_STATUS ON MONTHLY_STATS (PAYMENT_STATUS);
