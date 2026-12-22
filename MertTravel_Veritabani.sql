/* MertTravel - Bölüm 1: veritabanı ve tabloların oluşturulması
   SQL Server 2022 | MBLP103 Veritabanı Tasarımı final ödevi */
USE master;
GO
IF DB_ID(N'MertTravelDB') IS NOT NULL
BEGIN
    ALTER DATABASE MertTravelDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE MertTravelDB;
END
GO
CREATE DATABASE MertTravelDB COLLATE Turkish_100_CI_AS;
GO
ALTER DATABASE MertTravelDB SET RECOVERY SIMPLE;
GO
USE MertTravelDB;
GO
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO

-- Coğrafi yapı
CREATE TABLE dbo.Bolgeler (
    BolgeId   INT IDENTITY(1,1) NOT NULL,
    BolgeAdi  NVARCHAR(40) NOT NULL,
    CONSTRAINT PK_Bolgeler PRIMARY KEY CLUSTERED (BolgeId),
    CONSTRAINT UQ_Bolgeler_Ad UNIQUE (BolgeAdi)
);

CREATE TABLE dbo.Sehirler (
    SehirId        INT IDENTITY(1,1) NOT NULL,
    PlakaKodu      CHAR(2)        NOT NULL,
    SehirAdi       NVARCHAR(60)   NOT NULL,
    BolgeId        INT            NOT NULL,
    Nufus          INT            NULL,
    Enlem          DECIMAL(9,6)   NULL,
    Boylam         DECIMAL(9,6)   NULL,
    EnIyiDonem     NVARCHAR(80)   NULL,
    Slogan         NVARCHAR(160)  NULL,
    Aciklama       NVARCHAR(1200) NULL,
    KapakGorsel    NVARCHAR(200)  NULL,
    OneCikan       BIT            NOT NULL CONSTRAINT DF_Sehirler_OneCikan DEFAULT (0),
    CONSTRAINT PK_Sehirler PRIMARY KEY CLUSTERED (SehirId),
    CONSTRAINT UQ_Sehirler_Plaka UNIQUE (PlakaKodu),
    CONSTRAINT FK_Sehirler_Bolge FOREIGN KEY (BolgeId) REFERENCES dbo.Bolgeler(BolgeId),
    CONSTRAINT CK_Sehirler_Nufus CHECK (Nufus IS NULL OR Nufus > 0),
    CONSTRAINT CK_Sehirler_Koordinat CHECK (Enlem BETWEEN -90 AND 90 AND Boylam BETWEEN -180 AND 180)
);

CREATE TABLE dbo.Kategoriler (
    KategoriId   INT IDENTITY(1,1) NOT NULL,
    KategoriKodu CHAR(3)       NOT NULL,
    KategoriAdi  NVARCHAR(60)  NOT NULL,
    Aciklama     NVARCHAR(200) NULL,
    CONSTRAINT PK_Kategoriler PRIMARY KEY CLUSTERED (KategoriId),
    CONSTRAINT UQ_Kategoriler_Kod UNIQUE (KategoriKodu)
);

-- Gezilecek yerler
CREATE TABLE dbo.Yerler (
    YerId             INT IDENTITY(1,1) NOT NULL,
    SehirId           INT           NOT NULL,
    KategoriId        INT           NOT NULL,
    YerAdi            NVARCHAR(120) NOT NULL,
    Ilce              NVARCHAR(60)  NULL,
    Aciklama          NVARCHAR(600) NULL,
    GirisUcreti       DECIMAL(10,2) NOT NULL CONSTRAINT DF_Yerler_Ucret DEFAULT (0),
    OrtZiyaretSuresiDk SMALLINT     NOT NULL CONSTRAINT DF_Yerler_Sure DEFAULT (60),
    OrtalamaPuan      DECIMAL(3,2)  NULL,
    YorumSayisi       INT           NOT NULL CONSTRAINT DF_Yerler_YorumSayisi DEFAULT (0),
    UnescoMirasi      BIT           NOT NULL CONSTRAINT DF_Yerler_Unesco DEFAULT (0),
    Aktif             BIT           NOT NULL CONSTRAINT DF_Yerler_Aktif DEFAULT (1),
    EklenmeTarihi     DATETIME2(0)  NOT NULL CONSTRAINT DF_Yerler_Eklenme DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Yerler PRIMARY KEY CLUSTERED (YerId),
    CONSTRAINT FK_Yerler_Sehir    FOREIGN KEY (SehirId)    REFERENCES dbo.Sehirler(SehirId),
    CONSTRAINT FK_Yerler_Kategori FOREIGN KEY (KategoriId) REFERENCES dbo.Kategoriler(KategoriId),
    CONSTRAINT UQ_Yerler_Sehir_Ad UNIQUE (SehirId, YerAdi),
    CONSTRAINT CK_Yerler_Ucret CHECK (GirisUcreti >= 0),
    CONSTRAINT CK_Yerler_Sure  CHECK (OrtZiyaretSuresiDk BETWEEN 5 AND 1440),
    CONSTRAINT CK_Yerler_Puan  CHECK (OrtalamaPuan IS NULL OR OrtalamaPuan BETWEEN 1 AND 5)
);

-- Otel rehberi
CREATE TABLE dbo.Oteller (
    OtelId        INT IDENTITY(1,1) NOT NULL,
    SehirId       INT            NOT NULL,
    OtelAdi       NVARCHAR(120)  NOT NULL,
    OtelTuru      NVARCHAR(30)   NOT NULL,
    YildizSayisi  TINYINT        NOT NULL,
    Ilce          NVARCHAR(60)   NULL,
    Adres         NVARCHAR(250)  NULL,
    Telefon       VARCHAR(20)    NULL,
    Eposta        VARCHAR(120)   NULL,
    KurulusYili   SMALLINT       NULL,
    OrtalamaPuan  DECIMAL(3,1)   NULL,
    Aciklama      NVARCHAR(500)  NULL,
    Aktif         BIT            NOT NULL CONSTRAINT DF_Oteller_Aktif DEFAULT (1),
    CONSTRAINT PK_Oteller PRIMARY KEY CLUSTERED (OtelId),
    CONSTRAINT FK_Oteller_Sehir FOREIGN KEY (SehirId) REFERENCES dbo.Sehirler(SehirId),
    CONSTRAINT UQ_Oteller_Ad UNIQUE (OtelAdi),
    CONSTRAINT CK_Oteller_Yildiz CHECK (YildizSayisi BETWEEN 3 AND 5),
    CONSTRAINT CK_Oteller_Tur CHECK (OtelTuru IN (N'Resort',N'Lüks Otel',N'Butik Otel',N'Şehir Oteli',N'Termal Otel',N'Mağara Otel',N'Tarihi Konak',N'Kayak Oteli')),
    CONSTRAINT CK_Oteller_Puan CHECK (OrtalamaPuan IS NULL OR OrtalamaPuan BETWEEN 1 AND 10)
);

CREATE TABLE dbo.OdaTipleri (
    OdaTipId     INT IDENTITY(1,1) NOT NULL,
    OtelId       INT           NOT NULL,
    OdaTipiAdi   NVARCHAR(60)  NOT NULL,
    KapasiteKisi TINYINT       NOT NULL,
    Metrekare    SMALLINT      NULL,
    ManzaraTuru  NVARCHAR(40)  NULL,
    GecelikFiyat DECIMAL(10,2) NOT NULL,
    ToplamOda    SMALLINT      NOT NULL,
    CONSTRAINT PK_OdaTipleri PRIMARY KEY CLUSTERED (OdaTipId),
    CONSTRAINT FK_OdaTipleri_Otel FOREIGN KEY (OtelId) REFERENCES dbo.Oteller(OtelId),
    CONSTRAINT UQ_OdaTipleri_Otel_Ad UNIQUE (OtelId, OdaTipiAdi),
    CONSTRAINT CK_OdaTipleri_Kapasite CHECK (KapasiteKisi BETWEEN 1 AND 10),
    CONSTRAINT CK_OdaTipleri_Fiyat CHECK (GecelikFiyat > 0),
    CONSTRAINT CK_OdaTipleri_Toplam CHECK (ToplamOda > 0)
);

CREATE TABLE dbo.Olanaklar (
    OlanakId   INT IDENTITY(1,1) NOT NULL,
    OlanakAdi  NVARCHAR(60) NOT NULL,
    Grup       NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_Olanaklar PRIMARY KEY CLUSTERED (OlanakId),
    CONSTRAINT UQ_Olanaklar_Ad UNIQUE (OlanakAdi)
);

CREATE TABLE dbo.OtelOlanaklari (          -- Otel ve olanak arasındaki çoka çok ilişki
    OtelId   INT NOT NULL,
    OlanakId INT NOT NULL,
    CONSTRAINT PK_OtelOlanaklari PRIMARY KEY CLUSTERED (OtelId, OlanakId),
    CONSTRAINT FK_OtelOlanaklari_Otel   FOREIGN KEY (OtelId)   REFERENCES dbo.Oteller(OtelId),
    CONSTRAINT FK_OtelOlanaklari_Olanak FOREIGN KEY (OlanakId) REFERENCES dbo.Olanaklar(OlanakId)
);

-- Üyeler ve etkileşim
CREATE TABLE dbo.Uyeler (
    UyeId          INT IDENTITY(1,1) NOT NULL,
    Ad             NVARCHAR(40)  NOT NULL,
    Soyad          NVARCHAR(40)  NOT NULL,
    Eposta         VARCHAR(120)  NOT NULL,
    SifreHash      VARBINARY(32) NOT NULL,
    Telefon        VARCHAR(20)   NULL,
    Ulke           NVARCHAR(40)  NOT NULL,
    DogumTarihi    DATE          NULL,
    UyelikSeviyesi NVARCHAR(10)  NOT NULL CONSTRAINT DF_Uyeler_Seviye DEFAULT (N'Standart'),
    KayitTarihi    DATETIME2(0)  NOT NULL CONSTRAINT DF_Uyeler_Kayit DEFAULT (SYSDATETIME()),
    Aktif          BIT           NOT NULL CONSTRAINT DF_Uyeler_Aktif DEFAULT (1),
    CONSTRAINT PK_Uyeler PRIMARY KEY CLUSTERED (UyeId),
    CONSTRAINT UQ_Uyeler_Eposta UNIQUE (Eposta),
    CONSTRAINT CK_Uyeler_Eposta CHECK (Eposta LIKE '%_@_%._%'),
    CONSTRAINT CK_Uyeler_Seviye CHECK (UyelikSeviyesi IN (N'Standart',N'Gold',N'Platinum'))
);

CREATE TABLE dbo.Yorumlar (
    YorumId      INT IDENTITY(1,1) NOT NULL,
    UyeId        INT            NOT NULL,
    YerId        INT            NOT NULL,
    Puan         TINYINT        NOT NULL,
    Baslik       NVARCHAR(100)  NULL,
    YorumMetni   NVARCHAR(1000) NULL,
    ZiyaretTarihi DATE          NULL,
    YorumTarihi  DATETIME2(0)   NOT NULL CONSTRAINT DF_Yorumlar_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Yorumlar PRIMARY KEY CLUSTERED (YorumId),
    CONSTRAINT FK_Yorumlar_Uye FOREIGN KEY (UyeId) REFERENCES dbo.Uyeler(UyeId),
    CONSTRAINT FK_Yorumlar_Yer FOREIGN KEY (YerId) REFERENCES dbo.Yerler(YerId),
    CONSTRAINT UQ_Yorumlar_Uye_Yer UNIQUE (UyeId, YerId),
    CONSTRAINT CK_Yorumlar_Puan CHECK (Puan BETWEEN 1 AND 5)
);

CREATE TABLE dbo.Favoriler (
    UyeId         INT          NOT NULL,
    YerId         INT          NOT NULL,
    EklenmeTarihi DATETIME2(0) NOT NULL CONSTRAINT DF_Favoriler_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Favoriler PRIMARY KEY CLUSTERED (UyeId, YerId),
    CONSTRAINT FK_Favoriler_Uye FOREIGN KEY (UyeId) REFERENCES dbo.Uyeler(UyeId),
    CONSTRAINT FK_Favoriler_Yer FOREIGN KEY (YerId) REFERENCES dbo.Yerler(YerId)
);

-- Rezervasyon ve ödeme
CREATE TABLE dbo.Rezervasyonlar (
    RezervasyonId  INT IDENTITY(1,1) NOT NULL,
    UyeId          INT           NOT NULL,
    OdaTipId       INT           NOT NULL,
    GirisTarihi    DATE          NOT NULL,
    CikisTarihi    DATE          NOT NULL,
    YetiskinSayisi TINYINT       NOT NULL,
    CocukSayisi    TINYINT       NOT NULL CONSTRAINT DF_Rez_Cocuk DEFAULT (0),
    GeceSayisi     AS DATEDIFF(DAY, GirisTarihi, CikisTarihi) PERSISTED,
    GecelikFiyat   DECIMAL(10,2) NOT NULL,
    KdvOrani       DECIMAL(4,2)  NOT NULL CONSTRAINT DF_Rez_Kdv DEFAULT (10),
    ToplamTutar    DECIMAL(12,2) NOT NULL,
    Durum          NVARCHAR(12)  NOT NULL CONSTRAINT DF_Rez_Durum DEFAULT (N'Beklemede'),
    OzelIstek      NVARCHAR(200) NULL,
    OlusturmaTarihi DATETIME2(0) NOT NULL CONSTRAINT DF_Rez_Olusturma DEFAULT (SYSDATETIME()),
    RezervasyonNo  AS CONCAT('MT-', YEAR(OlusturmaTarihi), '-', RIGHT('00000' + CAST(RezervasyonId AS VARCHAR(5)), 5)),
    CONSTRAINT PK_Rezervasyonlar PRIMARY KEY CLUSTERED (RezervasyonId),
    CONSTRAINT FK_Rez_Uye FOREIGN KEY (UyeId)    REFERENCES dbo.Uyeler(UyeId),
    CONSTRAINT FK_Rez_Oda FOREIGN KEY (OdaTipId) REFERENCES dbo.OdaTipleri(OdaTipId),
    CONSTRAINT CK_Rez_Tarih   CHECK (CikisTarihi > GirisTarihi),
    CONSTRAINT CK_Rez_Kisi    CHECK (YetiskinSayisi >= 1),
    CONSTRAINT CK_Rez_Durum   CHECK (Durum IN (N'Beklemede',N'Onaylandı',N'Tamamlandı',N'İptal')),
    CONSTRAINT CK_Rez_Tutar   CHECK (ToplamTutar >= 0 AND GecelikFiyat > 0)
);

CREATE TABLE dbo.Odemeler (
    OdemeId       INT IDENTITY(1,1) NOT NULL,
    RezervasyonId INT           NOT NULL,
    Tutar         DECIMAL(12,2) NOT NULL,
    OdemeYontemi  NVARCHAR(20)  NOT NULL,
    OdemeTarihi   DATETIME2(0)  NOT NULL CONSTRAINT DF_Odemeler_Tarih DEFAULT (SYSDATETIME()),
    Aciklama      NVARCHAR(60)  NULL,
    CONSTRAINT PK_Odemeler PRIMARY KEY CLUSTERED (OdemeId),
    CONSTRAINT FK_Odemeler_Rez FOREIGN KEY (RezervasyonId) REFERENCES dbo.Rezervasyonlar(RezervasyonId),
    CONSTRAINT CK_Odemeler_Tutar CHECK (Tutar > 0),
    CONSTRAINT CK_Odemeler_Yontem CHECK (OdemeYontemi IN (N'Kredi Kartı',N'Havale/EFT',N'Nakit',N'Dijital Cüzdan'))
);

-- Turlar ve rehberler
CREATE TABLE dbo.Rehberler (
    RehberId        INT IDENTITY(1,1) NOT NULL,
    Ad              NVARCHAR(40) NOT NULL,
    Soyad           NVARCHAR(40) NOT NULL,
    UzmanlikSehirId INT          NOT NULL,
    Diller          NVARCHAR(80) NOT NULL,
    LisansNo        VARCHAR(12)  NOT NULL,
    DeneyimYili     TINYINT      NOT NULL,
    Puan            DECIMAL(3,2) NULL,
    Telefon         VARCHAR(20)  NULL,
    CONSTRAINT PK_Rehberler PRIMARY KEY CLUSTERED (RehberId),
    CONSTRAINT FK_Rehberler_Sehir FOREIGN KEY (UzmanlikSehirId) REFERENCES dbo.Sehirler(SehirId),
    CONSTRAINT UQ_Rehberler_Lisans UNIQUE (LisansNo),
    CONSTRAINT CK_Rehberler_Puan CHECK (Puan IS NULL OR Puan BETWEEN 1 AND 5)
);

