# BarinakDB - Barınak Otomasyon Veritabanı

SQL Server (T-SQL) ile hazırlanmış bir barınak yönetim veritabanıdır. Barınaktaki hayvanları, türlerini, sağlık durumlarını, veterinerleri, yapılan tedavileri ve sahiplendirmeleri tek bir şema altında toplar. Toplam 6 tablodan oluşur.

- Tablo ve sütun adları **Türkçe** olup **Türkçe karakter içermez** (`tur_adi`, `hayvan_id`, `sahiplenen_tc` vb.).
- Veriler Türkçe karakterleri doğru saklar (`Köpek`, `Karabaş`, `Aşıları Tamam` vb.).
- Veritabanı collation'ı: `Turkish_CI_AS`.
- Tüm tablolar yabancı anahtarlarla birbirine bağlıdır; ilişkisiz tablo yoktur.

> **Bu sürümde yalnızca tablolar, kısıtlar, indeksler ve örnek veriler bulunur.**
> Görünümler (view), saklı prosedürler ve tetikleyiciler (trigger) sonraki aşamada eklenecektir.

---

## İçindekiler

- [Klasör Yapısı](#klasör-yapısı)
- [ER Diyagramı](#er-diyagramı)
- [Tablolar ve Sütunlar](#tablolar-ve-sütunlar)
- [İlişkiler](#i̇lişkiler)
- [Kısıtlar ve İndeksler](#kısıtlar-ve-i̇ndeksler)
- [Örnek Veriler](#örnek-veriler)
- [Yol Haritası](#yol-haritası)

---

## Klasör Yapısı

| Dosya | Açıklama |
|---|---|
| `BarinakDB_Kurulum.sql` | Veritabanını sıfırdan oluşturan tam kurulum betiği (tablolar + kısıtlar + örnek veriler) |
| `BarinakDB_Yedek.bak` | Veritabanının tam yedeği (SSMS ile geri yüklenebilir) |
| `BarinakDB_SSMS_Diyagram.png` | ER (varlık-ilişki) diyagramı görseli |
| `README.md` | Bu dosya |

---

## ER Diyagramı

![BarinakDB Veritabanı Diyagramı](BarinakDB_SSMS_Diyagram.png)

---

## Tablolar ve Sütunlar

### 1. `Turler`

Hayvan türlerini tutar.

| Sütun | Veri Tipi | Kısıtlar | Açıklama |
|---|---|---|---|
| `tur_id` | `int` | PK, IDENTITY | Tür kimliği |
| `tur_adi` | `nvarchar(100)` | NOT NULL, UQ | Tür adı (Köpek, Kedi, Kuş, Tavşan) |

### 2. `Durumlar`

Hayvanların barınaktaki durumlarını tutar.

| Sütun | Veri Tipi | Kısıtlar | Açıklama |
|---|---|---|---|
| `durum_id` | `int` | PK, IDENTITY | Durum kimliği |
| `durum_adi` | `nvarchar(100)` | NOT NULL, UQ | Durum adı (Karantinada, Tedavisi Sürüyor, Aşıları Tamam, Sahiplendirmeye Hazır, Sahiplendirildi) |

### 3. `Veterinerler`

Barınakta görevli veterinerleri tutar.

| Sütun | Veri Tipi | Kısıtlar | Açıklama |
|---|---|---|---|
| `veteriner_id` | `int` | PK, IDENTITY | Veteriner kimliği |
| `ad` | `nvarchar(100)` | NOT NULL | Ad |
| `soyad` | `nvarchar(100)` | NOT NULL | Soyad |
| `uzmanlik` | `nvarchar(100)` | NOT NULL | Uzmanlık alanı |
| `telefon` | `nvarchar(30)` | NOT NULL, CHECK (en az 10 hane) | Telefon |
| `eposta` | `nvarchar(100)` | NOT NULL, UQ, CHECK (e-posta formatı) | E-posta |

### 4. `Hayvanlar`

Barınağa gelen hayvanların temel bilgilerini tutar.

| Sütun | Veri Tipi | Kısıtlar | Açıklama |
|---|---|---|---|
| `hayvan_id` | `int` | PK, IDENTITY | Hayvan kimliği |
| `cip_no` | `nvarchar(40)` | NOT NULL, UQ, CHECK (en az 5 karakter) | Çip numarası |
| `hayvan_adi` | `nvarchar(100)` | NOT NULL | Hayvanın adı |
| `tur_id` | `int` | NOT NULL, FK → `Turler(tur_id)` | Türü |
| `irk` | `nvarchar(100)` | NOT NULL | Irkı |
| `yas_ay` | `int` | NOT NULL, CHECK (0–600) | Yaşı (ay cinsinden) |
| `gelis_tarihi` | `date` | NOT NULL, DEFAULT (bugün) | Barınağa geliş tarihi |
| `durum_id` | `int` | NOT NULL, FK → `Durumlar(durum_id)` | Güncel durumu |

### 5. `Tedaviler`

Hayvanlara uygulanan tedavileri tutar.

| Sütun | Veri Tipi | Kısıtlar | Açıklama |
|---|---|---|---|
| `tedavi_id` | `int` | PK, IDENTITY | Tedavi kimliği |
| `hayvan_id` | `int` | NOT NULL, FK → `Hayvanlar(hayvan_id)` | Tedavi edilen hayvan |
| `veteriner_id` | `int` | NOT NULL, FK → `Veterinerler(veteriner_id)` | Tedaviyi yapan veteriner |
| `tedavi_turu` | `nvarchar(200)` | NOT NULL, CHECK (boş olamaz) | Tedavi türü |
| `tedavi_tarihi` | `date` | NOT NULL, DEFAULT (bugün) | Tedavi tarihi |
| `notlar` | `nvarchar(500)` | NULL | Tedavi notu |

### 6. `Sahiplendirmeler`

Sahiplendirme kayıtlarını tutar.

| Sütun | Veri Tipi | Kısıtlar | Açıklama |
|---|---|---|---|
| `sahiplendirme_id` | `int` | PK, IDENTITY | Sahiplendirme kimliği |
| `hayvan_id` | `int` | NOT NULL, FK → `Hayvanlar(hayvan_id)`, UQ | Sahiplendirilen hayvan (bir hayvan en fazla bir kez) |
| `sahiplenen_ad` | `nvarchar(100)` | NOT NULL | Sahiplenen kişinin adı |
| `sahiplenen_soyad` | `nvarchar(100)` | NOT NULL | Sahiplenen kişinin soyadı |
| `sahiplenen_tc` | `nvarchar(22)` | NOT NULL, CHECK (11 hane, sadece rakam) | T.C. kimlik numarası |
| `sahiplenen_telefon` | `nvarchar(30)` | NOT NULL, CHECK (en az 10 hane) | Telefon |
| `sehir` | `nvarchar(100)` | NOT NULL | Şehir |
| `sahiplendirme_tarihi` | `date` | NOT NULL, DEFAULT (bugün) | Sahiplendirme tarihi |

---

## İlişkiler

| İlişki | Tür | Açıklama |
|---|---|---|
| `Turler` → `Hayvanlar` | 1 - N | Bir türde birden çok hayvan bulunabilir |
| `Durumlar` → `Hayvanlar` | 1 - N | Bir durumda birden çok hayvan bulunabilir |
| `Hayvanlar` → `Tedaviler` | 1 - N | Bir hayvana birden çok tedavi uygulanabilir |
| `Veterinerler` → `Tedaviler` | 1 - N | Bir veteriner birden çok tedavi yapabilir |
| `Hayvanlar` → `Sahiplendirmeler` | 1 - 0..1 | Bir hayvan en fazla bir kez sahiplendirilir |

---

## Kısıtlar ve İndeksler

**Birincil anahtarlar (PK):** `PK_Turler`, `PK_Durumlar`, `PK_Veterinerler`, `PK_Hayvanlar`, `PK_Tedaviler`, `PK_Sahiplendirmeler`

**Yabancı anahtarlar (FK):**

| Kısıt | Tablo / Sütun | Hedef |
|---|---|---|
| `FK_Hayvanlar_Turler` | `Hayvanlar.tur_id` | `Turler.tur_id` |
| `FK_Hayvanlar_Durumlar` | `Hayvanlar.durum_id` | `Durumlar.durum_id` |
| `FK_Tedaviler_Hayvanlar` | `Tedaviler.hayvan_id` | `Hayvanlar.hayvan_id` |
| `FK_Tedaviler_Veterinerler` | `Tedaviler.veteriner_id` | `Veterinerler.veteriner_id` |
| `FK_Sahiplendirmeler_Hayvanlar` | `Sahiplendirmeler.hayvan_id` | `Hayvanlar.hayvan_id` |

**Benzersizlik kısıtları (UQ):** `UQ_Turler_tur_adi`, `UQ_Durumlar_durum_adi`, `UQ_Veterinerler_eposta`, `UQ_Hayvanlar_cip_no`, `UQ_Sahiplendirmeler_hayvan_id`

**Format/değer kontrolleri (CHECK):** `CK_Hayvanlar_cip_no`, `CK_Hayvanlar_yas_ay`, `CK_Veterinerler_eposta`, `CK_Veterinerler_telefon`, `CK_Tedaviler_tedavi_turu`, `CK_Sahiplendirmeler_tc`, `CK_Sahiplendirmeler_telefon`

**Varsayılan değerler (DEFAULT):** `DF_Hayvanlar_gelis_tarihi`, `DF_Tedaviler_tedavi_tarihi`, `DF_Sahiplendirmeler_sahiplendirme_tarihi` (tarih alanlarına değer girilmezse bugünün tarihi yazılır)

**İndeksler:** `IX_Sahiplendirmeler_sahiplenen_tc`, `IX_Veterinerler_telefon` (ayrıca PK ve UQ kısıtları kendi indekslerini oluşturur)

---

## Örnek Veriler

### `Turler`

| tur_id | tur_adi |
|---:|---|
| 1 | Köpek |
| 2 | Kedi |
| 3 | Kuş |
| 4 | Tavşan |

### `Durumlar`

| durum_id | durum_adi |
|---:|---|
| 1 | Karantinada |
| 2 | Tedavisi Sürüyor |
| 3 | Aşıları Tamam |
| 4 | Sahiplendirmeye Hazır |
| 5 | Sahiplendirildi |

### `Veterinerler`

| veteriner_id | ad | soyad | uzmanlik | telefon | eposta |
|---:|---|---|---|---|---|
| 1 | Ayşe | Yılmaz | Cerrahi ve Ortopedi | 05321112233 | ayse.vet@barinak.com |
| 2 | Mehmet | Kaya | İç Hastalıkları ve Aşı | 05334445566 | mehmet.vet@barinak.com |

### `Hayvanlar`

| hayvan_id | cip_no | hayvan_adi | tur_id | irk | yas_ay | gelis_tarihi | durum_id |
|---:|---|---|---:|---|---:|---|---:|
| 1 | TR900101 | Pamuk | 2 | Tekir | 8 | 2026-10-10 | 5 |
| 2 | TR900102 | Karabaş | 1 | Golden Retriever | 24 | 2026-10-15 | 2 |
| 3 | TR900103 | Limon | 3 | Muhabbet Kuşu | 6 | 2026-11-01 | 3 |

### `Tedaviler`

| tedavi_id | hayvan_id | veteriner_id | tedavi_turu | tedavi_tarihi | notlar |
|---:|---:|---:|---|---|---|
| 1 | 1 | 2 | Karma ve Kuduz Aşısı | 2026-10-12 | Genel sağlık durumu iyi, sahiplendirmeye uygun. |
| 2 | 2 | 1 | Ön Pati Pansumanı | 2026-10-16 | Haftalık kontrol gerekli. |
| 3 | 3 | 2 | Kuş Karma Aşısı | 2026-11-03 | Aşı takvimi tamamlandı. |

### `Sahiplendirmeler`

| sahiplendirme_id | hayvan_id | sahiplenen_ad | sahiplenen_soyad | sahiplenen_tc | sahiplenen_telefon | sehir | sahiplendirme_tarihi |
|---:|---:|---|---|---|---|---|---|
| 1 | 1 | Zeynep | Demir | 12345678901 | 05447778899 | Antalya | 2026-11-10 |

---

## Yol Haritası

- [x] Tablolar, kısıtlar, indeksler ve örnek veriler
- [x] ER diyagramı
- [ ] Görünümler (view): hayvan, tedavi ve sahiplendirme detay görünümleri
- [ ] Saklı prosedürler: hayvan ekleme, tedavi ekleme, sahiplendirme
- [ ] Tetikleyiciler (trigger): sonraki aşamada değerlendirilecek
