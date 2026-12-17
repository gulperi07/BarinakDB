/* ============================================================
   BarinakDB - Tam Kurulum Betigi (SQL Server / T-SQL)
   ------------------------------------------------------------
   Bu betik calistirildiginda BarinakDB veritabani varsa siler
   (acik baglantilari keserek) ve sifirdan yeniden olusturur:
   - 6 tablo (tumu yabanci anahtarlarla birbirine bagli)
   - Birincil anahtarlar, yabanci anahtarlar, benzersizlik ve
     format kontrolleri, varsayilan degerler, indeksler
   - Ornek veriler

   DIKKAT: Bu betik mevcut BarinakDB veritabanini ve icindeki
   tum verileri siler, yeniden kurar. Baska bir veritabanina
   dokunmaz.

   Not: Tablo ve sutun adlarinda Turkce karakter kullanilmamistir.
   Bu surumde gorunum (view), sakli prosedur ve tetikleyici (trigger)
   bulunmamaktadir; bunlar sonraki asamada eklenecektir.
   ============================================================ */
USE master;
GO

IF DB_ID(N'BarinakDB') IS NOT NULL
BEGIN
    ALTER DATABASE [BarinakDB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [BarinakDB];
END
GO

CREATE DATABASE [BarinakDB] COLLATE Turkish_CI_AS;
GO

USE [BarinakDB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ---------------- TABLOLAR ---------------- */
CREATE TABLE dbo.Turler (
    tur_id  int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Turler PRIMARY KEY,
    tur_adi nvarchar(100) NOT NULL,
    CONSTRAINT UQ_Turler_tur_adi UNIQUE (tur_adi)
);

CREATE TABLE dbo.Durumlar (
    durum_id  int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Durumlar PRIMARY KEY,
    durum_adi nvarchar(100) NOT NULL,
    CONSTRAINT UQ_Durumlar_durum_adi UNIQUE (durum_adi)
);

CREATE TABLE dbo.Veterinerler (
    veteriner_id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Veterinerler PRIMARY KEY,
    ad        nvarchar(100) NOT NULL,
    soyad     nvarchar(100) NOT NULL,
    uzmanlik  nvarchar(100) NOT NULL,
    telefon   nvarchar(30)  NOT NULL,
    eposta    nvarchar(100) NOT NULL,
    CONSTRAINT UQ_Veterinerler_eposta UNIQUE (eposta),
    CONSTRAINT CK_Veterinerler_eposta CHECK (eposta LIKE N'%_@_%._%'),
    CONSTRAINT CK_Veterinerler_telefon CHECK (LEN(telefon) >= 10)
);

CREATE TABLE dbo.Hayvanlar (
    hayvan_id     int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Hayvanlar PRIMARY KEY,
    cip_no        nvarchar(40)  NOT NULL,
    hayvan_adi    nvarchar(100) NOT NULL,
    tur_id        int NOT NULL,
    irk           nvarchar(100) NOT NULL,
    yas_ay        int NOT NULL,
    gelis_tarihi  date NOT NULL CONSTRAINT DF_Hayvanlar_gelis_tarihi DEFAULT (CONVERT(date, GETDATE())),
    durum_id      int NOT NULL,
    CONSTRAINT UQ_Hayvanlar_cip_no UNIQUE (cip_no),
    CONSTRAINT CK_Hayvanlar_cip_no CHECK (LEN(LTRIM(RTRIM(cip_no))) >= 5),
    CONSTRAINT CK_Hayvanlar_yas_ay CHECK (yas_ay >= 0 AND yas_ay <= 600),
    CONSTRAINT FK_Hayvanlar_Turler FOREIGN KEY (tur_id) REFERENCES dbo.Turler(tur_id),
    CONSTRAINT FK_Hayvanlar_Durumlar FOREIGN KEY (durum_id) REFERENCES dbo.Durumlar(durum_id)
);

CREATE TABLE dbo.Tedaviler (
    tedavi_id     int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tedaviler PRIMARY KEY,
    hayvan_id     int NOT NULL,
    veteriner_id  int NOT NULL,
    tedavi_turu   nvarchar(200) NOT NULL,
    tedavi_tarihi date NOT NULL CONSTRAINT DF_Tedaviler_tedavi_tarihi DEFAULT (CONVERT(date, GETDATE())),
    notlar        nvarchar(500) NULL,
    CONSTRAINT CK_Tedaviler_tedavi_turu CHECK (LEN(LTRIM(RTRIM(tedavi_turu))) > 0),
    CONSTRAINT FK_Tedaviler_Hayvanlar FOREIGN KEY (hayvan_id) REFERENCES dbo.Hayvanlar(hayvan_id),
    CONSTRAINT FK_Tedaviler_Veterinerler FOREIGN KEY (veteriner_id) REFERENCES dbo.Veterinerler(veteriner_id)
);

CREATE TABLE dbo.Sahiplendirmeler (
    sahiplendirme_id       int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Sahiplendirmeler PRIMARY KEY,
    hayvan_id              int NOT NULL,
    sahiplenen_ad          nvarchar(100) NOT NULL,
    sahiplenen_soyad       nvarchar(100) NOT NULL,
    sahiplenen_tc          nvarchar(22)  NOT NULL,
    sahiplenen_telefon     nvarchar(30)  NOT NULL,
    sehir                  nvarchar(100) NOT NULL,
    sahiplendirme_tarihi   date NOT NULL CONSTRAINT DF_Sahiplendirmeler_sahiplendirme_tarihi DEFAULT (CONVERT(date, GETDATE())),
    CONSTRAINT UQ_Sahiplendirmeler_hayvan_id UNIQUE (hayvan_id),
    CONSTRAINT CK_Sahiplendirmeler_tc CHECK (LEN(sahiplenen_tc) = 11 AND sahiplenen_tc NOT LIKE N'%[^0-9]%'),
    CONSTRAINT CK_Sahiplendirmeler_telefon CHECK (LEN(sahiplenen_telefon) >= 10),
    CONSTRAINT FK_Sahiplendirmeler_Hayvanlar FOREIGN KEY (hayvan_id) REFERENCES dbo.Hayvanlar(hayvan_id)
);
GO

CREATE NONCLUSTERED INDEX IX_Sahiplendirmeler_sahiplenen_tc ON dbo.Sahiplendirmeler(sahiplenen_tc);
CREATE NONCLUSTERED INDEX IX_Veterinerler_telefon ON dbo.Veterinerler(telefon);
GO

/* ---------------- ORNEK VERILER ---------------- */
SET IDENTITY_INSERT dbo.Turler ON;
INSERT INTO dbo.Turler (tur_id, tur_adi) VALUES
(1, N'Köpek'), (2, N'Kedi'), (3, N'Kuş'), (4, N'Tavşan');
SET IDENTITY_INSERT dbo.Turler OFF;

SET IDENTITY_INSERT dbo.Durumlar ON;
INSERT INTO dbo.Durumlar (durum_id, durum_adi) VALUES
(1, N'Karantinada'), (2, N'Tedavisi Sürüyor'), (3, N'Aşıları Tamam'), (4, N'Sahiplendirmeye Hazır'), (5, N'Sahiplendirildi');
SET IDENTITY_INSERT dbo.Durumlar OFF;

SET IDENTITY_INSERT dbo.Veterinerler ON;
INSERT INTO dbo.Veterinerler (veteriner_id, ad, soyad, uzmanlik, telefon, eposta) VALUES
(1, N'Ayşe', N'Yılmaz', N'Cerrahi ve Ortopedi', N'05321112233', N'ayse.vet@barinak.com'),
(2, N'Mehmet', N'Kaya', N'İç Hastalıkları ve Aşı', N'05334445566', N'mehmet.vet@barinak.com');
SET IDENTITY_INSERT dbo.Veterinerler OFF;

SET IDENTITY_INSERT dbo.Hayvanlar ON;
INSERT INTO dbo.Hayvanlar (hayvan_id, cip_no, hayvan_adi, tur_id, irk, yas_ay, gelis_tarihi, durum_id) VALUES
(1, N'TR900101', N'Pamuk',   2, N'Tekir',            8,  '2026-10-10', 5),
(2, N'TR900102', N'Karabaş', 1, N'Golden Retriever', 24, '2026-10-15', 2),
(3, N'TR900103', N'Limon',   3, N'Muhabbet Kuşu',    6,  '2026-11-01', 3);
SET IDENTITY_INSERT dbo.Hayvanlar OFF;

SET IDENTITY_INSERT dbo.Tedaviler ON;
INSERT INTO dbo.Tedaviler (tedavi_id, hayvan_id, veteriner_id, tedavi_turu, tedavi_tarihi, notlar) VALUES
(1, 1, 2, N'Karma ve Kuduz Aşısı', '2026-10-12', N'Genel sağlık durumu iyi, sahiplendirmeye uygun.'),
(2, 2, 1, N'Ön Pati Pansumanı',   '2026-10-16', N'Haftalık kontrol gerekli.'),
(3, 3, 2, N'Kuş Karma Aşısı',     '2026-11-03', N'Aşı takvimi tamamlandı.');
SET IDENTITY_INSERT dbo.Tedaviler OFF;

SET IDENTITY_INSERT dbo.Sahiplendirmeler ON;
INSERT INTO dbo.Sahiplendirmeler (sahiplendirme_id, hayvan_id, sahiplenen_ad, sahiplenen_soyad, sahiplenen_tc, sahiplenen_telefon, sehir, sahiplendirme_tarihi) VALUES
(1, 1, N'Zeynep', N'Demir', N'12345678901', N'05447778899', N'Antalya', '2026-11-10');
SET IDENTITY_INSERT dbo.Sahiplendirmeler OFF;
GO