CREATE TABLE dbo.Turlar (
    TurId         INT IDENTITY(1,1) NOT NULL,
    SehirId       INT           NOT NULL,
    YerId         INT           NULL,
    RehberId      INT           NOT NULL,
    TurAdi        NVARCHAR(120) NOT NULL,
    TurTipi       NVARCHAR(30)  NOT NULL,
    SureSaat      DECIMAL(4,1)  NOT NULL,
    KisiBasiFiyat DECIMAL(10,2) NOT NULL,
    MaxKatilimci  SMALLINT      NOT NULL,
    Dil           NVARCHAR(40)  NOT NULL,
    Aktif         BIT           NOT NULL CONSTRAINT DF_Turlar_Aktif DEFAULT (1),
    CONSTRAINT PK_Turlar PRIMARY KEY CLUSTERED (TurId),
    CONSTRAINT FK_Turlar_Sehir  FOREIGN KEY (SehirId)  REFERENCES dbo.Sehirler(SehirId),
    CONSTRAINT FK_Turlar_Yer    FOREIGN KEY (YerId)    REFERENCES dbo.Yerler(YerId),
    CONSTRAINT FK_Turlar_Rehber FOREIGN KEY (RehberId) REFERENCES dbo.Rehberler(RehberId),
    CONSTRAINT CK_Turlar_Fiyat CHECK (KisiBasiFiyat > 0),
    CONSTRAINT CK_Turlar_Max CHECK (MaxKatilimci > 0),
    CONSTRAINT CK_Turlar_Sure CHECK (SureSaat > 0)
);

CREATE TABLE dbo.TurRezervasyonlari (
    TurRezId        INT IDENTITY(1,1) NOT NULL,
    TurId           INT           NOT NULL,
    UyeId           INT           NOT NULL,
    TurTarihi       DATE          NOT NULL,
    KatilimciSayisi TINYINT       NOT NULL,
    ToplamTutar     DECIMAL(12,2) NOT NULL,
    Durum           NVARCHAR(12)  NOT NULL CONSTRAINT DF_TurRez_Durum DEFAULT (N'Onaylandı'),
    OlusturmaTarihi DATETIME2(0)  NOT NULL CONSTRAINT DF_TurRez_Olusturma DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_TurRezervasyonlari PRIMARY KEY CLUSTERED (TurRezId),
    CONSTRAINT FK_TurRez_Tur FOREIGN KEY (TurId) REFERENCES dbo.Turlar(TurId),
    CONSTRAINT FK_TurRez_Uye FOREIGN KEY (UyeId) REFERENCES dbo.Uyeler(UyeId),
    CONSTRAINT CK_TurRez_Kisi CHECK (KatilimciSayisi BETWEEN 1 AND 50),
    CONSTRAINT CK_TurRez_Durum CHECK (Durum IN (N'Beklemede',N'Onaylandı',N'Tamamlandı',N'İptal'))
);

-- Gezi planlayıcı, galeri ve iletişim
CREATE TABLE dbo.GeziProgramlari (
    ProgramId      INT IDENTITY(1,1) NOT NULL,
    SehirId        INT           NOT NULL,
    Baslik         NVARCHAR(120) NOT NULL,
    GunSayisi      TINYINT       NOT NULL,
    Tema           NVARCHAR(40)  NOT NULL,
    TahminiButce   DECIMAL(10,2) NULL,
    Aciklama       NVARCHAR(400) NULL,
    CONSTRAINT PK_GeziProgramlari PRIMARY KEY CLUSTERED (ProgramId),
    CONSTRAINT FK_GeziProgramlari_Sehir FOREIGN KEY (SehirId) REFERENCES dbo.Sehirler(SehirId),
    CONSTRAINT CK_GeziProgramlari_Gun CHECK (GunSayisi BETWEEN 1 AND 14)
);

CREATE TABLE dbo.GeziProgramGunleri (
    ProgramGunId INT IDENTITY(1,1) NOT NULL,
    ProgramId    INT          NOT NULL,
    Gun          TINYINT      NOT NULL,
    Sira         TINYINT      NOT NULL,
    YerId        INT          NOT NULL,
    BaslangicSaati TIME(0)    NOT NULL,
    Notlar       NVARCHAR(200) NULL,
    CONSTRAINT PK_GeziProgramGunleri PRIMARY KEY CLUSTERED (ProgramGunId),
    CONSTRAINT FK_ProgramGun_Program FOREIGN KEY (ProgramId) REFERENCES dbo.GeziProgramlari(ProgramId),
    CONSTRAINT FK_ProgramGun_Yer     FOREIGN KEY (YerId)     REFERENCES dbo.Yerler(YerId),
    CONSTRAINT UQ_ProgramGun UNIQUE (ProgramId, Gun, Sira)
);

CREATE TABLE dbo.Galeri (
    FotoId        INT IDENTITY(1,1) NOT NULL,
    SehirId       INT           NOT NULL,
    YerId         INT           NULL,
    DosyaYolu     NVARCHAR(250) NOT NULL,
    AltMetin      NVARCHAR(200) NULL,
    GenislikPx    SMALLINT      NOT NULL CONSTRAINT DF_Galeri_G DEFAULT (1920),
    YukseklikPx   SMALLINT      NOT NULL CONSTRAINT DF_Galeri_Y DEFAULT (1080),
    KapakMi       BIT           NOT NULL CONSTRAINT DF_Galeri_Kapak DEFAULT (0),
    YuklemeTarihi DATETIME2(0)  NOT NULL CONSTRAINT DF_Galeri_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Galeri PRIMARY KEY CLUSTERED (FotoId),
    CONSTRAINT FK_Galeri_Sehir FOREIGN KEY (SehirId) REFERENCES dbo.Sehirler(SehirId),
    CONSTRAINT FK_Galeri_Yer   FOREIGN KEY (YerId)   REFERENCES dbo.Yerler(YerId)
);

CREATE TABLE dbo.IletisimMesajlari (
    MesajId        INT IDENTITY(1,1) NOT NULL,
    AdSoyad        NVARCHAR(80)   NOT NULL,
    Eposta         VARCHAR(120)   NOT NULL,
    Konu           NVARCHAR(100)  NOT NULL,
    Mesaj          NVARCHAR(1000) NOT NULL,
    GonderimTarihi DATETIME2(0)   NOT NULL CONSTRAINT DF_Iletisim_Tarih DEFAULT (SYSDATETIME()),
    Okundu         BIT            NOT NULL CONSTRAINT DF_Iletisim_Okundu DEFAULT (0),
    CONSTRAINT PK_IletisimMesajlari PRIMARY KEY CLUSTERED (MesajId),
    CONSTRAINT CK_Iletisim_Eposta CHECK (Eposta LIKE '%_@_%._%')
);

CREATE TABLE dbo.IslemLoglari (
    LogId     BIGINT IDENTITY(1,1) NOT NULL,
    TabloAdi  SYSNAME       NOT NULL,
    Islem     VARCHAR(10)   NOT NULL,
    KayitId   INT           NULL,
    Aciklama  NVARCHAR(400) NULL,
    Kullanici SYSNAME       NOT NULL CONSTRAINT DF_Log_Kullanici DEFAULT (SUSER_SNAME()),
    Tarih     DATETIME2(3)  NOT NULL CONSTRAINT DF_Log_Tarih DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_IslemLoglari PRIMARY KEY CLUSTERED (LogId)
);
GO
/* Bölüm 2A: bölgeler, şehirler, kategoriler ve gezilecek yerler */
USE MertTravelDB;
GO
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO

INSERT INTO dbo.Bolgeler (BolgeAdi) VALUES
 (N'Akdeniz'),(N'Marmara'),(N'Ege'),(N'İç Anadolu'),(N'Karadeniz'),(N'Güneydoğu Anadolu'),(N'Doğu Anadolu');

INSERT INTO dbo.Kategoriler (KategoriKodu, KategoriAdi, Aciklama) VALUES
 ('TAR', N'Tarihî Yerler ve Yapılar',      N'Kaleler, saraylar, köprüler, kuleler ve tarihî yapılar'),
 ('ANT', N'Antik Kentler',                 N'Antik dönemden kalma kentler, tiyatrolar ve nekropoller'),
 ('DIN', N'Dinî Yapılar',                  N'Camiler, manastırlar, kiliseler ve külliyeler'),
 ('PLJ', N'Plajlar ve Koylar',             N'Kumsallar, koylar ve deniz kıyıları'),
 ('DOG', N'Doğal Güzellikler',             N'Şelaleler, kanyonlar, vadiler, göller, yaylalar ve milli parklar'),
 ('TRM', N'Termal ve Kaplıcalar',          N'Şifalı sular, kaplıcalar ve termal tesisler'),
 ('MUZ', N'Müzeler ve Kültürel Yerler',    N'Müzeler, külliyeler, atölyeler ve kültür merkezleri'),
 ('CAR', N'Çarşılar ve Tarihî Dokular',    N'Tarihî çarşılar, hanlar, taş evli sokaklar'),
 ('EGL', N'Gezi ve Eğlence Noktaları',     N'Turlar, teleferikler, marinalar ve aktivite merkezleri');

INSERT INTO dbo.Sehirler (PlakaKodu, SehirAdi, BolgeId, Nufus, Enlem, Boylam, EnIyiDonem, Slogan, Aciklama, KapakGorsel, OneCikan)
SELECT v.Plaka, v.Ad, b.BolgeId, v.Nufus, v.Enlem, v.Boylam, v.Donem, v.Slogan, v.Aciklama, v.Kapak, v.Onecikan
FROM (VALUES
 ('34', N'İstanbul',  N'Marmara',            15701602, 41.008200, 28.978400, N'Nisan – Haziran, Eylül – Kasım',
   N'İki kıtanın buluştuğu şehir',
   N'İstanbul, Marmara Bölgesi''nde yer alan; tarihî yarımadası, Boğaz''ı, camileri, sarayları ve müzeleriyle dünyanın en çok ziyaret edilen şehirlerinden biridir.',
   N'/img/sehirler/istanbul-kapak.jpg', 1),
 ('07', N'Antalya',   N'Akdeniz',             2688004, 36.896900, 30.713300, N'Nisan – Haziran, Eylül – Kasım',
   N'Akdeniz''in turkuaz kapısı',
   N'Antalya, Akdeniz Bölgesi''nde yer alan; denizi, plajları, tarihî yapıları, antik kentleri ve doğal güzellikleriyle tanınan önemli bir turizm şehridir.',
   N'/img/sehirler/antalya-kapak.jpg', 1),
 ('35', N'İzmir',     N'Ege',                 4479525, 38.423700, 27.142800, N'Mayıs – Ekim',
   N'Ege''nin incisi',
   N'İzmir, Ege Bölgesi''nde yer alan; antik kentleri, kordon boyu, çarşıları ve Çeşme–Alaçatı sahilleriyle tanınan önemli bir turizm şehridir.',
   N'/img/sehirler/izmir-kapak.jpg', 1),
 ('50', N'Kapadokya', N'İç Anadolu',           310000, 38.643100, 34.828900, N'Nisan – Haziran, Eylül – Ekim',
   N'Peri bacalarının ülkesi',
   N'Kapadokya, İç Anadolu Bölgesi''nde yer alan; peri bacaları, vadileri, yeraltı şehirleri ve sıcak hava balonlarıyla dünyaca ünlü bir turizm bölgesidir.',
   N'/img/sehirler/kapadokya-kapak.jpg', 1),
 ('61', N'Trabzon',   N'Karadeniz',            819000, 41.002700, 39.716800, N'Haziran – Eylül',
   N'Yaylaların ve Sümela''nın şehri',
   N'Trabzon, Karadeniz Bölgesi''nde yer alan; Sümela Manastırı, yaylaları, gölleri ve yeşil doğasıyla tanınan önemli bir turizm şehridir.',
   N'/img/sehirler/trabzon-kapak.jpg', 0),
 ('16', N'Bursa',     N'Marmara',            3214571, 40.188500, 29.061000, N'Nisan – Mayıs, Aralık – Şubat (kayak)',
   N'Osmanlı''nın ilk başkenti',
   N'Bursa, Marmara Bölgesi''nde yer alan; Osmanlı''nın ilk başkenti olarak tarihî yapıları, Uludağ''ı, kaplıcaları ve İskender kebabıyla tanınan önemli bir şehirdir.',
   N'/img/sehirler/bursa-kapak.jpg', 0),
 ('47', N'Mardin',    N'Güneydoğu Anadolu',    890000, 37.321200, 40.724500, N'Nisan – Haziran, Eylül – Ekim',
   N'Taşın ve kadim kültürlerin şehri',
   N'Mardin, Güneydoğu Anadolu Bölgesi''nde yer alan; taş evleri, medreseleri, manastırları ve Mezopotamya Ovası manzarasıyla tanınan tarihî bir turizm şehridir.',
   N'/img/sehirler/mardin-kapak.jpg', 1),
 ('48', N'Muğla',     N'Ege',                1066736, 37.215300, 28.363600, N'Mayıs – Ekim',
   N'Bodrum, Marmaris, Fethiye, Dalyan',
   N'Muğla, Ege ve Akdeniz''in birleştiği bölgede yer alan; Bodrum, Marmaris, Fethiye ve Dalyan gibi ünlü tatil merkezleriyle tanınan önemli bir turizm şehridir.',
   N'/img/sehirler/mugla-kapak.jpg', 1),
 ('20', N'Pamukkale', N'Ege',                1056332, 37.913700, 29.118700, N'Nisan – Haziran, Eylül – Ekim',
   N'Pamuktan beyaz travertenler',
   N'Pamukkale, Ege Bölgesi''nde Denizli''de yer alan; beyaz travertenleri, termal suları ve Hierapolis Antik Kenti ile UNESCO Dünya Mirası Listesi''nde bulunan eşsiz bir turizm bölgesidir.',
   N'/img/sehirler/pamukkale-kapak.jpg', 0)
) AS v(Plaka, Ad, Bolge, Nufus, Enlem, Boylam, Donem, Slogan, Aciklama, Kapak, Onecikan)
JOIN dbo.Bolgeler b ON b.BolgeAdi = v.Bolge;
GO

