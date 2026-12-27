Hızlı uygulama geliştirme alanını keşfetmek için no-code/low-code platformları inceledim. Glide platformu ile örnek bir demo geliştirdim.
# Ekipman Zimmet Takip Uygulaması
Ekipman Zimmet Takip; kurum içi bilgi işlem birimleri, laboratuvarlar, atölyeler ve saha operasyonlarında ortak kullanılan cihazların stok, zimmet ve iade 
süreçlerini tek merkezden yönetmek için geliştirilmiş bir prototiptir. Donanım ve ekipman sorumlularının hangi cihazın kimde olduğunu, kalan stoğu ve geciken
iadeleri anlık izlemesini hedefler.

NOT: Platform bağımlılığı aşılamadığı için projeyi dışarı aktaramıyorum. Herhangi bir kod bloğu ya da çalışan program paylaşamıyorum. Veritabanı tasarım kısıtları,
veritabanının ana tabloları, önizleme ekran görüntüleri ve kısa açıklamalarını ekledim. SQL komutlarını ise platformdan bağımsız şekilde tasarım sürecinde yazdım.

# Ekran Görüntüleri
Ana sayfada 4 gösterge bulunmaktadır:  Kalan / Toplam Stok, Aktif Zimmet, Geciken ve Kritik Stok.
Envanterde 3’ten az bulunan ekipman “kritik stok” olarak işaretlenir. Özet kartlarının altında yalnızca durumu "Zimmetli" olan aktif kayıtlar listelenir.
![Ana Sayfa](screenshots/anasayfa_ss.png) 


Zimmet Kayıtları, aktif ve tamamlanmış tüm zimmet hareketlerini ekipman, kullanıcı, alış tarihi, teslim tarihi ve durum sütunlarına göre sıralanabilir biçimde sunar.
![Zimmet Kayıtları Sekmesi](screenshots/zimmet_kayitlari_ss.png)



Zimmet Kaydı ekranında tüm alanlar zorunludur. 
![Zimmet Kaydı Ekranı](screenshots/zimmet_kaydi_ss.png)
<br>
<br>
<br>
<br>
Ekipmanlar sekmesinde, envanterdeki cihazlar kategori simgeleri, kategori adları ve Kalan / Toplam stok oranlarıyla listelenir. Aktif zimmet sayısına göre dinamik hesaplanan kalan stok miktarı 3'ün altına düştüğünde sistem otomatik uyarı üretir.
![Ekipmanlar Sekmesi](screenshots/ekipmanlar_ss.png)
<br>
<br>
<br>
<br>
Ekipman Kaydı Ekranı:
<br>
![Ekipman Kaydı Ekranı](screenshots/ekipman_kaydi_ss.png)
<br>
<br>
<br>
<br>
Kullanıcılar sekmesinde personelin ad-soyad, kurumsal e-posta ve görev rolü bilgileri görüntülenebilir ve güncellenebilir.
![Kullanıcılar Sekmesi](screenshots/kullanicilar_ss.png)
<br>
<br>
<br>
<br>
Departmanlar sekmesinde ise kurum yönetilir ve sağ alttaki “+ Yeni Kayıt” butonuyla ilgili sekmeye yeni veri eklenir. 
![Departmanlar Sekmesi](screenshots/departmanlar_ss.png)

# ER Diyagramı
```mermaid
erDiagram
    DEPARTMANLAR ||--o{ KULLANICILAR : icerir
    KULLANICILAR ||--o{ ZIMMET_KAYITLARI : alir
    EKIPMANLAR ||--o{ ZIMMET_KAYITLARI : zimmetlenir

    DEPARTMANLAR {
        int id PK
        text departman_adi
    }
    KULLANICILAR {
        int id PK
        text ad_soyad
        text eposta
        text rol
        int departman_id FK
    }
    EKIPMANLAR {
        int id PK
        text ekipman_adi
        text kategori
        int toplam_stok
        int kalan_stok
        text photo
    }
    ZIMMET_KAYITLARI {
        int id PK
        int ekipman_id FK
        int kullanici_id FK
        date alis_tarihi
        date teslim_tarihi
        text durum
    }
```

# Glide
  Glide, iş verilerinden kod yazmadan web ve mobil uyumlu uygulamalar geliştirmeye yarayan bir no-code platformudur.
Kurulum gerektirmeden tarayıcı üzerinden kullanılan platformda iki farklı yaklaşım bulunur: görsel düzenleyicide hazır form ve liste bileşenlerinin 
tablolara bağlandığı Glide Classic ile uygulamanın doğal dille tarif edilip önizlemede test edildiği GlideOS. Excel, CSV ve Google Sheets tablolarının
yanı sıra REST API ve PostgreSQL uyumlu bağlantıları destekler. Tetikleyici tabanlı iş akışlarıyla stok takibi, onay süreçleri ve kurum içi yönetim
panelleri gibi araçları hızlıca prototiplemeye elverişlidir.
 Özellikle süreci sade ve kullanıcı kitlesi belirli küçük ve orta ölçekli iç araçlarda verimli sonuç verir. Buna karşılık tasarımın hazır temalarla 
sınırlı olması, ekran ve iş akışlarının platform dışına taşınamaması ve yapay zekâ kullanımının kredi kotasına bağlı kalması başlıca kısıtlarıdır.
Aralık 2026 itibarıyla ücretsiz plan uygulama yayınlamaya izin vermediği için daha çok deneme ve prototipleme amacıyla kullanılabilir. Yüksek eşzamanlı 
kullanım, karmaşık iş kuralları veya uygulama mağazasında yayınlanacak projeler için ise uygun değildir.
