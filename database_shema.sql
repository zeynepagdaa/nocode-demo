-- Tablolar
CREATE TABLE departmanlar (
    id SERIAL PRIMARY KEY,
    departman_adi TEXT NOT NULL
);

CREATE TABLE kullanicilar (
    id SERIAL PRIMARY KEY,
    ad_soyad TEXT NOT NULL,
    eposta TEXT NOT NULL,
    rol TEXT NOT NULL,
    departman_id INTEGER NOT NULL REFERENCES departmanlar(id) ON DELETE RESTRICT
);

CREATE TABLE ekipmanlar (
    id SERIAL PRIMARY KEY,
    ekipman_adi TEXT NOT NULL,
    kategori TEXT NOT NULL,
    toplam_stok INTEGER NOT NULL CHECK (toplam_stok >= 1),
    kalan_stok INTEGER NOT NULL CHECK (kalan_stok >= 0),
    photo TEXT
);

CREATE TABLE zimmet_kayitlari (
    id SERIAL PRIMARY KEY,
    ekipman_id INTEGER NOT NULL REFERENCES ekipmanlar(id) ON DELETE RESTRICT,
    kullanici_id INTEGER NOT NULL REFERENCES kullanicilar(id) ON DELETE RESTRICT,
    alis_tarihi DATE NOT NULL,
    teslim_tarihi DATE NOT NULL,
    durum TEXT NOT NULL CHECK (durum IN ('Zimmetli', 'Teslim Edildi')),
    CHECK (teslim_tarihi >= alis_tarihi)
);

-- Ekipman eklendiğinde veya toplam_stok güncellendiğinde kalan_stok hesaplama
CREATE OR REPLACE FUNCTION ekipman_stok_ayarla()
RETURNS TRIGGER AS $$
DECLARE
    v_aktif INTEGER := 0;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        SELECT COUNT(*) INTO v_aktif
        FROM zimmet_kayitlari
        WHERE ekipman_id = NEW.id AND durum = 'Zimmetli';
    END IF;

    IF NEW.toplam_stok < v_aktif THEN
        RAISE EXCEPTION 'Toplam stok, aktif zimmet sayısından az olamaz.';
    END IF;

    NEW.kalan_stok := NEW.toplam_stok - v_aktif;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ekipman_stok_ayarla
BEFORE INSERT OR UPDATE OF toplam_stok ON ekipmanlar
FOR EACH ROW EXECUTE FUNCTION ekipman_stok_ayarla();

-- Zimmet kaydında 3 aktif kota ve sıfır stok kontrolü
CREATE OR REPLACE FUNCTION zimmet_kontrol()
RETURNS TRIGGER AS $$
DECLARE
    v_kullanici_aktif INTEGER;
    v_ekipman_aktif INTEGER;
    v_toplam_stok INTEGER;
BEGIN
    IF NEW.durum = 'Zimmetli' THEN
        SELECT COUNT(*) INTO v_kullanici_aktif
        FROM zimmet_kayitlari
        WHERE kullanici_id = NEW.kullanici_id
          AND durum = 'Zimmetli'
          AND (TG_OP = 'INSERT' OR id <> NEW.id);

        IF v_kullanici_aktif >= 3 THEN
            RAISE EXCEPTION 'Bir kullanıcı aynı anda en fazla 3 aktif zimmet alabilir.';
        END IF;

        SELECT toplam_stok INTO v_toplam_stok
        FROM ekipmanlar
        WHERE id = NEW.ekipman_id;

        SELECT COUNT(*) INTO v_ekipman_aktif
        FROM zimmet_kayitlari
        WHERE ekipman_id = NEW.ekipman_id
          AND durum = 'Zimmetli'
          AND (TG_OP = 'INSERT' OR id <> NEW.id);

        IF v_ekipman_aktif >= v_toplam_stok THEN
            RAISE EXCEPTION 'Bu ekipmanın kalan stoğu tükenmiştir.';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_zimmet_kontrol
BEFORE INSERT OR UPDATE ON zimmet_kayitlari
FOR EACH ROW EXECUTE FUNCTION zimmet_kontrol();

-- Zimmet eklendiğinde, güncellendiğinde veya silindiğinde ekipman kalan_stok güncelleme
CREATE OR REPLACE FUNCTION zimmet_stok_guncelle()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'DELETE' OR TG_OP = 'UPDATE' THEN
        UPDATE ekipmanlar e
        SET kalan_stok = e.toplam_stok - (
            SELECT COUNT(*) FROM zimmet_kayitlari z
            WHERE z.ekipman_id = e.id AND z.durum = 'Zimmetli'
        )
        WHERE e.id = OLD.ekipman_id;
    END IF;

    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND NEW.ekipman_id IS DISTINCT FROM OLD.ekipman_id) THEN
        UPDATE ekipmanlar e
        SET kalan_stok = e.toplam_stok - (
            SELECT COUNT(*) FROM zimmet_kayitlari z
            WHERE z.ekipman_id = e.id AND z.durum = 'Zimmetli'
        )
        WHERE e.id = NEW.ekipman_id;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_zimmet_stok_guncelle
AFTER INSERT OR UPDATE OR DELETE ON zimmet_kayitlari
FOR EACH ROW EXECUTE FUNCTION zimmet_stok_guncelle();

-- Elle ID ile örnek veri yüklendikten sonra sayaç senkronizasyonu
SELECT setval(pg_get_serial_sequence('departmanlar', 'id'), COALESCE((SELECT MAX(id) FROM departmanlar), 0) + 1, false);
SELECT setval(pg_get_serial_sequence('kullanicilar', 'id'), COALESCE((SELECT MAX(id) FROM kullanicilar), 0) + 1, false);
SELECT setval(pg_get_serial_sequence('ekipmanlar', 'id'), COALESCE((SELECT MAX(id) FROM ekipmanlar), 0) + 1, false);
SELECT setval(pg_get_serial_sequence('zimmet_kayitlari', 'id'), COALESCE((SELECT MAX(id) FROM zimmet_kayitlari), 0) + 1, false);