-- Gezilecek yerler (geçici tabloyla yüklenir)
CREATE TABLE #Y (Plaka CHAR(2) COLLATE DATABASE_DEFAULT, Kat CHAR(3) COLLATE DATABASE_DEFAULT, Ad NVARCHAR(120) COLLATE DATABASE_DEFAULT, Ilce NVARCHAR(60) COLLATE DATABASE_DEFAULT, Ucret DECIMAL(10,2), Sure SMALLINT, Puan DECIMAL(3,2));
INSERT INTO #Y VALUES
-- Antalya
('07','TAR',N'Kaleiçi',N'Muratpaşa',0,120,4.7),
('07','TAR',N'Hadrian Kapısı (Üçkapılar)',N'Muratpaşa',0,20,4.5),
('07','ANT',N'Aspendos Antik Tiyatrosu',N'Serik',400,90,4.8),
('07','ANT',N'Perge Antik Kenti',N'Aksu',350,120,4.6),
('07','ANT',N'Side Antik Kenti',N'Manavgat',300,150,4.7),
('07','PLJ',N'Konyaaltı Plajı',N'Konyaaltı',0,240,4.5),
('07','DOG',N'Köprülü Kanyon',N'Manavgat',100,240,4.8),
('07','MUZ',N'Antalya Arkeoloji Müzesi',N'Muratpaşa',250,120,4.8),
('07','DIN',N'Yivli Minare',N'Muratpaşa',0,20,4.6),
('07','EGL',N'Antalya Marina',N'Muratpaşa',0,90,4.5),
('07','EGL',N'Tekne turları',N'Muratpaşa',600,240,4.4),
-- İstanbul
('34','DIN',N'Ayasofya',N'Fatih',0,90,4.9),
('34','TAR',N'Topkapı Sarayı',N'Fatih',1500,180,4.8),
('34','DIN',N'Sultanahmet Camii (Mavi Cami)',N'Fatih',0,45,4.8),
('34','TAR',N'Yerebatan Sarnıcı',N'Fatih',900,45,4.7),
('34','TAR',N'Galata Kulesi',N'Beyoğlu',1500,60,4.6),
('34','TAR',N'Dolmabahçe Sarayı',N'Beşiktaş',1000,120,4.7),
('34','DIN',N'Süleymaniye Camii',N'Fatih',0,60,4.8),
('34','TAR',N'Rumeli Hisarı',N'Sarıyer',200,60,4.5),
('34','CAR',N'Kapalıçarşı',N'Fatih',0,120,4.5),
('34','DOG',N'Pierre Loti Tepesi',N'Eyüpsultan',0,90,4.6),
('34','MUZ',N'İstanbul Modern',N'Beyoğlu',600,120,4.6),
('34','EGL',N'Boğaz Turu',N'Fatih',400,120,4.7),
('34','EGL',N'İstiklal Caddesi',N'Beyoğlu',0,120,4.5),
('34','CAR',N'Mısır Çarşısı',N'Fatih',0,60,4.5),
('34','EGL',N'Adalar Gezisi',N'Adalar',300,360,4.6),
-- İzmir
('35','ANT',N'Efes Antik Kenti',N'Selçuk',900,180,4.9),
('35','ANT',N'Bergama Akropolü (Pergamon)',N'Bergama',600,150,4.8),
('35','DIN',N'Meryem Ana Evi',N'Selçuk',250,60,4.7),
('35','DIN',N'Hisar Camii',N'Konak',0,20,4.4),
('35','CAR',N'Alaçatı Sokakları',N'Çeşme',0,180,4.8),
-- Kapadokya
('50','MUZ',N'Göreme Açık Hava Müzesi',N'Göreme',600,150,4.9),
('50','TAR',N'Uçhisar Kalesi',N'Uçhisar',300,60,4.7),
('50','TAR',N'Derinkuyu Yeraltı Şehri',N'Derinkuyu',400,90,4.7),
('50','MUZ',N'Zelve Açık Hava Müzesi',N'Avanos',300,90,4.6),
('50','DIN',N'Selime Katedrali',N'Güzelyurt',200,60,4.6),
('50','DOG',N'Güvercinlik Vadisi',N'Uçhisar',0,120,4.7),
('50','DOG',N'Kızılçukur Vadisi',N'Göreme',0,120,4.8),
('50','DOG',N'Paşabağ (Rahipler Vadisi)',N'Avanos',0,60,4.7),
('50','DOG',N'Ihlara Vadisi',N'Güzelyurt',200,240,4.8),
('50','MUZ',N'Avanos Çömlek Atölyeleri',N'Avanos',0,90,4.6),
('50','DIN',N'Hacı Bektaş Veli Külliyesi',N'Hacıbektaş',100,90,4.6),
('50','EGL',N'Sıcak Hava Balonu Turu',N'Göreme',7500,180,5.0),
-- Trabzon
('61','DIN',N'Sümela Manastırı',N'Maçka',400,150,4.9),
('61','DIN',N'Kızlar Manastırı',N'Ortahisar',100,60,4.4),
('61','DIN',N'Gülbahar Hatun Camii',N'Ortahisar',0,30,4.5),
('61','TAR',N'Zağnos Köprüsü',N'Ortahisar',0,20,4.3),
('61','DIN',N'Kaymaklı Manastırı',N'Ortahisar',100,60,4.4),
('61','DIN',N'Çarşı Camii',N'Ortahisar',0,20,4.3),
('61','DOG',N'Uzungöl',N'Çaykara',0,240,4.7),
-- Bursa
('16','DIN',N'Ulu Camii',N'Osmangazi',0,45,4.8),
('16','DIN',N'Yeşil Camii',N'Yıldırım',0,45,4.8),
('16','TAR',N'Yeşil Türbe',N'Yıldırım',0,30,4.7),
('16','DIN',N'Muradiye Külliyesi',N'Osmangazi',0,60,4.6),
('16','TAR',N'Osman Gazi ve Orhan Gazi Türbeleri',N'Osmangazi',0,45,4.6),
('16','CAR',N'Koza Han',N'Osmangazi',0,60,4.6),
('16','DIN',N'Emir Sultan Camii',N'Yıldırım',0,30,4.6),
('16','TAR',N'Cumalıkızık Köyü',N'Yıldırım',0,150,4.7),
('16','DOG',N'Uludağ Milli Parkı',N'Osmangazi',0,360,4.7),
-- Mardin
('47','TAR',N'Mardin Kalesi',N'Artuklu',0,60,4.5),
('47','DIN',N'Mardin Ulu Camii',N'Artuklu',0,30,4.5),
('47','DIN',N'Deyrulzafaran Manastırı',N'Artuklu',100,75,4.7),
('47','DIN',N'Mor Gabriel Manastırı',N'Midyat',0,60,4.7),
('47','DIN',N'Kırklar Kilisesi',N'Artuklu',0,30,4.5),
('47','CAR',N'Mardin Eski Şehir',N'Artuklu',0,240,4.8),
('47','EGL',N'Mardin Mutfağı Tadımı',N'Artuklu',750,120,4.7),
-- Muğla
('48','TAR',N'Bodrum Kalesi',N'Bodrum',700,120,4.7),
('48','ANT',N'Letoon Antik Kenti',N'Seydikemer',250,90,4.5),
('48','PLJ',N'Ölüdeniz',N'Fethiye',100,300,4.8),
('48','PLJ',N'İztuzu Plajı',N'Ortaca',50,300,4.8),
('48','DOG',N'Kelebekler Vadisi',N'Fethiye',100,240,4.8),
('48','EGL',N'12 Adalar Tekne Turu',N'Fethiye',1100,420,4.7),
('48','EGL',N'Dalyan Tekne Turu',N'Ortaca',900,360,4.6),
-- Pamukkale
('20','ANT',N'Hierapolis Antik Kenti',N'Pamukkale',700,180,4.9),
('20','ANT',N'Hierapolis Antik Tiyatrosu',N'Pamukkale',0,45,4.7),
('20','ANT',N'Hierapolis Nekropolü',N'Pamukkale',0,60,4.6),
('20','DIN',N'Aziz Philip Martyrionu',N'Pamukkale',0,45,4.5),
('20','ANT',N'Afrodisias Antik Kenti',N'Karacasu',400,180,4.8),
('20','DOG',N'Pamukkale Travertenleri',N'Pamukkale',0,150,4.9);

INSERT INTO dbo.Yerler (SehirId, KategoriId, YerAdi, Ilce, GirisUcreti, OrtZiyaretSuresiDk, OrtalamaPuan)
SELECT s.SehirId, k.KategoriId, y.Ad, y.Ilce, y.Ucret, y.Sure, y.Puan
FROM #Y y
JOIN dbo.Sehirler   s ON s.PlakaKodu   = y.Plaka
JOIN dbo.Kategoriler k ON k.KategoriKodu = y.Kat
ORDER BY y.Plaka, y.Kat;
GO

-- UNESCO işareti
UPDATE dbo.Yerler SET UnescoMirasi = 1
WHERE YerAdi IN (N'Ayasofya', N'Topkapı Sarayı', N'Sultanahmet Camii (Mavi Cami)', N'Süleymaniye Camii',
                 N'Efes Antik Kenti', N'Bergama Akropolü (Pergamon)', N'Göreme Açık Hava Müzesi',
                 N'Hierapolis Antik Kenti', N'Hierapolis Antik Tiyatrosu', N'Hierapolis Nekropolü', N'Pamukkale Travertenleri',
                 N'Afrodisias Antik Kenti', N'Letoon Antik Kenti', N'Cumalıkızık Köyü', N'Ulu Camii', N'Yeşil Camii',
                 N'Yeşil Türbe', N'Muradiye Külliyesi', N'Osman Gazi ve Orhan Gazi Türbeleri', N'Koza Han');

DROP TABLE #Y;
GO
/* Bölüm 2B: oteller, odalar, olanaklar, üyeler, rehberler ve turlar */
USE MertTravelDB;
GO
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO

-- Oteller
CREATE TABLE #O (Plaka CHAR(2) COLLATE DATABASE_DEFAULT, Ad NVARCHAR(120) COLLATE DATABASE_DEFAULT, Tur NVARCHAR(30) COLLATE DATABASE_DEFAULT, Yildiz TINYINT, Ilce NVARCHAR(60) COLLATE DATABASE_DEFAULT, Baz DECIMAL(10,2), Puan DECIMAL(3,1), Kurulus SMALLINT, Tel VARCHAR(20), Aciklama NVARCHAR(300) COLLATE DATABASE_DEFAULT);
INSERT INTO #O VALUES
('07',N'Mert Kaleiçi Konağı',N'Butik Otel',4,N'Muratpaşa',6200,9.1,2012,'+90 242 244 10 01',N'Restore edilmiş Osmanlı konağında, Kaleiçi''nin kalbinde avlulu butik konaklama.'),
('34',N'Boğaz Palace Residence',N'Lüks Otel',5,N'Beşiktaş',18500,9.5,2009,'+90 212 227 50 05',N'Boğaz''a sıfır, tarihî yalı restorasyonu üzerine kurulu ultra lüks otel.'),
('35',N'Alaçatı Taş Konak',N'Butik Otel',4,N'Çeşme',7800,9.2,2010,'+90 232 716 10 09',N'Taş evlerin arasında, avlulu havuzu ve organik kahvaltısıyla butik konaklama.'),
('50',N'Göreme Cave Palace',N'Mağara Otel',5,N'Göreme',12800,9.6,2013,'+90 384 271 50 13',N'Kayaya oyulmuş süitleri, balon izleme terası ve hamamı ile ikonik mağara otel.'),
('61',N'Uzungöl Dağ Evi Resort',N'Resort',4,N'Çaykara',4300,8.9,2014,'+90 462 656 10 17',N'Uzungöl kıyısında, ahşap bungalovlar ve göl manzaralı restoranıyla doğa oteli.'),
('16',N'Çekirge Termal Palace',N'Termal Otel',5,N'Osmangazi',6400,9.0,2011,'+90 224 233 10 21',N'Bursa''nın tarihî kaplıca bölgesinde, kendi termal kaynağına sahip spa oteli.'),
('47',N'Mardin Taş Saray',N'Tarihi Konak',5,N'Artuklu',6800,9.4,2008,'+90 482 212 10 25',N'Mezopotamya Ovası''na bakan teraslı, restore edilmiş taş saray otel.'),
('48',N'Bodrum Lüks Marina Resort',N'Resort',5,N'Bodrum',21000,9.4,2017,'+90 252 316 10 29',N'Marina manzaralı, özel plajlı ve Michelin yıldızlı şeflerle çalışan ultra lüks resort.'),
('20',N'Pamukkale Travertin Termal Hotel',N'Termal Otel',5,N'Pamukkale',5800,8.9,2010,'+90 258 272 10 34',N'Termal havuzları ve spa merkeziyle travertenlere yürüme mesafesinde otel.');

INSERT INTO dbo.Oteller (SehirId, OtelAdi, OtelTuru, YildizSayisi, Ilce, Adres, Telefon, Eposta, KurulusYili, OrtalamaPuan, Aciklama)
SELECT s.SehirId, o.Ad, o.Tur, o.Yildiz, o.Ilce,
       CONCAT(o.Ilce, N', ', s.SehirAdi, N' / Türkiye'),
       o.Tel,
       CONCAT('rezervasyon@', LOWER(TRANSLATE(REPLACE(o.Ad,' ',''), N'ğüşıöçĞÜŞİÖÇ', 'gusiocGUSIOC')), '.com.tr'),
       o.Kurulus, o.Puan, o.Aciklama
FROM #O o JOIN dbo.Sehirler s ON s.PlakaKodu = o.Plaka
ORDER BY o.Plaka, o.Ad;

-- Oda tipleri: her otele 3 tip, 5 yıldızlılara ek olarak Kral Dairesi
INSERT INTO dbo.OdaTipleri (OtelId, OdaTipiAdi, KapasiteKisi, Metrekare, ManzaraTuru, GecelikFiyat, ToplamOda)
SELECT ot.OtelId, t.Ad, t.Kapasite, t.M2 + (ot.YildizSayisi - 3) * 3,
       CASE WHEN t.Ad = N'Standart Oda' THEN N'Bahçe / Şehir' ELSE CASE s.PlakaKodu WHEN '07' THEN N'Deniz' WHEN '34' THEN N'Boğaz' WHEN '35' THEN N'Körfez' WHEN '50' THEN N'Vadi' WHEN '61' THEN N'Dağ / Deniz' WHEN '16' THEN N'Uludağ' WHEN '47' THEN N'Ova' WHEN '48' THEN N'Deniz' ELSE N'Traverten' END END,
       CAST(ROUND(b.Baz * t.Carpan / 10, 0) * 10 AS DECIMAL(10,2)),
       CAST(8 + ((ot.OtelId * 7 + t.Sira * 5) % 23) AS SMALLINT)
FROM dbo.Oteller ot
JOIN dbo.Sehirler s ON s.SehirId = ot.SehirId
JOIN #O b ON b.Ad = ot.OtelAdi
CROSS JOIN (VALUES (1,N'Standart Oda',2,28,1.00),(2,N'Deluxe Oda',3,38,1.35),(3,N'Junior Süit',3,52,1.80),(4,N'Kral Dairesi',4,95,3.20)) t(Sira,Ad,Kapasite,M2,Carpan)
WHERE t.Sira <= 3 OR ot.YildizSayisi = 5;

-- Olanaklar
INSERT INTO dbo.Olanaklar (OlanakAdi, Grup) VALUES
 (N'Ücretsiz Wi-Fi',N'Genel'),(N'Açık Havuz',N'Havuz & Spa'),(N'Kapalı Havuz',N'Havuz & Spa'),(N'Spa & Wellness',N'Havuz & Spa'),
 (N'Türk Hamamı',N'Havuz & Spa'),(N'Fitness Merkezi',N'Spor'),(N'Özel Plaj',N'Deniz'),(N'À la carte Restoran',N'Yeme-İçme'),
 (N'Bar & Lounge',N'Yeme-İçme'),(N'Havalimanı Transferi',N'Ulaşım'),(N'Ücretsiz Otopark',N'Ulaşım'),(N'7/24 Oda Servisi',N'Genel'),
 (N'Evcil Hayvan Kabulü',N'Genel'),(N'Çocuk Kulübü',N'Aile'),(N'Toplantı Salonu',N'İş'),(N'Concierge & Tur Organizasyonu',N'Genel');

-- Olanaklar otelin yıldızına ve türüne göre dağıtılır
INSERT INTO dbo.OtelOlanaklari (OtelId, OlanakId)
SELECT o.OtelId, k.OlanakId
FROM dbo.Oteller o CROSS JOIN dbo.Olanaklar k
WHERE k.OlanakAdi IN (N'Ücretsiz Wi-Fi', N'Concierge & Tur Organizasyonu')
   OR (k.OlanakAdi IN (N'Açık Havuz', N'À la carte Restoran', N'Havalimanı Transferi') AND o.YildizSayisi >= 4)
   OR (k.OlanakAdi IN (N'Spa & Wellness', N'Fitness Merkezi', N'7/24 Oda Servisi', N'Bar & Lounge', N'Türk Hamamı') AND o.YildizSayisi = 5)
   OR (k.OlanakAdi = N'Kapalı Havuz' AND (o.YildizSayisi = 5 OR o.OtelTuru IN (N'Termal Otel', N'Kayak Oteli')))
   OR (k.OlanakAdi = N'Özel Plaj' AND o.OtelTuru = N'Resort' AND o.SehirId IN (SELECT SehirId FROM dbo.Sehirler WHERE PlakaKodu IN ('07','35','48')))
   OR (k.OlanakAdi = N'Çocuk Kulübü' AND o.OtelTuru = N'Resort')
   OR (k.OlanakAdi = N'Toplantı Salonu' AND o.OtelTuru IN (N'Şehir Oteli', N'Lüks Otel'))
   OR (k.OlanakAdi = N'Ücretsiz Otopark' AND o.OtelId % 2 = 0)
   OR (k.OlanakAdi = N'Evcil Hayvan Kabulü' AND o.OtelTuru IN (N'Butik Otel', N'Tarihi Konak'));

DROP TABLE #O;
GO

-- Üyeler
INSERT INTO dbo.Uyeler (Ad, Soyad, Eposta, SifreHash, Telefon, Ulke, DogumTarihi, UyelikSeviyesi, KayitTarihi)
SELECT v.Ad, v.Soyad,
       CONCAT(LOWER(TRANSLATE(v.Ad,    N'ğüşıöçĞÜŞİÖÇéèàäñ', 'gusiocGUSIOCeeaan')), '.',
              LOWER(TRANSLATE(v.Soyad, N'ğüşıöçĞÜŞİÖÇéèàäñ', 'gusiocGUSIOCeeaan')), v.Id, '@',
              CASE v.Ulke WHEN N'Türkiye' THEN 'gmail.com' WHEN N'Almanya' THEN 'web.de' WHEN N'İngiltere' THEN 'outlook.com' WHEN N'Rusya' THEN 'mail.ru' ELSE 'icloud.com' END),
       HASHBYTES('SHA2_256', CONCAT('MertTravel!', v.Id, v.Soyad)),
       CONCAT(CASE v.Ulke WHEN N'Türkiye' THEN '+90 5' WHEN N'Almanya' THEN '+49 15' WHEN N'İngiltere' THEN '+44 77' WHEN N'Rusya' THEN '+7 9' WHEN N'Fransa' THEN '+33 6' WHEN N'ABD' THEN '+1 55' WHEN N'Hollanda' THEN '+31 6' WHEN N'Japonya' THEN '+81 90' WHEN N'Suudi Arabistan' THEN '+966 5' ELSE '+39 3' END,
              RIGHT(CONCAT('00000000', (v.Id * 7919 + 1234567) % 100000000), 8)),
       v.Ulke,
       DATEADD(DAY, (v.Id * 211) % 9500, '1968-03-01'),
       v.Seviye,
       DATEADD(DAY, (v.Id * 17) % 600, '2025-01-05')
