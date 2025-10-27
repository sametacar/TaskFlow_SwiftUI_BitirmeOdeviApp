# TaskFlow
## MultiGroup SwiftUI Bootcamp - Bitirme Ödevi (Final Project)
#### Bu proje MultiGroup'un 2025 yılında vermiş olduğu SwiftUi kursunun bitirme ödevidir. (This project is the final assignment of the SwiftUI course provided by MultiGroup in 2025.) 

## Proje İçeriği:
Görev takibi yapan SwiftUi ile geliştirilen bir mobil uygulama. 
- Kullanıcı giriş yapar. 
- Anasayfa'da Task sayıları(toplam, tamamlanan vs.) hakkında istatistik bilgileri görür. 
- Tasklar(Görevler) sayfasında Taskların listesini görüp, üzerine tıklayarak detayını görüntüleyebilir. Admin veya görev atanan kişi taskların statüsünü değiştirebilir. 
- Tamamlanan tasklardan, PDF raporu oluşturulabilir. Raporlar, raporlar sayfasında görüntülenebilir, paylaşılabilir. 
- Harita sayfasından, güncel konum değiştirilebilip, güncellenebilir.
- Ayarlar sayfasında, tema değiştirilebilip, çıkış yapılabilir.  

## Kullanılan Teknolojiler: 
- SwiftUI
- SwiftData 
- SwiftUI UserDefaults
- SwiftUI MapKit
- Firebase Authentication
- Firebase Firestore

## Akış İçeriği:
1. Kullanıcı uygulamayı açtığında giriş sayfası ile karşılaşır.
    a) Uygulama konum bilgilerini kullandığı için bunun bilgilerini almak için izin isteyecektir.
    b) Email ve şifresi ile 'Giriş Yap' buttonuna basarak giriş yapabilir. 
    c) Email ve şifre alanları Firebase Auth. servisine gönderilir. Servis başrılı sonuç dönerse, Uygulama ana sayfası açılır. Başarısız dönerse, ilgili hatalar kullanıcıya gösterilir. 
    
2. Başarılı giriş sonunda, Alt tarafta TabMenü bulunmaktadır. Bu tabları kullanarak uygulama için navigasyon sağlanabilir. İlk açılışta karşımıza çıkan ise, Tabmenü'nün ilk sayfası olan Anasayfa açılır. 
    a) Anasayfa açılır açılmaz, SwiftData'dan task varsa taskları çeker. İnternet varsa, FireBase Firestore' database'ine istek atıp görevleri çekeriz
    b) Varsa, elde edilen tasklardan istatisktikler hesaplanır ve burada kullanıcı ile paylaşılır.  
    
3. Görevler: Görevler sayfasını girince;
    a) Anasayfa'da olduğu gibi, SwiftData'dan tasklar yine çekilir, internet var ise, Güncel tasklar, FireStore'dan task listesi tekrar çekilir, ve ekranda listelenir. Taskın bitiş tarihi bir günden az olan taskların arka plan rengi kırmızı tonda gösterilir. 
    b) Kullanıcı eğer admin ise, ekranın sağ üst köşesindeki "+" buttonuna basarak Task ekleme sayfası sheet olarak açılır. 
    c) Task ekleme sayfasında admin, görev adını, konumunu(güncel konumu tekrar çağırabilir), Hedeflenen bitiş gününü, görevin atanacağı kişiyi, görevin kategorisini, görev önceliğini seçer. Dilerse bir açıklama yazar ve Kaydet buttonuna basarak Görev oluşturulur, sheet kapanır ve güncel task listesi çekilir. 
    d) Görev listesi sayfasında bir göreve tıklarsak, Task detail sayfasına gidilir. Burada Görev oluşturulurken atanan bilgiler gösterilir. Uygulamaya giriş yapan kişi admin ise veya görev atanan kişi ise, aşağıda görevi bir sonraki aşamaya(statü) geçir buttonu görür. buna basarak görev bir sonraki aşamaya geçer (yapım aşamasında, kontrolde vs.). Güncelleme firebasede database'de de ilgili alanı günceller. 
    e) Görev tamamlandı aşamasında geçildi ise, Bir sonraki aşamaya atla buttonu gözükmez. onun yerine, Kullanıcı admin veya görev sahibi ise, 'Rapor oluştur' buttonu gözükür. Bu buttona basarak Pdf raporu olusturulur ve kaydedilir. 
    f) Görev sahibi isek, açıklama alanını değiştirebilir ve değişiklikleri kaydet buttonuna basabiliriz. Eğer admin isek, Öncelik, Kategori, Hedef süre, Açıklama alanlarını değiştirebiliriz. Değişiklikleri kaydet buttonuna basıldığında task güncellenir.  
    
4. Raporlar: 
    a) Raporlar sayfasına girince; Tasklardan rapor oluşturulmadı ise rapor yok yazısı gözükür. Raporlar, database'de saklanmaz, SwiftData'da saklanır. Çıkış yapılınca bunlar silinir. 
    b) Oluşturulmuş bir rapor varsa SiwftData'da bu sayfada listelenir. Tıklanarak detayı görüntülenip, paylaş tuşuna basılabilir.  
    
5. Harita: Tüm sayfa harita yüklenir. Güncel konum bilgisi(lat., lognt.) mevcut konumunuz kartı içinde tepede gösterilir.

6. Ayarlar: 
    a) ilk kartta kullanıcı adı, email'i, rolü(admin, user) gösterilir
    b) 2. kısımda, Toggle ile tema ayarı değiştirilebilir. Uygualam default olarak dark tema açık şekilde başlar, dilenirse kapatılarak light tema aktif hale getirilebilir. Tema bilgileri UserDefaults'a kaydedilir.
    c) En altta kırmızı font rengi ile çıkış yap buttonu bulunur. Basılırsa SwiftData içindekileri siler. Login flaglerini kaldırır ve Firebase Auth.'a logout isteği atar. Çıkış yapıldıktan sonra Giriş yap sayfasına yönlendirir. 
    
## Kullanıcı Bilgileri (test amaçlı)
1. admin;
kullanıcı adı: admin@taskflow.com
şifre: 654321
role: admin

2. user; 
kullanıcı adı: user@taskflow.com
şifre: 123456
role: kullanıcı

3. user2; 
kullanıcı adı: user2@taskflow.com
şifre: 123456
role: kullanıcı