FROM (VALUES
 (1,N'Ayşe',N'Yılmaz',N'Türkiye',N'Platinum'),(2,N'Mehmet',N'Kaya',N'Türkiye',N'Gold'),(3,N'Zeynep',N'Demir',N'Türkiye',N'Standart'),
 (4,N'Mustafa',N'Çelik',N'Türkiye',N'Gold'),(5,N'Elif',N'Şahin',N'Türkiye',N'Standart'),(6,N'Ahmet',N'Yıldız',N'Türkiye',N'Standart'),
 (7,N'Fatma',N'Aydın',N'Türkiye',N'Gold'),(8,N'Emre',N'Özdemir',N'Türkiye',N'Standart'),(9,N'Selin',N'Arslan',N'Türkiye',N'Platinum'),
 (10,N'Can',N'Doğan',N'Türkiye',N'Standart'),(11,N'Deniz',N'Kılıç',N'Türkiye',N'Standart'),(12,N'Burak',N'Aslan',N'Türkiye',N'Gold'),
 (13,N'Merve',N'Çetin',N'Türkiye',N'Standart'),(14,N'Kerem',N'Koç',N'Türkiye',N'Standart'),(15,N'Ece',N'Kurt',N'Türkiye',N'Standart'),
 (16,N'Hans',N'Müller',N'Almanya',N'Gold'),(17,N'Anna',N'Schmidt',N'Almanya',N'Standart'),(18,N'Lukas',N'Weber',N'Almanya',N'Standart'),
 (19,N'Julia',N'Fischer',N'Almanya',N'Platinum'),(20,N'Felix',N'Wagner',N'Almanya',N'Standart'),
 (21,N'James',N'Thompson',N'İngiltere',N'Gold'),(22,N'Emily',N'Clarke',N'İngiltere',N'Standart'),(23,N'Oliver',N'Hughes',N'İngiltere',N'Standart'),
 (24,N'Sophie',N'Turner',N'İngiltere',N'Standart'),
 (25,N'Dmitri',N'Ivanov',N'Rusya',N'Gold'),(26,N'Olga',N'Petrova',N'Rusya',N'Standart'),(27,N'Sergei',N'Smirnov',N'Rusya',N'Standart'),
 (28,N'Camille',N'Dubois',N'Fransa',N'Standart'),(29,N'Antoine',N'Laurent',N'Fransa',N'Gold'),
 (30,N'Michael',N'Johnson',N'ABD',N'Platinum'),(31,N'Sarah',N'Williams',N'ABD',N'Standart'),(32,N'David',N'Brown',N'ABD',N'Standart'),
 (33,N'Daan',N'de Vries',N'Hollanda',N'Standart'),(34,N'Sanne',N'Bakker',N'Hollanda',N'Standart'),
 (35,N'Haruto',N'Tanaka',N'Japonya',N'Gold'),(36,N'Yui',N'Sato',N'Japonya',N'Standart'),
 (37,N'Abdullah',N'Al-Harbi',N'Suudi Arabistan',N'Platinum'),(38,N'Fahad',N'Al-Otaibi',N'Suudi Arabistan',N'Gold'),
 (39,N'Giulia',N'Rossi',N'İtalya',N'Standart'),(40,N'Marco',N'Bianchi',N'İtalya',N'Standart')
) v(Id, Ad, Soyad, Ulke, Seviye);
GO

-- Rehberler
INSERT INTO dbo.Rehberler (Ad, Soyad, UzmanlikSehirId, Diller, LisansNo, DeneyimYili, Puan, Telefon)
SELECT v.Ad, v.Soyad, s.SehirId, v.Diller, v.Lisans, v.Deneyim, v.Puan, v.Tel
FROM (VALUES
 (N'Ali Rıza',N'Koçak','07',N'Türkçe, İngilizce, Almanca','TR-A-10234',14,4.8,'+90 532 100 11 01'),
 (N'Nilüfer',N'Erdem','34',N'Türkçe, İngilizce, Fransızca','TR-I-20511',18,4.9,'+90 533 200 22 02'),
 (N'Barış',N'Tunç','35',N'Türkçe, İngilizce, İtalyanca','TR-Z-30177',11,4.7,'+90 534 300 33 03'),
 (N'Gökhan',N'Özkan','50',N'Türkçe, İngilizce, Japonca','TR-N-40302',16,4.9,'+90 535 400 44 04'),
 (N'Hatice',N'Bulut','61',N'Türkçe, İngilizce, Arapça','TR-T-50455',9,4.6,'+90 536 500 55 05'),
 (N'Orhan',N'Karaca','16',N'Türkçe, İngilizce','TR-B-60188',12,4.7,'+90 537 600 66 06'),
 (N'Sevgi',N'Akın','47',N'Türkçe, İngilizce, Arapça, Süryanice','TR-M-70921',15,4.9,'+90 538 700 77 07'),
 (N'Tolga',N'Yurt','48',N'Türkçe, İngilizce, Rusça','TR-G-80064',13,4.8,'+90 539 800 88 08'),
 (N'Pınar',N'Ateş','20',N'Türkçe, İngilizce, Almanca','TR-D-90312',10,4.7,'+90 540 900 99 09')
) v(Ad, Soyad, Plaka, Diller, Lisans, Deneyim, Puan, Tel)
JOIN dbo.Sehirler s ON s.PlakaKodu = v.Plaka;
GO

-- Turlar
INSERT INTO dbo.Turlar (SehirId, YerId, RehberId, TurAdi, TurTipi, SureSaat, KisiBasiFiyat, MaxKatilimci, Dil)
SELECT s.SehirId, y.YerId, r.RehberId, v.TurAdi, v.Tip, v.Sure, v.Fiyat, v.Max, v.Dil
FROM (VALUES
 ('07',N'Aspendos Antik Tiyatrosu',N'Antalya Antik Kentler Turu (Perge-Aspendos-Side)',N'Kültür Turu',9.0,2400,18,N'Türkçe / İngilizce'),
 ('07',N'Köprülü Kanyon',N'Köprülü Kanyon Rafting ve Doğa Turu',N'Macera Turu',10.0,2100,14,N'Türkçe / İngilizce'),
 ('07',N'Tekne turları',N'Antalya Gün Batımı Tekne Turu',N'Deniz Turu',3.0,1300,40,N'Türkçe / İngilizce'),
 ('34',N'Ayasofya',N'Tarihî Yarımada Özel Rehberli Tur',N'Kültür Turu',7.0,3200,12,N'Türkçe / İngilizce / Fransızca'),
 ('34',N'Boğaz Turu',N'Boğaz''da Akşam Yemekli Gemi Turu',N'Deniz Turu',4.0,2800,60,N'Türkçe / İngilizce'),
 ('34',N'Kapalıçarşı',N'Kapalıçarşı ve Mısır Çarşısı Lezzet Turu',N'Gastronomi Turu',4.5,1900,10,N'Türkçe / İngilizce'),
 ('34',N'Adalar Gezisi',N'Prens Adaları Günübirlik Gezi',N'Doğa Turu',8.0,1700,25,N'Türkçe / İngilizce'),
 ('35',N'Efes Antik Kenti',N'Efes ve Meryem Ana Evi Turu',N'Kültür Turu',8.0,2200,20,N'Türkçe / İngilizce / İtalyanca'),
 ('35',N'Alaçatı Sokakları',N'Çeşme–Alaçatı Gurme ve Plaj Turu',N'Gastronomi Turu',9.0,2000,16,N'Türkçe / İngilizce'),
 ('50',N'Sıcak Hava Balonu Turu',N'Gün Doğumu Balon Uçuşu (VIP)',N'Macera Turu',3.0,9500,16,N'Türkçe / İngilizce / Japonca'),
 ('50',N'Göreme Açık Hava Müzesi',N'Kapadokya Kuzey Rotası (Göreme-Zelve-Paşabağ)',N'Kültür Turu',8.0,2300,18,N'Türkçe / İngilizce / Japonca'),
 ('50',N'Derinkuyu Yeraltı Şehri',N'Kapadokya Güney Rotası (Derinkuyu-Ihlara)',N'Kültür Turu',9.0,2500,18,N'Türkçe / İngilizce'),
 ('61',N'Sümela Manastırı',N'Sümela ve Altındere Vadisi Turu',N'Kültür Turu',7.0,1600,20,N'Türkçe / İngilizce / Arapça'),
 ('61',N'Uzungöl',N'Uzungöl ve Yayla Turu',N'Doğa Turu',9.0,1800,20,N'Türkçe / İngilizce / Arapça'),
 ('16',N'Uludağ Milli Parkı',N'Uludağ Kış ve Teleferik Turu',N'Doğa Turu',8.0,2100,20,N'Türkçe / İngilizce'),
 ('16',N'Cumalıkızık Köyü',N'Bursa Osmanlı Mirası ve İskender Turu',N'Gastronomi Turu',7.0,1750,15,N'Türkçe / İngilizce'),
 ('47',N'Mardin Eski Şehir',N'Mardin–Midyat Kültür Turu',N'Kültür Turu',9.0,2600,14,N'Türkçe / İngilizce / Arapça'),
 ('47',N'Mardin Mutfağı Tadımı',N'Mardin Sofrası: Yemek ve Meyhane Kültürü',N'Gastronomi Turu',3.5,1500,10,N'Türkçe / İngilizce'),
 ('48',N'12 Adalar Tekne Turu',N'Fethiye 12 Adalar Özel Tekne Turu',N'Deniz Turu',8.0,1700,22,N'Türkçe / İngilizce / Rusça'),
 ('48',N'Dalyan Tekne Turu',N'Dalyan–Kaunos–İztuzu Turu',N'Deniz Turu',8.0,1500,22,N'Türkçe / İngilizce / Rusça'),
 ('48',N'Bodrum Kalesi',N'Bodrum Kale ve Yarımada Turu',N'Kültür Turu',7.0,2000,16,N'Türkçe / İngilizce'),
 ('20',N'Hierapolis Antik Kenti',N'Hierapolis–Pamukkale Gün Batımı Turu',N'Kültür Turu',6.0,1800,25,N'Türkçe / İngilizce'),
 ('20',N'Afrodisias Antik Kenti',N'Afrodisias Özel Arkeoloji Turu',N'Kültür Turu',8.0,2400,12,N'Türkçe / İngilizce')
) v(Plaka, YerAdi, TurAdi, Tip, Sure, Fiyat, Max, Dil)
JOIN dbo.Sehirler s  ON s.PlakaKodu = v.Plaka
JOIN dbo.Yerler   y  ON y.SehirId = s.SehirId AND y.YerAdi = v.YerAdi
JOIN dbo.Rehberler r ON r.UzmanlikSehirId = s.SehirId;
GO
/* Bölüm 2C: gezi programları, galeri, yorumlar, favoriler, rezervasyonlar, ödemeler ve mesajlar */
USE MertTravelDB;
GO
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO

-- Gezi planlayıcı
INSERT INTO dbo.GeziProgramlari (SehirId, Baslik, GunSayisi, Tema, TahminiButce, Aciklama)
SELECT s.SehirId, v.Baslik, 3, v.Tema, v.Butce, v.Ac
FROM (VALUES
 ('07',N'Antik Akdeniz Rotası',N'Kültür & Deniz',18500,N'Kaleiçi''nden Perge, Aspendos ve Side''ye; Köprülü Kanyon ve gün batımı tekne turuyla tamamlanan 3 günlük rota.'),
 ('34',N'Tarihî Yarımada ve Boğaz',N'Kültür & Lüks',24500,N'Ayasofya, Topkapı ve Dolmabahçe''den Boğaz turuna, Galata ve İstiklal''e uzanan klasik İstanbul programı.'),
 ('35',N'Ege Kültür ve Deniz',N'Kültür & Gastronomi',16000,N'İzmir çarşıları, Efes Antik Kenti ve Alaçatı–Çeşme sahillerini birleştiren 3 gün.'),
 ('50',N'Peri Bacaları Büyüsü',N'Macera & Doğa',32000,N'Gün doğumu balon uçuşu, yeraltı şehirleri, Ihlara Vadisi ve Avanos çömlek atölyesi.'),
 ('61',N'Karadeniz Yayla ve Manastır',N'Doğa & Kültür',14500,N'Sümela Manastırı, Altındere Vadisi, Uzungöl ve yaylalarda Karadeniz lezzetleri.'),
 ('16',N'Osmanlı''nın İlk Başkenti',N'Tarih & Termal',13500,N'Ulu Cami, Koza Han, Yeşil Külliye, Uludağ ve Çekirge kaplıcaları.'),
 ('47',N'Mezopotamya Taş Şehir',N'Kültür & Gastronomi',17500,N'Mardin Eski Şehir, medreseler, Deyrulzafaran, Midyat ve Savur''da 3 gün.'),
 ('48',N'Ege Mavi Yolculuk',N'Deniz & Doğa',29500,N'Bodrum Kalesi, Ölüdeniz, Kelebekler Vadisi, Dalyan ve İztuzu Plajı.'),
 ('20',N'Beyaz Cennet',N'Termal & Antik Kent',12500,N'Pamukkale travertenleri, Hierapolis, Laodikeia ve Afrodisias''ı kapsayan termal rota.')
) v(Plaka, Baslik, Tema, Butce, Ac)
JOIN dbo.Sehirler s ON s.PlakaKodu = v.Plaka;

CREATE TABLE #P (Plaka CHAR(2) COLLATE DATABASE_DEFAULT, Gun TINYINT, Sira TINYINT, Yer NVARCHAR(120) COLLATE DATABASE_DEFAULT, Saat TIME(0), Nt NVARCHAR(200) COLLATE DATABASE_DEFAULT);
INSERT INTO #P VALUES
('07',1,1,N'Kaleiçi','09:30',N'Dar sokaklarda yürüyüş, kahvaltı'),('07',1,2,N'Hadrian Kapısı (Üçkapılar)','11:30',NULL),
('07',1,3,N'Antalya Arkeoloji Müzesi','13:30',N'Müzekart geçerli'),('07',1,4,N'Antalya Marina','17:00',N'Gün batımı ve akşam yemeği'),
('07',2,1,N'Perge Antik Kenti','09:00',N'Sabah serinliğinde gezin'),('07',2,2,N'Aspendos Antik Tiyatrosu','12:00',NULL),
('07',2,3,N'Side Antik Kenti','15:00',N'Apollon Tapınağı''nda gün batımı'),
('07',3,1,N'Köprülü Kanyon','09:00',N'Rafting için yedek kıyafet alın'),('07',3,2,N'Konyaaltı Plajı','15:00',NULL),('07',3,3,N'Tekne turları','18:00',N'Gün batımı turu'),
('34',1,1,N'Ayasofya','09:00',N'Erken saatte kuyruk az'),('34',1,2,N'Sultanahmet Camii (Mavi Cami)','11:00',N'Namaz vakitlerine dikkat'),
('34',1,3,N'Yerebatan Sarnıcı','12:30',NULL),('34',1,4,N'Topkapı Sarayı','14:00',N'Harem bölümü ek bilet'),('34',1,5,N'Kapalıçarşı','17:00',NULL),
('34',2,1,N'Dolmabahçe Sarayı','09:30',N'Pazartesi kapalı'),('34',2,2,N'Boğaz Turu','12:00',NULL),
('34',2,3,N'Rumeli Hisarı','15:00',NULL),('34',2,4,N'Pierre Loti Tepesi','17:30',N'Haliç manzarasında çay'),
('34',3,1,N'Galata Kulesi','10:00',NULL),('34',3,2,N'İstiklal Caddesi','12:00',N'Nostaljik tramvay'),
('34',3,3,N'İstanbul Modern','14:30',NULL),('34',3,4,N'Süleymaniye Camii','17:00',N'Gün batımında Haliç manzarası'),
('50',1,1,N'Sıcak Hava Balonu Turu','05:30',N'Hava durumuna bağlı, önceden rezervasyon'),('50',1,2,N'Göreme Açık Hava Müzesi','09:30',NULL),
('50',1,3,N'Uçhisar Kalesi','13:00',NULL),('50',1,4,N'Güvercinlik Vadisi','16:00',NULL),
('50',2,1,N'Derinkuyu Yeraltı Şehri','09:00',N'Dar geçitler, rahat ayakkabı'),('50',2,2,N'Ihlara Vadisi','12:00',NULL),('50',2,3,N'Selime Katedrali','16:00',NULL),
('50',3,1,N'Zelve Açık Hava Müzesi','09:30',NULL),('50',3,2,N'Paşabağ (Rahipler Vadisi)','11:30',NULL),
('50',3,3,N'Avanos Çömlek Atölyeleri','14:00',N'Kendi çömleğinizi yapın'),('50',3,4,N'Kızılçukur Vadisi','17:30',N'Gün batımı noktası');

INSERT INTO dbo.GeziProgramGunleri (ProgramId, Gun, Sira, YerId, BaslangicSaati, Notlar)
SELECT gp.ProgramId, p.Gun, p.Sira, y.YerId, p.Saat, p.Nt
FROM #P p
JOIN dbo.Sehirler s ON s.PlakaKodu = p.Plaka
JOIN dbo.GeziProgramlari gp ON gp.SehirId = s.SehirId
JOIN dbo.Yerler y ON y.SehirId = s.SehirId AND y.YerAdi = p.Yer;
DROP TABLE #P;
GO

-- Galeri
INSERT INTO dbo.Galeri (SehirId, YerId, DosyaYolu, AltMetin, KapakMi)
SELECT SehirId, NULL, REPLACE(KapakGorsel, '/img/sehirler/', '/img/galeri/'), CONCAT(SehirAdi, N' panoramik şehir manzarası'), 1
FROM dbo.Sehirler;

INSERT INTO dbo.Galeri (SehirId, YerId, DosyaYolu, AltMetin, GenislikPx, YukseklikPx, KapakMi)
SELECT y.SehirId, y.YerId,
       CONCAT('/img/galeri/', s.PlakaKodu, '/',
              LOWER(REPLACE(REPLACE(REPLACE(REPLACE(TRANSLATE(y.YerAdi, N'ğüşıöçĞÜŞİÖÇ', 'gusiocGUSIOC'), ' ', '-'), '(', ''), ')', ''), '.', '')), '.jpg'),
       CONCAT(y.YerAdi, N' - ', s.SehirAdi),
       IIF(y.YerId % 3 = 0, 2560, 1920), IIF(y.YerId % 3 = 0, 1440, 1080), 0
FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId
WHERE y.OrtalamaPuan >= 4.6;
GO

-- Yorumlar (her yer için 12)
INSERT INTO dbo.Yorumlar (UyeId, YerId, Puan, Baslik, YorumMetni, ZiyaretTarihi, YorumTarihi)
SELECT x.UyeId, x.YerId, x.Puan,
       CASE x.Puan
            WHEN 5 THEN CHOOSE(x.v + 1, N'Kesinlikle görülmeli', N'Unutulmaz bir deneyim', N'Büyüleyici')
            WHEN 4 THEN CHOOSE(x.v + 1, N'Çok güzeldi', N'Tavsiye ederim', N'Keyifli bir ziyaret')
            WHEN 3 THEN CHOOSE(x.v + 1, N'Beklentimi karşıladı', N'Fena değil', N'Kalabalıktı')
            ELSE        CHOOSE(x.v + 1, N'Daha iyi olabilirdi', N'Hayal kırıklığı', N'Sezonda yoğun') END,
       CONCAT(x.YerAdi,
              CASE x.Puan
                WHEN 5 THEN CHOOSE(x.v + 1,
                     N' unutulmaz bir deneyimdi. Atmosfer, manzara ve düzen harikaydı; Türkiye''ye gelen herkese tavsiye ederim.',
                     N' beklentilerimin çok üzerindeydi. Rehberli gezmenizi ve erken saatte gitmenizi öneririm.',
                     N' fotoğraflarda gördüğümden bile etkileyiciydi. Ailecek çok keyif aldık, mutlaka tekrar geleceğiz.')
                WHEN 4 THEN CHOOSE(x.v + 1,
                     N' gerçekten güzeldi. Organizasyon ve temizlik iyiydi, ailecek keyifle gezdik.',
                     N' görmeye değer bir yer. Biraz daha fazla bilgilendirme tabelası olsa mükemmel olurdu.',
                     N' güzel bir rota. Otopark ve ulaşım kolaydı; sabah saatlerinde daha sakin.')
                WHEN 3 THEN CHOOSE(x.v + 1,
                     N' ortalama bir deneyimdi; kalabalıktan dolayı sabah erken saatte gitmenizi öneririm.',
                     N' tarihî ve doğal değeri yüksek ama sezonda çok yoğun; önceden bilet almak işe yarıyor.',
                     N' fena değildi, ancak bakım ve temizlik biraz daha iyi olabilirdi.')
                ELSE CHOOSE(x.v + 1,
                     N' beklediğim kadar iyi değildi; yoğun saatlerde sıra ve gürültü deneyimi olumsuz etkiliyor.',
                     N' ücret/performans açısından biraz pahalı geldi, bilgilendirme yetersizdi.',
                     N' hafta sonu çok kalabalık olduğu için keyif alamadık; hafta içi tercih edin.') END),
       x.Ziyaret, DATEADD(DAY, 1 + (x.YerId + x.k) % 5, CAST(x.Ziyaret AS DATETIME2(0)))
FROM (
    SELECT ((y.YerId * 7 + g.value * 11) % 40) + 1 AS UyeId, y.YerId, y.YerAdi, g.value AS k, (y.YerId + g.value) % 3 AS v,
           CAST(CASE WHEN p.v < 2 THEN 2 WHEN p.v > 5 THEN 5 ELSE p.v END AS TINYINT) AS Puan,
           DATEADD(DAY, -((y.YerId * 13 + g.value * 47) % 330 + 5), CAST('2026-12-01' AS DATE)) AS Ziyaret
    FROM dbo.Yerler y CROSS JOIN (SELECT TOP (12) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) AS value FROM sys.all_objects a1 CROSS JOIN sys.all_objects a2) g
    CROSS APPLY (SELECT CAST(ROUND(y.OrtalamaPuan + ((ABS(CHECKSUM(y.YerId, g.value)) % 9) - 4) * 0.4, 0) AS INT) AS v) p -- yer başına 12 yorum
) x;

-- Yerlerin puanı ve yorum sayısı yorumlardan hesaplanır
UPDATE y SET OrtalamaPuan = r.Ort, YorumSayisi = r.Adet
FROM dbo.Yerler y
JOIN (SELECT YerId, CAST(AVG(CAST(Puan AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS Ort, COUNT(*) AS Adet FROM dbo.Yorumlar GROUP BY YerId) r ON r.YerId = y.YerId;
GO

-- Favoriler
INSERT INTO dbo.Favoriler (UyeId, YerId, EklenmeTarihi)
SELECT d.UyeId, d.YerId, DATEADD(HOUR, d.n * 5, CAST('2026-03-01' AS DATETIME2(0)))
FROM (
    SELECT n, UyeId, YerId, ROW_NUMBER() OVER (PARTITION BY UyeId, YerId ORDER BY n) AS rn
    FROM (SELECT g.value AS n, (g.value % 40) + 1 AS UyeId, ((g.value * 53) % (SELECT COUNT(*) FROM dbo.Yerler)) + 1 AS YerId
          FROM (SELECT TOP (220) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) AS value FROM sys.all_objects a1 CROSS JOIN sys.all_objects a2) g) q
) d
WHERE d.rn = 1;
GO

-- Otel rezervasyonları
DECLARE @Bugun DATE = '2026-12-09';
INSERT INTO dbo.Rezervasyonlar (UyeId, OdaTipId, GirisTarihi, CikisTarihi, YetiskinSayisi, CocukSayisi, GecelikFiyat, KdvOrani, ToplamTutar, Durum, OzelIstek, OlusturmaTarihi)
SELECT b.UyeId, b.OdaTipId, b.Giris, b.Cikis, b.Yetiskin,
       IIF(b.n % 4 = 0 AND b.Kapasite - b.Yetiskin >= 1, 1, 0),
       b.Fiyat, 10,
       CAST(ROUND(b.Fiyat * b.Gece * 1.10, 2) AS DECIMAL(12,2)),
       CASE WHEN b.Cikis <= @Bugun THEN IIF(b.n % 10 = 0, N'İptal', N'Tamamlandı')
            WHEN b.Giris <= @Bugun THEN N'Onaylandı'
            WHEN b.n % 5 = 0 THEN N'Beklemede'
            WHEN b.n % 11 = 0 THEN N'İptal'
            ELSE N'Onaylandı' END,
       CHOOSE(b.n % 6 + 1, NULL, N'Yüksek kat talebi', N'Geç giriş (22:00 sonrası)', N'Doğum günü sürprizi', N'Bebek yatağı', N'Havalimanı transferi'),
       DATEADD(DAY, -(10 + b.n % 40), CAST(b.Giris AS DATETIME2(0)))
FROM (
    SELECT g.value AS n,
           (g.value * 7 % 40) + 1 AS UyeId,
           o.OdaTipId, o.KapasiteKisi AS Kapasite, o.GecelikFiyat AS Fiyat,
           DATEADD(DAY, (g.value * 19) % 400, CAST('2026-01-12' AS DATE)) AS Giris,
           2 + g.value % 6 AS Gece,
           DATEADD(DAY, 2 + g.value % 6, DATEADD(DAY, (g.value * 19) % 400, CAST('2026-01-12' AS DATE))) AS Cikis,
           CASE WHEN o.KapasiteKisi < 1 + g.value % 3 THEN o.KapasiteKisi ELSE 1 + g.value % 3 END AS Yetiskin
    FROM (SELECT TOP (110) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) AS value FROM sys.all_objects a1 CROSS JOIN sys.all_objects a2) g
    JOIN dbo.OdaTipleri o ON o.OdaTipId = (g.value * 11 % (SELECT COUNT(*) FROM dbo.OdaTipleri)) + 1
) b;

-- Ödemeler: tamamlananlar tam ya da iki taksit, onaylananlar %30 ön ödeme
INSERT INTO dbo.Odemeler (RezervasyonId, Tutar, OdemeYontemi, OdemeTarihi, Aciklama)
SELECT r.RezervasyonId,
       CASE WHEN r.Durum = N'Onaylandı' THEN ROUND(r.ToplamTutar * 0.30, 2)
            WHEN r.RezervasyonId % 3 = 0 THEN ROUND(r.ToplamTutar * 0.30, 2)
            ELSE r.ToplamTutar END,
       CHOOSE(r.RezervasyonId % 4 + 1, N'Kredi Kartı', N'Havale/EFT', N'Dijital Cüzdan', N'Kredi Kartı'),
       DATEADD(DAY, 1, r.OlusturmaTarihi),
       CASE WHEN r.Durum = N'Onaylandı' THEN N'Ön ödeme (%30)'
            WHEN r.RezervasyonId % 3 = 0 THEN N'Ön ödeme (%30)' ELSE N'Tam ödeme' END
FROM dbo.Rezervasyonlar r
WHERE r.Durum IN (N'Onaylandı', N'Tamamlandı');

INSERT INTO dbo.Odemeler (RezervasyonId, Tutar, OdemeYontemi, OdemeTarihi, Aciklama)
SELECT r.RezervasyonId, r.ToplamTutar - ROUND(r.ToplamTutar * 0.30, 2), N'Nakit', CAST(r.GirisTarihi AS DATETIME2(0)), N'Bakiye - girişte ödendi'
FROM dbo.Rezervasyonlar r
WHERE r.Durum = N'Tamamlandı' AND r.RezervasyonId % 3 = 0;
GO

-- Tur rezervasyonları
DECLARE @Bugun2 DATE = '2026-12-09';
INSERT INTO dbo.TurRezervasyonlari (TurId, UyeId, TurTarihi, KatilimciSayisi, ToplamTutar, Durum, OlusturmaTarihi)
SELECT t.TurId, (g.value * 9 % 40) + 1, d.Tarih, 1 + g.value % 5,
       t.KisiBasiFiyat * (1 + g.value % 5),
       CASE WHEN d.Tarih < @Bugun2 THEN IIF(g.value % 12 = 0, N'İptal', N'Tamamlandı')
            WHEN g.value % 7 = 0 THEN N'Beklemede' ELSE N'Onaylandı' END,
       DATEADD(DAY, -(5 + g.value % 20), CAST(d.Tarih AS DATETIME2(0)))
FROM (SELECT TOP (75) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) AS value FROM sys.all_objects a1 CROSS JOIN sys.all_objects a2) g
JOIN dbo.Turlar t ON t.TurId = (g.value * 5 % (SELECT COUNT(*) FROM dbo.Turlar)) + 1
CROSS APPLY (SELECT DATEADD(DAY, (g.value * 23) % 380, CAST('2026-02-01' AS DATE)) AS Tarih) d;
GO

-- İletişim mesajları
INSERT INTO dbo.IletisimMesajlari (AdSoyad, Eposta, Konu, Mesaj, GonderimTarihi, Okundu) VALUES
 (N'Ayşe Yılmaz','ayse.yilmaz1@gmail.com',N'Kapadokya balon turu',N'Merhaba, Mayıs ayında 4 kişilik bir balon turu için yer ayırtmak istiyorum. Uygun tarihler hakkında bilgi alabilir miyim?','2026-02-14T10:12:00',1),
 (N'Hans Müller','hans.muller16@web.de',N'Group booking Istanbul',N'We are a group of 12 travellers and would like a private guide for 3 days in Istanbul in September. Please send an offer.','2026-03-02T09:30:00',1),
 (N'Elif Şahin','elif.sahin5@gmail.com',N'Otel iptal koşulları',N'Rezervasyonumu 7 gün önceden iptal edersem ücret iadesi yapılıyor mu?','2026-03-19T18:45:00',1),
 (N'James Thompson','james.thompson21@outlook.com',N'Antalya itinerary',N'Could you recommend a 5-day itinerary for Antalya with kids aged 6 and 9?','2026-04-07T14:05:00',0),
 (N'Mehmet Kaya','mehmet.kaya2@gmail.com',N'Mardin tur fiyatları',N'Mardin–Midyat kültür turunun güncel fiyatlarını ve dahil olan hizmetleri öğrenmek istiyorum.','2026-04-21T11:20:00',0);
GO
-- Ek kayıtlar: her tabloda en az 10 kayıt olması için Çanakkale ve yurt dışı bölgeler
INSERT INTO dbo.Bolgeler (BolgeAdi) VALUES (N'Avrupa'),(N'Asya'),(N'Amerika');

INSERT INTO dbo.Kategoriler (KategoriKodu, KategoriAdi, Aciklama) VALUES
 ('ANI', N'Anıtlar ve Şehitlikler', N'Anıtlar, şehitlikler ve tarihî alanlar');

INSERT INTO dbo.Sehirler (PlakaKodu, SehirAdi, BolgeId, Nufus, Enlem, Boylam, EnIyiDonem, Slogan, Aciklama, KapakGorsel, OneCikan)
SELECT '17', N'Çanakkale', BolgeId, 570499, 40.155300, 26.414200, N'Nisan – Haziran, Eylül – Ekim',
       N'Tarihin ve boğazın şehri',
       N'Çanakkale, Marmara Bölgesi''nde yer alan; Truva Antik Kenti, şehitlikleri, boğazı ve adalarıyla tanınan önemli bir turizm şehridir.',
       N'/img/sehirler/canakkale-kapak.jpg', 0
FROM dbo.Bolgeler WHERE BolgeAdi = N'Marmara';

DECLARE @SehirId INT = (SELECT SehirId FROM dbo.Sehirler WHERE PlakaKodu = '17');

INSERT INTO dbo.Yerler (SehirId, KategoriId, YerAdi, Ilce, GirisUcreti, OrtZiyaretSuresiDk, UnescoMirasi)
SELECT @SehirId, k.KategoriId, v.Ad, v.Ilce, v.Ucret, v.Sure, v.Unesco
FROM (VALUES
 (1, 'ANT', N'Truva Antik Kenti',            N'Merkez',   500, 150, 1),
 (2, 'ANT', N'Assos Antik Kenti',            N'Ayvacık',  200, 120, 0),
 (3, 'TAR', N'Çimenlik Kalesi',              N'Merkez',   100,  90, 0),
 (4, 'ANI', N'Çanakkale Şehitler Abidesi',   N'Eceabat',    0,  90, 0),
 (5, 'PLJ', N'Ayazma Plajı',                 N'Bozcaada',   0, 180, 0)
) v(Sira, Kat, Ad, Ilce, Ucret, Sure, Unesco)
JOIN dbo.Kategoriler k ON k.KategoriKodu = v.Kat
ORDER BY v.Sira;

INSERT INTO dbo.Yorumlar (UyeId, YerId, Puan, Baslik, YorumMetni, ZiyaretTarihi, YorumTarihi)
SELECT v.UyeId, y.YerId, v.Puan, v.Baslik, v.Metin, v.Ziyaret, DATEADD(DAY, 2, CAST(v.Ziyaret AS DATETIME2(0)))
FROM (VALUES
 (1,  1, N'Truva Antik Kenti', 5, N'Çok etkileyici', N'Kazı alanı ve müze birlikte gezilince çok anlamlı.', CAST('2026-05-10' AS DATE)),
 (2,  8, N'Truva Antik Kenti', 4, N'Güzeldi', N'Yazın gölge az, sabah erken gidin.', '2026-06-14'),
 (3, 21, N'Truva Antik Kenti', 5, N'Harika', N'Rehberle gezince tarihi daha iyi anladık.', '2026-09-05'),
 (4,  3, N'Assos Antik Kenti', 5, N'Manzara muhteşem', N'Athena Tapınağı''ndan deniz manzarası çok güzel.', '2026-05-22'),
 (5, 12, N'Assos Antik Kenti', 4, N'Güzel bir gün', N'Yokuş biraz yorucu ama değiyor.', '2026-07-03'),
 (6, 17, N'Assos Antik Kenti', 4, N'Beğendik', N'Liman kısmında yemek de yedik, keyifliydi.', '2026-08-19'),
 (7,  5, N'Çimenlik Kalesi', 4, N'Bilgilendirici', N'Müze bölümü güzel düzenlenmiş.', '2026-03-18'),
 (8, 14, N'Çimenlik Kalesi', 4, N'Güzel', N'Merkeze yakın, yürüyerek gidilebiliyor.', '2026-04-25'),
 (9, 26, N'Çimenlik Kalesi', 3, N'Fena değil', N'Kısa sürede geziliyor.', '2026-07-11'),
 (10, 2, N'Çanakkale Şehitler Abidesi', 5, N'Çok duygulandık', N'Herkesin görmesi gereken bir yer.', '2026-03-18'),
 (11, 7, N'Çanakkale Şehitler Abidesi', 5, N'Anlamlı', N'Çocuklarla gittik, çok etkilendiler.', '2026-04-23'),
 (12, 10, N'Çanakkale Şehitler Abidesi', 5, N'Mutlaka gidin', N'Çevre düzenlemesi ve manzara çok iyi.', '2026-10-29'),
 (13, 9, N'Ayazma Plajı', 4, N'Suyu serin', N'Deniz tertemiz ama biraz soğuk.', '2026-07-20'),
 (14, 15, N'Ayazma Plajı', 5, N'Çok güzel', N'Kumu ve denizi harika.', '2026-08-02'),
 (15, 24, N'Ayazma Plajı', 4, N'Keyifliydi', N'Hafta sonu kalabalık oluyor.', '2026-08-15')
) v(Sira, UyeId, Yer, Puan, Baslik, Metin, Ziyaret)
JOIN dbo.Yerler y ON y.SehirId = @SehirId AND y.YerAdi = v.Yer
ORDER BY v.Sira;

UPDATE y SET OrtalamaPuan = r.Ort, YorumSayisi = r.Adet
FROM dbo.Yerler y
JOIN (SELECT YerId, CAST(AVG(CAST(Puan AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS Ort, COUNT(*) AS Adet FROM dbo.Yorumlar GROUP BY YerId) r ON r.YerId = y.YerId
WHERE y.SehirId = @SehirId;

INSERT INTO dbo.Oteller (SehirId, OtelAdi, OtelTuru, YildizSayisi, Ilce, Adres, Telefon, Eposta, KurulusYili, OrtalamaPuan, Aciklama) VALUES
 (@SehirId, N'Çanakkale Kordon Butik Otel', N'Butik Otel', 4, N'Merkez', N'Merkez, Çanakkale / Türkiye', '+90 286 217 10 37',
  'rezervasyon@canakkalekordonbutikotel.com.tr', 2015, 8.8, N'Kordon boyunda, boğaz manzaralı odaları olan butik otel.');
DECLARE @OtelId INT = (SELECT OtelId FROM dbo.Oteller WHERE OtelAdi = N'Çanakkale Kordon Butik Otel');

INSERT INTO dbo.OdaTipleri (OtelId, OdaTipiAdi, KapasiteKisi, Metrekare, ManzaraTuru, GecelikFiyat, ToplamOda) VALUES
 (@OtelId, N'Standart Oda', 2, 31, N'Bahçe / Şehir', 4800, 14),
 (@OtelId, N'Deluxe Oda',   3, 41, N'Boğaz',         6480, 19),
 (@OtelId, N'Junior Süit',  3, 55, N'Boğaz',         8640, 24);

INSERT INTO dbo.OtelOlanaklari (OtelId, OlanakId)
SELECT @OtelId, OlanakId FROM dbo.Olanaklar
WHERE OlanakAdi IN (N'Ücretsiz Wi-Fi', N'Açık Havuz', N'À la carte Restoran', N'Havalimanı Transferi',
                    N'Ücretsiz Otopark', N'Evcil Hayvan Kabulü', N'Concierge & Tur Organizasyonu');

INSERT INTO dbo.Rehberler (Ad, Soyad, UzmanlikSehirId, Diller, LisansNo, DeneyimYili, Puan, Telefon) VALUES
 (N'Serkan', N'Yalçın', @SehirId, N'Türkçe, İngilizce', 'TR-C-70412', 10, 4.7, '+90 541 200 10 10');

INSERT INTO dbo.Turlar (SehirId, YerId, RehberId, TurAdi, TurTipi, SureSaat, KisiBasiFiyat, MaxKatilimci, Dil)
SELECT @SehirId, y.YerId, r.RehberId, N'Truva ve Şehitlikler Turu', N'Kültür Turu', 8.0, 1700, 20, N'Türkçe / İngilizce'
FROM dbo.Yerler y JOIN dbo.Rehberler r ON r.UzmanlikSehirId = y.SehirId
WHERE y.SehirId = @SehirId AND y.YerAdi = N'Truva Antik Kenti';

INSERT INTO dbo.GeziProgramlari (SehirId, Baslik, GunSayisi, Tema, TahminiButce, Aciklama) VALUES
 (@SehirId, N'Boğazın İki Yakası', 3, N'Tarih & Deniz', 13000, N'Truva, Çimenlik Kalesi, şehitlikler ve Assos''u kapsayan 3 günlük rota.');

INSERT INTO dbo.GeziProgramGunleri (ProgramId, Gun, Sira, YerId, BaslangicSaati, Notlar)
SELECT gp.ProgramId, v.Gun, v.Sira, y.YerId, v.Saat, v.Nt
FROM (VALUES
 (1, 1, N'Truva Antik Kenti',          CAST('09:30' AS TIME(0)), N'Müze ile birlikte gezin'),
 (1, 2, N'Çimenlik Kalesi',            '15:00', NULL),
 (2, 1, N'Çanakkale Şehitler Abidesi', '10:00', N'Feribot saatlerine bakın'),
 (3, 1, N'Assos Antik Kenti',          '10:00', N'Rahat ayakkabı giyin')
) v(Gun, Sira, Yer, Saat, Nt)
JOIN dbo.Yerler y ON y.SehirId = @SehirId AND y.YerAdi = v.Yer
JOIN dbo.GeziProgramlari gp ON gp.SehirId = @SehirId
ORDER BY v.Gun, v.Sira;

INSERT INTO dbo.Galeri (SehirId, YerId, DosyaYolu, AltMetin, KapakMi)
SELECT @SehirId, NULL, N'/img/galeri/canakkale-kapak.jpg', N'Çanakkale panoramik şehir manzarası', 1;
INSERT INTO dbo.Galeri (SehirId, YerId, DosyaYolu, AltMetin)
SELECT @SehirId, YerId, N'/img/galeri/17/truva-antik-kenti.jpg', N'Truva Antik Kenti - Çanakkale'
FROM dbo.Yerler WHERE SehirId = @SehirId AND YerAdi = N'Truva Antik Kenti';

INSERT INTO dbo.IletisimMesajlari (AdSoyad, Eposta, Konu, Mesaj, GonderimTarihi, Okundu) VALUES
 (N'Selin Arslan','selin.arslan9@gmail.com',N'Truva turu',N'Truva ve Şehitlikler Turu hafta sonları da yapılıyor mu?','2026-05-06T13:40:00',1),
 (N'Anna Schmidt','anna.schmidt17@web.de',N'Hotel question',N'Is breakfast included in the Göreme Cave Palace room price?','2026-06-11T08:25:00',1),
 (N'Gökhan Yavuz','gokhan.yavuz@example.com',N'Bursa gezi programı',N'Bursa programını iki güne indirmek mümkün mü?','2026-08-17T16:10:00',1),
 (N'Emily Clarke','emily.clarke22@outlook.com',N'Pamukkale tickets',N'Do we need to buy the Hierapolis tickets in advance?','2026-09-24T10:55:00',0),
 (N'Deniz Kılıç','deniz.kilic11@gmail.com',N'Üyelik seviyesi',N'Gold üyeliğe geçmek için ne kadar harcama yapmak gerekiyor?','2026-11-12T20:05:00',0);

-- Eklenen kayıtlar log tablosuna yazılır
INSERT INTO dbo.IslemLoglari (TabloAdi, Islem, KayitId, Aciklama)
SELECT x.Tablo, 'INSERT', x.Id, CONCAT(N'Yeni kayıt: ', x.Ad)
FROM (
    SELECT 1 AS Sira, N'Bolgeler' AS Tablo, BolgeId AS Id, BolgeAdi AS Ad FROM dbo.Bolgeler WHERE BolgeAdi IN (N'Avrupa', N'Asya', N'Amerika')
    UNION ALL SELECT 2, N'Kategoriler', KategoriId, KategoriAdi FROM dbo.Kategoriler WHERE KategoriKodu = 'ANI'
    UNION ALL SELECT 3, N'Sehirler', SehirId, SehirAdi FROM dbo.Sehirler WHERE SehirId = @SehirId
    UNION ALL SELECT 4, N'Yerler', YerId, YerAdi FROM dbo.Yerler WHERE SehirId = @SehirId
    UNION ALL SELECT 5, N'Oteller', OtelId, OtelAdi FROM dbo.Oteller WHERE OtelId = @OtelId
    UNION ALL SELECT 6, N'Rehberler', RehberId, CONCAT(Ad, N' ', Soyad) FROM dbo.Rehberler WHERE UzmanlikSehirId = @SehirId
) x
ORDER BY x.Sira, x.Id;
GO
/* Bölüm 3: index, fonksiyon, view, stored procedure ve trigger tanımları */
USE MertTravelDB;
GO
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;
GO

-- Indexler (PK ve UNIQUE kısıtlarının otomatik indexlerine ek olarak)
-- Şehir ve bölge
CREATE NONCLUSTERED INDEX IX_Sehirler_Bolge        ON dbo.Sehirler (BolgeId) INCLUDE (SehirAdi, Nufus);
-- Gezilecek yerler: şehir ve kategoriye göre listeleme
CREATE NONCLUSTERED INDEX IX_Yerler_Sehir_Kategori ON dbo.Yerler (SehirId, KategoriId) INCLUDE (YerAdi, OrtalamaPuan, GirisUcreti, OrtZiyaretSuresiDk);
CREATE NONCLUSTERED INDEX IX_Yerler_Kategori       ON dbo.Yerler (KategoriId) INCLUDE (SehirId, YerAdi);
-- Yer adı araması
CREATE NONCLUSTERED INDEX IX_Yerler_YerAdi         ON dbo.Yerler (YerAdi);
-- En yüksek puanlılar (yalnızca aktif yerler)
CREATE NONCLUSTERED INDEX IX_Yerler_Puan_Aktif     ON dbo.Yerler (OrtalamaPuan DESC) INCLUDE (YerAdi, SehirId) WHERE Aktif = 1;
-- Ücretsiz yerler ve UNESCO alanları
CREATE NONCLUSTERED INDEX IX_Yerler_Ucretsiz       ON dbo.Yerler (SehirId) INCLUDE (YerAdi, KategoriId) WHERE GirisUcreti = 0;
CREATE NONCLUSTERED INDEX IX_Yerler_Unesco         ON dbo.Yerler (SehirId) INCLUDE (YerAdi, OrtalamaPuan) WHERE UnescoMirasi = 1;
-- Oteller
CREATE NONCLUSTERED INDEX IX_Oteller_Sehir_Yildiz  ON dbo.Oteller (SehirId, YildizSayisi DESC) INCLUDE (OtelAdi, OtelTuru, OrtalamaPuan) WHERE Aktif = 1;
CREATE NONCLUSTERED INDEX IX_Oteller_Tur           ON dbo.Oteller (OtelTuru) INCLUDE (OtelAdi, SehirId);
CREATE NONCLUSTERED INDEX IX_OdaTipleri_Otel_Fiyat ON dbo.OdaTipleri (OtelId, GecelikFiyat) INCLUDE (OdaTipiAdi, KapasiteKisi, ToplamOda);
CREATE NONCLUSTERED INDEX IX_OtelOlanaklari_Olanak ON dbo.OtelOlanaklari (OlanakId, OtelId);
-- Üyeler
CREATE NONCLUSTERED INDEX IX_Uyeler_Soyad_Ad       ON dbo.Uyeler (Soyad, Ad);
CREATE NONCLUSTERED INDEX IX_Uyeler_Ulke_Seviye    ON dbo.Uyeler (Ulke, UyelikSeviyesi);
-- Yorum ve favori
CREATE NONCLUSTERED INDEX IX_Yorumlar_Yer          ON dbo.Yorumlar (YerId) INCLUDE (Puan, UyeId);
CREATE NONCLUSTERED INDEX IX_Yorumlar_Uye          ON dbo.Yorumlar (UyeId) INCLUDE (YerId, Puan);
CREATE NONCLUSTERED INDEX IX_Favoriler_Yer         ON dbo.Favoriler (YerId);
-- Rezervasyon: üye geçmişi, oda müsaitliği, onaylı rezervasyonlar
CREATE NONCLUSTERED INDEX IX_Rez_Uye_Giris         ON dbo.Rezervasyonlar (UyeId, GirisTarihi DESC) INCLUDE (Durum, ToplamTutar);
CREATE NONCLUSTERED INDEX IX_Rez_Oda_Tarih         ON dbo.Rezervasyonlar (OdaTipId, GirisTarihi, CikisTarihi) INCLUDE (Durum);
CREATE NONCLUSTERED INDEX IX_Rez_Onayli            ON dbo.Rezervasyonlar (GirisTarihi) INCLUDE (ToplamTutar, UyeId) WHERE Durum = N'Onaylandı';
CREATE NONCLUSTERED INDEX IX_Odemeler_Rez          ON dbo.Odemeler (RezervasyonId) INCLUDE (Tutar, OdemeYontemi);
-- Tur
CREATE NONCLUSTERED INDEX IX_Turlar_Sehir_Tip      ON dbo.Turlar (SehirId, TurTipi) INCLUDE (TurAdi, KisiBasiFiyat);
CREATE NONCLUSTERED INDEX IX_Turlar_Rehber         ON dbo.Turlar (RehberId);
CREATE NONCLUSTERED INDEX IX_TurRez_Tur_Tarih      ON dbo.TurRezervasyonlari (TurId, TurTarihi) INCLUDE (KatilimciSayisi, ToplamTutar, Durum);
CREATE NONCLUSTERED INDEX IX_TurRez_Uye            ON dbo.TurRezervasyonlari (UyeId);
-- Gezi planlayıcı, galeri, iletişim ve log
CREATE NONCLUSTERED INDEX IX_ProgramGun_Yer        ON dbo.GeziProgramGunleri (YerId);
CREATE NONCLUSTERED INDEX IX_GeziProgram_Sehir     ON dbo.GeziProgramlari (SehirId);
CREATE NONCLUSTERED INDEX IX_Galeri_Sehir          ON dbo.Galeri (SehirId, KapakMi) INCLUDE (DosyaYolu, AltMetin);
CREATE NONCLUSTERED INDEX IX_Galeri_Yer            ON dbo.Galeri (YerId) WHERE YerId IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_Iletisim_Okunmamis    ON dbo.IletisimMesajlari (GonderimTarihi DESC) INCLUDE (AdSoyad, Konu) WHERE Okundu = 0;
CREATE NONCLUSTERED INDEX IX_Log_Tablo_Tarih       ON dbo.IslemLoglari (TabloAdi, Tarih DESC);
GO

-- Fonksiyonlar
CREATE FUNCTION dbo.fn_PuanEtiketi (@Puan DECIMAL(3,2))
RETURNS NVARCHAR(20)
AS
BEGIN
    RETURN CASE WHEN @Puan IS NULL THEN N'Değerlendirilmedi'
                WHEN @Puan >= 4.8 THEN N'Mükemmel'
                WHEN @Puan >= 4.5 THEN N'Çok İyi'
                WHEN @Puan >= 4.0 THEN N'İyi'
                WHEN @Puan >= 3.0 THEN N'Orta'
                ELSE N'Zayıf' END;
END;
GO

CREATE FUNCTION dbo.fn_OdaMusaitSayisi (@OdaTipId INT, @Giris DATE, @Cikis DATE)
RETURNS INT
AS
BEGIN
    DECLARE @Dolu INT = (SELECT COUNT(*) FROM dbo.Rezervasyonlar
                         WHERE OdaTipId = @OdaTipId AND Durum <> N'İptal'
                           AND GirisTarihi < @Cikis AND CikisTarihi > @Giris);
    RETURN ISNULL((SELECT ToplamOda FROM dbo.OdaTipleri WHERE OdaTipId = @OdaTipId), 0) - @Dolu;
END;
GO

-- View'lar
CREATE VIEW dbo.vw_YerDetay
AS
SELECT y.YerId, y.YerAdi, s.SehirAdi, b.BolgeAdi, k.KategoriAdi, y.Ilce, y.GirisUcreti,
       y.OrtZiyaretSuresiDk, y.OrtalamaPuan, dbo.fn_PuanEtiketi(y.OrtalamaPuan) AS PuanEtiketi,
       y.YorumSayisi, y.UnescoMirasi, y.Aciklama
FROM dbo.Yerler y
JOIN dbo.Sehirler s    ON s.SehirId = y.SehirId
JOIN dbo.Bolgeler b    ON b.BolgeId = s.BolgeId
JOIN dbo.Kategoriler k ON k.KategoriId = y.KategoriId
WHERE y.Aktif = 1;
GO

CREATE VIEW dbo.vw_OtelOzet
AS
SELECT o.OtelId, o.OtelAdi, s.SehirAdi, o.OtelTuru, o.YildizSayisi, o.OrtalamaPuan,
       MIN(ot.GecelikFiyat) AS BaslangicFiyati, MAX(ot.GecelikFiyat) AS EnYuksekFiyat,
       COUNT(DISTINCT ot.OdaTipId) AS OdaTipSayisi, SUM(ot.ToplamOda) AS ToplamOdaSayisi,
       (SELECT COUNT(*) FROM dbo.OtelOlanaklari oo WHERE oo.OtelId = o.OtelId) AS OlanakSayisi
FROM dbo.Oteller o
JOIN dbo.Sehirler s    ON s.SehirId = o.SehirId
JOIN dbo.OdaTipleri ot ON ot.OtelId = o.OtelId
WHERE o.Aktif = 1
GROUP BY o.OtelId, o.OtelAdi, s.SehirAdi, o.OtelTuru, o.YildizSayisi, o.OrtalamaPuan;
GO

CREATE VIEW dbo.vw_SehirIstatistik
AS
SELECT s.SehirId, s.SehirAdi, b.BolgeAdi,
       (SELECT COUNT(*) FROM dbo.Yerler y WHERE y.SehirId = s.SehirId)  AS YerSayisi,
       (SELECT CAST(AVG(y.OrtalamaPuan) AS DECIMAL(3,2)) FROM dbo.Yerler y WHERE y.SehirId = s.SehirId) AS OrtYerPuani,
       (SELECT COUNT(*) FROM dbo.Oteller o WHERE o.SehirId = s.SehirId) AS OtelSayisi,
       (SELECT COUNT(*) FROM dbo.Turlar t  WHERE t.SehirId = s.SehirId) AS TurSayisi,
       (SELECT COUNT(*) FROM dbo.GeziProgramlari g WHERE g.SehirId = s.SehirId) AS ProgramSayisi
FROM dbo.Sehirler s JOIN dbo.Bolgeler b ON b.BolgeId = s.BolgeId;
GO

-- Indexed view: şehir ve kategori başına yer sayısı
CREATE VIEW dbo.vw_SehirKategoriYerSayisi WITH SCHEMABINDING
AS
SELECT SehirId, KategoriId, COUNT_BIG(*) AS YerSayisi
FROM dbo.Yerler
WHERE Aktif = 1
GROUP BY SehirId, KategoriId;
GO
CREATE UNIQUE CLUSTERED INDEX UCIX_vw_SehirKategoriYerSayisi ON dbo.vw_SehirKategoriYerSayisi (SehirId, KategoriId);
GO

-- Stored procedure'ler
CREATE PROCEDURE dbo.sp_YerEkle
    @PlakaKodu CHAR(2), @KategoriKodu CHAR(3), @YerAdi NVARCHAR(120), @Ilce NVARCHAR(60) = NULL,
    @GirisUcreti DECIMAL(10,2) = 0, @ZiyaretSuresiDk SMALLINT = 60, @Aciklama NVARCHAR(600) = NULL,
    @YeniYerId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @SehirId INT = (SELECT SehirId FROM dbo.Sehirler WHERE PlakaKodu = @PlakaKodu);
    DECLARE @KatId   INT = (SELECT KategoriId FROM dbo.Kategoriler WHERE KategoriKodu = @KategoriKodu);
    IF @SehirId IS NULL THROW 50010, N'Geçersiz şehir plaka kodu.', 1;
    IF @KatId   IS NULL THROW 50011, N'Geçersiz kategori kodu.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Yerler WHERE SehirId = @SehirId AND YerAdi = @YerAdi) THROW 50012, N'Bu yer şehirde zaten kayıtlı.', 1;

    INSERT INTO dbo.Yerler (SehirId, KategoriId, YerAdi, Ilce, GirisUcreti, OrtZiyaretSuresiDk, Aciklama)
    VALUES (@SehirId, @KatId, @YerAdi, @Ilce, @GirisUcreti, @ZiyaretSuresiDk, @Aciklama);
    SET @YeniYerId = SCOPE_IDENTITY();
    INSERT INTO dbo.IslemLoglari (TabloAdi, Islem, KayitId, Aciklama) VALUES (N'Yerler', 'INSERT', @YeniYerId, CONCAT(N'sp_YerEkle: ', @YerAdi));
END;
GO

CREATE PROCEDURE dbo.sp_YorumEkle
    @UyeId INT, @YerId INT, @Puan TINYINT, @Baslik NVARCHAR(100), @Metin NVARCHAR(1000), @ZiyaretTarihi DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Yorumlar WHERE UyeId = @UyeId AND YerId = @YerId)
        THROW 50020, N'Bu üye bu yer için zaten yorum yapmış.', 1;
    INSERT INTO dbo.Yorumlar (UyeId, YerId, Puan, Baslik, YorumMetni, ZiyaretTarihi)
    VALUES (@UyeId, @YerId, @Puan, @Baslik, @Metin, @ZiyaretTarihi);   -- puanı trigger günceller
END;
GO

CREATE PROCEDURE dbo.sp_OdaMusaitlikSorgula
    @SehirId INT, @Giris DATE, @Cikis DATE, @Kisi TINYINT = 2, @MaxGecelikFiyat DECIMAL(10,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.OtelAdi, o.YildizSayisi, o.OtelTuru, ot.OdaTipId, ot.OdaTipiAdi, ot.KapasiteKisi, ot.ManzaraTuru,
           ot.GecelikFiyat, DATEDIFF(DAY, @Giris, @Cikis) AS Gece,
           CAST(ot.GecelikFiyat * DATEDIFF(DAY, @Giris, @Cikis) * 1.10 AS DECIMAL(12,2)) AS KdvDahilToplam,
           dbo.fn_OdaMusaitSayisi(ot.OdaTipId, @Giris, @Cikis) AS MusaitOda
    FROM dbo.Oteller o
    JOIN dbo.OdaTipleri ot ON ot.OtelId = o.OtelId
    WHERE o.SehirId = @SehirId AND o.Aktif = 1 AND ot.KapasiteKisi >= @Kisi
      AND (@MaxGecelikFiyat IS NULL OR ot.GecelikFiyat <= @MaxGecelikFiyat)
      AND dbo.fn_OdaMusaitSayisi(ot.OdaTipId, @Giris, @Cikis) > 0
    ORDER BY ot.GecelikFiyat;
END;
GO

CREATE PROCEDURE dbo.sp_RezervasyonYap
    @UyeId INT, @OdaTipId INT, @Giris DATE, @Cikis DATE, @Yetiskin TINYINT, @Cocuk TINYINT = 0,
    @OzelIstek NVARCHAR(200) = NULL, @OdemeYontemi NVARCHAR(20) = NULL, @RezervasyonId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @Cikis <= @Giris THROW 50001, N'Çıkış tarihi giriş tarihinden sonra olmalıdır.', 1;
    IF @Giris < CAST(GETDATE() AS DATE) THROW 50002, N'Geçmiş tarih için rezervasyon yapılamaz.', 1;
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @Fiyat DECIMAL(10,2), @Kap TINYINT;
        SELECT @Fiyat = GecelikFiyat, @Kap = KapasiteKisi FROM dbo.OdaTipleri WITH (UPDLOCK, HOLDLOCK) WHERE OdaTipId = @OdaTipId;
        IF @Fiyat IS NULL THROW 50003, N'Oda tipi bulunamadı.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Uyeler WHERE UyeId = @UyeId AND Aktif = 1) THROW 50004, N'Aktif üye bulunamadı.', 1;
        IF @Yetiskin + @Cocuk > @Kap THROW 50005, N'Kişi sayısı oda kapasitesini aşıyor.', 1;
        IF dbo.fn_OdaMusaitSayisi(@OdaTipId, @Giris, @Cikis) < 1 THROW 50006, N'Seçilen tarihlerde müsait oda yok.', 1;

        DECLARE @Gece INT = DATEDIFF(DAY, @Giris, @Cikis);
        DECLARE @Toplam DECIMAL(12,2) = ROUND(@Fiyat * @Gece * 1.10, 2);
        INSERT INTO dbo.Rezervasyonlar (UyeId, OdaTipId, GirisTarihi, CikisTarihi, YetiskinSayisi, CocukSayisi, GecelikFiyat, KdvOrani, ToplamTutar, Durum, OzelIstek)
        VALUES (@UyeId, @OdaTipId, @Giris, @Cikis, @Yetiskin, @Cocuk, @Fiyat, 10, @Toplam, IIF(@OdemeYontemi IS NULL, N'Beklemede', N'Onaylandı'), @OzelIstek);
        SET @RezervasyonId = SCOPE_IDENTITY();

        IF @OdemeYontemi IS NOT NULL   -- %30 ön ödeme
            INSERT INTO dbo.Odemeler (RezervasyonId, Tutar, OdemeYontemi, Aciklama)
            VALUES (@RezervasyonId, ROUND(@Toplam * 0.30, 2), @OdemeYontemi, N'Ön ödeme (%30)');
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.sp_RezervasyonIptal @RezervasyonId INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Durum NVARCHAR(12) = (SELECT Durum FROM dbo.Rezervasyonlar WHERE RezervasyonId = @RezervasyonId);
    IF @Durum IS NULL THROW 50030, N'Rezervasyon bulunamadı.', 1;
    IF @Durum IN (N'Tamamlandı', N'İptal') THROW 50031, N'Bu rezervasyon iptal edilemez.', 1;
    UPDATE dbo.Rezervasyonlar SET Durum = N'İptal' WHERE RezervasyonId = @RezervasyonId;   -- trigger loglar
END;
GO

-- Trigger'lar
-- Yer silinince bağlı kayıtları da siler
CREATE TRIGGER dbo.trg_Yerler_SilmeKaskad ON dbo.Yerler INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Yorumlar          WHERE YerId IN (SELECT YerId FROM deleted);
    DELETE FROM dbo.Favoriler         WHERE YerId IN (SELECT YerId FROM deleted);
    DELETE FROM dbo.Galeri            WHERE YerId IN (SELECT YerId FROM deleted);
    DELETE FROM dbo.GeziProgramGunleri WHERE YerId IN (SELECT YerId FROM deleted);
    UPDATE dbo.Turlar SET YerId = NULL WHERE YerId IN (SELECT YerId FROM deleted);
    INSERT INTO dbo.IslemLoglari (TabloAdi, Islem, KayitId, Aciklama)
    SELECT N'Yerler', 'DELETE', YerId, CONCAT(N'Silinen yer: ', YerAdi) FROM deleted;
    DELETE FROM dbo.Yerler WHERE YerId IN (SELECT YerId FROM deleted);
END;
GO

-- Yorum değişince yerin puanını ve yorum sayısını günceller
CREATE TRIGGER dbo.trg_Yorumlar_PuanGuncelle ON dbo.Yorumlar AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Etkilenen TABLE (YerId INT PRIMARY KEY);
    INSERT INTO @Etkilenen SELECT YerId FROM inserted UNION SELECT YerId FROM deleted;

    UPDATE y SET OrtalamaPuan = r.Ort, YorumSayisi = ISNULL(r.Adet, 0)
    FROM dbo.Yerler y
    JOIN @Etkilenen e ON e.YerId = y.YerId
    LEFT JOIN (SELECT yo.YerId, CAST(AVG(CAST(yo.Puan AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS Ort, COUNT(*) AS Adet
               FROM dbo.Yorumlar yo WHERE yo.YerId IN (SELECT YerId FROM @Etkilenen) GROUP BY yo.YerId) r ON r.YerId = y.YerId;
END;
GO

-- Giriş ücreti değişikliklerini loglar
CREATE TRIGGER dbo.trg_Yerler_UcretLog ON dbo.Yerler AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(GirisUcreti)
        INSERT INTO dbo.IslemLoglari (TabloAdi, Islem, KayitId, Aciklama)
        SELECT N'Yerler', 'UPDATE', i.YerId, CONCAT(i.YerAdi, N': giriş ücreti ', d.GirisUcreti, N' TL -> ', i.GirisUcreti, N' TL')
        FROM inserted i JOIN deleted d ON d.YerId = i.YerId
        WHERE i.GirisUcreti <> d.GirisUcreti;
END;
GO

-- Rezervasyon durumunu loglar, harcamaya göre üyelik seviyesini yükseltir
CREATE TRIGGER dbo.trg_Rezervasyonlar_DurumLog ON dbo.Rezervasyonlar AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.IslemLoglari (TabloAdi, Islem, KayitId, Aciklama)
    SELECT N'Rezervasyonlar', IIF(d.RezervasyonId IS NULL, 'INSERT', 'UPDATE'), i.RezervasyonId,
           CASE WHEN d.RezervasyonId IS NULL THEN CONCAT(N'Yeni rezervasyon (', i.Durum, N'), tutar: ', i.ToplamTutar)
                ELSE CONCAT(N'Durum: ', d.Durum, N' -> ', i.Durum) END
    FROM inserted i LEFT JOIN deleted d ON d.RezervasyonId = i.RezervasyonId
    WHERE d.RezervasyonId IS NULL OR d.Durum <> i.Durum;

    IF UPDATE(Durum)
        UPDATE u SET UyelikSeviyesi = CASE WHEN t.Harcama >= 150000 THEN N'Platinum' WHEN t.Harcama >= 60000 THEN N'Gold' ELSE u.UyelikSeviyesi END
        FROM dbo.Uyeler u
        JOIN (SELECT r.UyeId, SUM(r.ToplamTutar) AS Harcama FROM dbo.Rezervasyonlar r
              WHERE r.Durum = N'Tamamlandı' AND r.UyeId IN (SELECT UyeId FROM inserted WHERE Durum = N'Tamamlandı') GROUP BY r.UyeId) t ON t.UyeId = u.UyeId
        WHERE u.UyelikSeviyesi <> N'Platinum';
END;
GO
/* Bölüm 4: sorgular ve dahili fonksiyonlar */
USE MertTravelDB;
GO
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO

-- A) Basit ve koşullu sorgular
PRINT N'Q01 - Tüm şehirler';
SELECT * FROM dbo.Sehirler;

PRINT N'Q02 - Antalya''daki ücretsiz yerler';
SELECT YerAdi, Ilce, OrtalamaPuan FROM dbo.Yerler
WHERE SehirId = (SELECT SehirId FROM dbo.Sehirler WHERE SehirAdi = N'Antalya') AND GirisUcreti = 0
ORDER BY OrtalamaPuan DESC, YerAdi;

PRINT N'Q03 - Adında "Kale" geçen yerler';
SELECT YerAdi, Ilce FROM dbo.Yerler WHERE YerAdi LIKE N'%Kale%' ORDER BY YerAdi;

PRINT N'Q04 - Ücreti 100-500 TL arasında, puanı 4,5 ve üzeri yerler';
SELECT TOP (15) YerAdi, GirisUcreti, OrtalamaPuan FROM dbo.Yerler
WHERE GirisUcreti BETWEEN 100 AND 500 AND OrtalamaPuan >= 4.5 ORDER BY GirisUcreti DESC, OrtalamaPuan DESC;

PRINT N'Q05 - Seçili ilçelerdeki müzeler';
SELECT y.YerAdi, y.Ilce FROM dbo.Yerler y JOIN dbo.Kategoriler k ON k.KategoriId = y.KategoriId
WHERE k.KategoriKodu = 'MUZ' AND y.Ilce IN (N'Fatih', N'Muratpaşa', N'Konak', N'Artuklu');

PRINT N'Q06 - 10.000 TL üzeri 5 yıldızlı resort ve lüks oteller';
SELECT OtelAdi, SehirAdi, OtelTuru, YildizSayisi, BaslangicFiyati FROM dbo.vw_OtelOzet
WHERE YildizSayisi = 5 AND (OtelTuru = N'Resort' OR OtelTuru = N'Lüks Otel') AND BaslangicFiyati > 10000 ORDER BY BaslangicFiyati DESC;

PRINT N'Q07 - Okunmamış iletişim mesajları';
SELECT MesajId, AdSoyad, Konu, GonderimTarihi FROM dbo.IletisimMesajlari WHERE Okundu = 0 ORDER BY GonderimTarihi DESC;

PRINT N'Q08 - UNESCO Dünya Mirası yerleri';
SELECT s.SehirAdi, y.YerAdi, y.OrtalamaPuan FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId WHERE y.UnescoMirasi = 1 ORDER BY s.SehirAdi, y.YerAdi;

PRINT N'Q10 - Sayfalı yer listesi';
SELECT YerAdi, OrtalamaPuan FROM dbo.Yerler ORDER BY OrtalamaPuan DESC, YerAdi OFFSET 10 ROWS FETCH NEXT 10 ROWS ONLY;
GO

-- B) Birleştirme (JOIN) sorguları
PRINT N'Q11 - Yer, şehir, bölge ve kategori birlikte';
SELECT TOP (20) b.BolgeAdi, s.SehirAdi, k.KategoriAdi, y.YerAdi, y.Ilce
FROM dbo.Yerler y
INNER JOIN dbo.Sehirler s    ON s.SehirId = y.SehirId
INNER JOIN dbo.Bolgeler b    ON b.BolgeId = s.BolgeId
INNER JOIN dbo.Kategoriler k ON k.KategoriId = y.KategoriId
ORDER BY b.BolgeAdi, s.SehirAdi, k.KategoriAdi;

PRINT N'Q12 - Şehirlere göre otel sayısı';
SELECT s.SehirAdi, COUNT(o.OtelId) AS OtelSayisi FROM dbo.Sehirler s LEFT JOIN dbo.Oteller o ON o.SehirId = s.SehirId GROUP BY s.SehirAdi ORDER BY OtelSayisi, s.SehirAdi;

PRINT N'Q16 - Rezervasyon, misafir, otel ve ödeme durumu';
SELECT TOP (15) r.RezervasyonNo, CONCAT(u.Ad, N' ', UPPER(u.Soyad)) AS Misafir, o.OtelAdi, ot.OdaTipiAdi, r.GirisTarihi, r.GeceSayisi, r.Durum, r.ToplamTutar,
       ISNULL(SUM(od.Tutar), 0) AS OdenenTutar, r.ToplamTutar - ISNULL(SUM(od.Tutar), 0) AS KalanBakiye
FROM dbo.Rezervasyonlar r
JOIN dbo.Uyeler u ON u.UyeId = r.UyeId
JOIN dbo.OdaTipleri ot ON ot.OdaTipId = r.OdaTipId
JOIN dbo.Oteller o ON o.OtelId = ot.OtelId
LEFT JOIN dbo.Odemeler od ON od.RezervasyonId = r.RezervasyonId
GROUP BY r.RezervasyonNo, u.Ad, u.Soyad, o.OtelAdi, ot.OdaTipiAdi, r.GirisTarihi, r.GeceSayisi, r.Durum, r.ToplamTutar
ORDER BY r.GirisTarihi DESC;

PRINT N'Q17 - Kapadokya gezi programı';
SELECT gp.Baslik, g.Gun, CONVERT(VARCHAR(5), g.BaslangicSaati, 108) AS Saat, y.YerAdi, k.KategoriAdi, g.Notlar
FROM dbo.GeziProgramlari gp JOIN dbo.Sehirler s ON s.SehirId = gp.SehirId
JOIN dbo.GeziProgramGunleri g ON g.ProgramId = gp.ProgramId JOIN dbo.Yerler y ON y.YerId = g.YerId JOIN dbo.Kategoriler k ON k.KategoriId = y.KategoriId
WHERE s.SehirAdi = N'Kapadokya' ORDER BY g.Gun, g.Sira;

PRINT N'Q18 - Tur kataloğu';
SELECT t.TurAdi, t.TurTipi, s.SehirAdi, CONCAT(r.Ad, N' ', r.Soyad) AS Rehber, r.Diller, t.SureSaat, t.KisiBasiFiyat
FROM dbo.Turlar t JOIN dbo.Sehirler s ON s.SehirId = t.SehirId JOIN dbo.Rehberler r ON r.RehberId = t.RehberId ORDER BY s.SehirAdi, t.KisiBasiFiyat;

PRINT N'Q20 - Bölge ve kategoriye göre yer sayısı';
SELECT b.BolgeAdi, k.KategoriKodu, COUNT(y.YerId) AS YerSayisi
FROM dbo.Bolgeler b CROSS JOIN dbo.Kategoriler k
LEFT JOIN dbo.Sehirler s ON s.BolgeId = b.BolgeId LEFT JOIN dbo.Yerler y ON y.SehirId = s.SehirId AND y.KategoriId = k.KategoriId
GROUP BY b.BolgeAdi, k.KategoriKodu HAVING COUNT(y.YerId) > 0 ORDER BY b.BolgeAdi, k.KategoriKodu;
GO

-- C) Gruplama ve toplama
PRINT N'Q21 - Şehir bazında yer istatistikleri';
SELECT s.SehirAdi, COUNT(*) AS YerSayisi, CAST(AVG(y.OrtalamaPuan) AS DECIMAL(3,2)) AS OrtPuan,
       CAST(AVG(y.GirisUcreti) AS DECIMAL(10,2)) AS OrtUcret, MAX(y.GirisUcreti) AS EnPahali, SUM(y.YorumSayisi) AS ToplamYorum
FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId GROUP BY s.SehirAdi ORDER BY YerSayisi DESC;

PRINT N'Q23 - Otel türüne göre ortalama fiyat ve puan';
SELECT OtelTuru, COUNT(*) AS OtelSayisi, CAST(AVG(BaslangicFiyati) AS DECIMAL(10,2)) AS OrtBaslangic, CAST(AVG(OrtalamaPuan) AS DECIMAL(3,1)) AS OrtPuan
FROM dbo.vw_OtelOzet GROUP BY OtelTuru ORDER BY OrtBaslangic DESC;

GO

-- D) Alt sorgular, CTE ve pencere fonksiyonları
PRINT N'Q28 - Ortalamanın üstünde puanlı yerler';
SELECT TOP (10) YerAdi, OrtalamaPuan FROM dbo.Yerler WHERE OrtalamaPuan > (SELECT AVG(OrtalamaPuan) FROM dbo.Yerler) ORDER BY OrtalamaPuan DESC, YerAdi;

PRINT N'Q32 - Şehir ortalamasının üstündeki yerler';
SELECT TOP (15) s.SehirAdi, y.YerAdi, y.OrtalamaPuan FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId
WHERE y.OrtalamaPuan > (SELECT AVG(y2.OrtalamaPuan) FROM dbo.Yerler y2 WHERE y2.SehirId = y.SehirId) ORDER BY y.OrtalamaPuan DESC, s.SehirAdi;

PRINT N'Q33 - Antalya''daki en pahalı yerden daha pahalı yerler';
SELECT YerAdi, GirisUcreti FROM dbo.Yerler WHERE GirisUcreti > ALL (SELECT GirisUcreti FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId WHERE s.SehirAdi = N'Antalya' AND y.GirisUcreti < 5000) ORDER BY GirisUcreti DESC;

PRINT N'Q35 - Her şehrin en yüksek puanlı 3 yeri';
;WITH Sirali AS (
    SELECT s.SehirAdi, y.YerAdi, y.OrtalamaPuan, ROW_NUMBER() OVER (PARTITION BY y.SehirId ORDER BY y.OrtalamaPuan DESC, y.YorumSayisi DESC, y.YerAdi) AS Sira
    FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId)
SELECT SehirAdi, Sira, YerAdi, OrtalamaPuan FROM Sirali WHERE Sira <= 3 ORDER BY SehirAdi, Sira;

PRINT N'Q40 - Şehir ve kategoriye göre yer sayıları (PIVOT)';
SELECT * FROM (SELECT s.SehirAdi, k.KategoriKodu FROM dbo.Yerler y JOIN dbo.Sehirler s ON s.SehirId = y.SehirId JOIN dbo.Kategoriler k ON k.KategoriId = y.KategoriId) src
PIVOT (COUNT(KategoriKodu) FOR KategoriKodu IN ([TAR],[ANT],[DIN],[PLJ],[DOG],[TRM],[MUZ],[CAR],[EGL],[ANI])) p ORDER BY SehirAdi;
GO

-- E) Dahili fonksiyonlar
PRINT N'Q42 - Tarih fonksiyonları';
SELECT TOP (10) RezervasyonNo, GirisTarihi, CikisTarihi,
       DATEDIFF(DAY, GirisTarihi, CikisTarihi) AS Gece,
       DATEDIFF(DAY, GETDATE(), GirisTarihi)    AS GirisinKalanGunu,
       DATENAME(WEEKDAY, GirisTarihi)           AS GirisGunu,
       DATENAME(MONTH, GirisTarihi)             AS GirisAyi,
       DATEPART(QUARTER, GirisTarihi)           AS Ceyrek,
       DATEADD(DAY, -3, GirisTarihi)            AS UcretsizIptalSonTarih,
       EOMONTH(GirisTarihi)                     AS AyinSonGunu,
       FORMAT(GirisTarihi, 'dd MMMM yyyy', 'tr-TR') AS TrFormat
FROM dbo.Rezervasyonlar ORDER BY RezervasyonId;

PRINT N'Q46 - Kullanıcı tanımlı fonksiyonlar';
SELECT TOP (5) OdaTipId, dbo.fn_OdaMusaitSayisi(OdaTipId, '2027-07-10', '2027-07-15') AS MusaitOda FROM dbo.OdaTipleri ORDER BY OdaTipId;
GO

-- F) Ekleme, güncelleme ve silme
PRINT N'Q47 - Yeni yer ekleme (sp_YerEkle)';
DECLARE @YeniYerId INT;
EXEC dbo.sp_YerEkle @PlakaKodu = '07', @KategoriKodu = 'EGL', @YerAdi = N'Antalya Gün Batımı Yat Turu', @Ilce = N'Muratpaşa',
                    @GirisUcreti = 1250, @ZiyaretSuresiDk = 180, @Aciklama = N'Test kaydı: Akdeniz''de gün batımı yat turu.', @YeniYerId = @YeniYerId OUTPUT;
SELECT YerId, YerAdi, GirisUcreti FROM dbo.Yerler WHERE YerId = @YeniYerId;

PRINT N'Q48 - Ücret güncelleme ve yorum ekleme';
UPDATE dbo.Yerler SET GirisUcreti = ROUND(GirisUcreti * 1.10, 2) WHERE YerId = @YeniYerId;
EXEC dbo.sp_YorumEkle @UyeId = 1, @YerId = @YeniYerId, @Puan = 5, @Baslik = N'Harika', @Metin = N'Gün batımında muhteşem bir deneyim.', @ZiyaretTarihi = '2026-11-20';
EXEC dbo.sp_YorumEkle @UyeId = 2, @YerId = @YeniYerId, @Puan = 4, @Baslik = N'Güzel', @Metin = N'Ekip ilgiliydi.', @ZiyaretTarihi = '2026-11-22';
SELECT YerAdi, GirisUcreti, OrtalamaPuan, YorumSayisi FROM dbo.Yerler WHERE YerId = @YeniYerId;
SELECT TOP (3) TabloAdi, Islem, KayitId, Aciklama, Tarih FROM dbo.IslemLoglari ORDER BY LogId DESC;

PRINT N'Q49 - Yer silme';
DELETE FROM dbo.Yerler WHERE YerId = @YeniYerId;
SELECT (SELECT COUNT(*) FROM dbo.Yerler WHERE YerId = @YeniYerId) AS KalanYer, (SELECT COUNT(*) FROM dbo.Yorumlar WHERE YerId = @YeniYerId) AS KalanYorum;
GO

PRINT N'Q50 - Müze ücretlerine toplu zam (geri alınır)';
BEGIN TRAN;
    SELECT SUM(GirisUcreti) AS ZamOncesiToplam FROM dbo.Yerler WHERE KategoriId = (SELECT KategoriId FROM dbo.Kategoriler WHERE KategoriKodu = 'MUZ');
    UPDATE y SET GirisUcreti = CEILING(GirisUcreti * 1.15 / 10) * 10 FROM dbo.Yerler y JOIN dbo.Kategoriler k ON k.KategoriId = y.KategoriId WHERE k.KategoriKodu = 'MUZ' AND y.GirisUcreti > 0;
    SELECT SUM(GirisUcreti) AS ZamSonrasiToplam FROM dbo.Yerler WHERE KategoriId = (SELECT KategoriId FROM dbo.Kategoriler WHERE KategoriKodu = 'MUZ');
ROLLBACK TRAN;
SELECT SUM(GirisUcreti) AS RollbackSonrasiToplam FROM dbo.Yerler WHERE KategoriId = (SELECT KategoriId FROM dbo.Kategoriler WHERE KategoriKodu = 'MUZ');
GO

PRINT N'Q51 - Rezervasyon akışı (geri alınır)';
BEGIN TRAN;
    DECLARE @Giris DATE = DATEADD(DAY, 45, CAST(GETDATE() AS DATE)), @Cikis DATE = DATEADD(DAY, 50, CAST(GETDATE() AS DATE)), @RezId INT;
    EXEC dbo.sp_OdaMusaitlikSorgula @SehirId = 4, @Giris = @Giris, @Cikis = @Cikis, @Kisi = 2, @MaxGecelikFiyat = 15000;
    DECLARE @Oda INT = (SELECT TOP (1) ot.OdaTipId FROM dbo.OdaTipleri ot JOIN dbo.Oteller o ON o.OtelId = ot.OtelId WHERE o.OtelAdi = N'Göreme Cave Palace' AND ot.OdaTipiAdi = N'Deluxe Oda');
    EXEC dbo.sp_RezervasyonYap @UyeId = 3, @OdaTipId = @Oda, @Giris = @Giris, @Cikis = @Cikis, @Yetiskin = 2, @Cocuk = 0, @OzelIstek = N'Balon manzaralı oda', @OdemeYontemi = N'Kredi Kartı', @RezervasyonId = @RezId OUTPUT;
    SELECT RezervasyonNo, Durum, GeceSayisi, ToplamTutar FROM dbo.Rezervasyonlar WHERE RezervasyonId = @RezId;
    SELECT RezervasyonId, Tutar, OdemeYontemi, Aciklama FROM dbo.Odemeler WHERE RezervasyonId = @RezId;
    EXEC dbo.sp_RezervasyonIptal @RezId;
    SELECT RezervasyonNo, Durum FROM dbo.Rezervasyonlar WHERE RezervasyonId = @RezId;
    SELECT TOP (3) TabloAdi, Islem, Aciklama FROM dbo.IslemLoglari ORDER BY LogId DESC;
ROLLBACK TRAN;
GO

-- G) Index kullanımı
PRINT N'Q53 - Tablo başına index sayıları';
SELECT OBJECT_NAME(i.object_id) AS Tablo, COUNT(*) AS IndexSayisi,
       SUM(CASE WHEN i.is_primary_key = 1 THEN 1 ELSE 0 END) AS PK,
       SUM(CASE WHEN i.is_unique_constraint = 1 OR (i.is_unique = 1 AND i.is_primary_key = 0) THEN 1 ELSE 0 END) AS UniqueIdx,
       SUM(CASE WHEN i.has_filter = 1 THEN 1 ELSE 0 END) AS FilteredIdx
FROM sys.indexes i JOIN sys.objects o ON o.object_id = i.object_id AND o.is_ms_shipped = 0 AND o.type IN ('U','V')
WHERE i.type > 0 GROUP BY OBJECT_NAME(i.object_id) ORDER BY IndexSayisi DESC;

PRINT N'Q54 - Index kullanım istatistikleri';
SELECT OBJECT_NAME(s.object_id) AS Tablo, i.name AS IndexAdi, s.user_seeks AS Seek, s.user_scans AS Scan, s.user_lookups AS Lookup, s.user_updates AS Guncelleme
FROM sys.dm_db_index_usage_stats s JOIN sys.indexes i ON i.object_id = s.object_id AND i.index_id = s.index_id
WHERE s.database_id = DB_ID() AND i.name LIKE 'IX[_]%' AND (s.user_seeks + s.user_scans) > 0 ORDER BY s.user_seeks DESC;

PRINT N'Q55 - Covering index ile Antalya doğa yerleri';
SET STATISTICS IO ON;
SELECT YerAdi, OrtalamaPuan, GirisUcreti FROM dbo.Yerler WHERE SehirId = 2 AND KategoriId = 5 ORDER BY OrtalamaPuan DESC;
SET STATISTICS IO OFF;
GO

-- H) LEFT fonksiyonu
PRINT N'Q56 - Üye adlarının kısaltılması (LEFT)';
SELECT TOP (5) Ad, Soyad, CONCAT(LEFT(Ad, 1), N'. ', UPPER(Soyad)) AS KisaAd
FROM dbo.Uyeler ORDER BY UyeId;
GO
