# E-Devlet Tarzı Gelişmiş Kimlik Doğrulama Sistemi 🛡️

Bu proje, yüksek güvenlikli sistemlerde (örneğin E-Devlet) kullanılan "İkinci Cihazdan Onay" (Two-Factor Authentication) mantığını simüle eden, Web ve Mobil entegreli açık kaynaklı bir kimlik doğrulama sistemidir. 

Kullanıcı web üzerinden giriş yaptığında, sisteme bağlı mobil cihaza anında (gerçek zamanlı) bir onay isteği düşer. Mobil cihazdan 60 saniye içerisinde onay verilmediği sürece web arayüzünden sisteme erişim sağlanamaz. Geri sayım sayacı her iki uygulamada da doğrudan Node.js sunucusu tarafından senkronize edilir.

## 🚀 Özellikler

*   **Gerçek Zamanlı Senkronizasyon (Socket.io):** Tarayıcı ile mobil uygulama arasındaki haberleşme milisaniyeler içerisinde çift yönlü olarak gerçekleşir.
*   **Merkezi Zamanlayıcı (Centralized Timer):** Geri sayım sayacı istemci cihazların saatinden bağımsız olarak tamamen sunucu tarafında hesaplanır ve Socket.io üzerinden anlık (her 1 saniyede bir) yayınlanır (`timer_tick` event'i).
*   **Modern Web Arayüzü:** Hiçbir framework kullanılmadan saf (Vanilla) HTML/CSS/JS ile kodlanmış, animasyonlu ve şık (Glassmorphism & e-Devlet teması) bir tasarıma sahiptir.
*   **Flutter Mobil Uygulama:** Cihazlara gelen istekleri listelemek, süreyi anlık görmek ve isteği Onaylamak/Reddetmek için geliştirilmiş güvenli bir "Authenticator" uygulaması.
*   **Güvenlik (Timeout):** Onay verilmeden veya reddedilmeden 60 saniye geçerse, sunucu her iki cihazdaki oturum isteğini otomatik olarak iptal eder.

## 🛠️ Kullanılan Teknolojiler

*   **Backend:** Node.js, Express.js, Socket.io
*   **Web (Frontend):** HTML5, CSS3, Vanilla JavaScript, Socket.io Client
*   **Mobil (App):** Flutter, Dart, `socket_io_client` paketi

---

## 💻 Kurulum ve Çalıştırma

Projeyi bilgisayarınızda yerel (localhost) olarak çalıştırmak için şu adımları izleyebilirsiniz:

### 1. Backend (Node.js) Kurulumu
1. Terminalden `server` klasörüne girin: `cd server`
2. Paketleri yükleyin: `npm install`
3. Sunucuyu başlatın: `node server.js` VEYA `npm start`
*Not: Sunucu başarıyla çalıştığında konsolda `Server listening on port 3000` mesajını göreceksiniz.*

### 2. Web Arayüzünün Çalıştırılması
Web tarafında herhangi bir framework kullanılmadığından ekstra bir kuruluma gerek yoktur. Sadece `web` klasörü içerisindeki `index.html` dosyasını favori tarayıcınızda açmanız yeterlidir.

### 3. Mobil Uygulama (Flutter) Kurulumu
1. Terminalden `mobile` klasörüne girin: `cd mobile`
2. Flutter paketlerini indirin: `flutter pub get`
3. Cihazınızı bağlayın (veya Android Emülatörü başlatın) ve uygulamayı derleyin: `flutter run`
*Not: API bağlantısı için kullanılan sunucu IP adresi Android emülatörler için otomatik olarak `10.0.2.2:3000`'e yönlendirilmiştir. Fiziksel bir mobil cihaz kullanıyorsanız `mobile/lib/screens/verification_screen.dart` dosyasındaki lokal IP (Örn: `192.168.1.X:3000`) tanımını güncellemeniz gerekir.*

---

## 🎯 Sistemi Test Etme (Kullanım Senaryosu)

1. Mimaride varsayılan test kullanıcısı eklidir:
   *   **T.C. Kimlik No:** `admin`
   *   **Şifre:** `admin`
2. Web sayfasında bu bilgileri girerek `Giriş Yap` butonuna tıklayın.
3. Web arayüzü "Mobil Onay Bekleniyor" ekranına geçecek ve 60 saniyelik sayaç başlayacaktır.
4. Anında Flutter mobil uygulamanızın ekranında bir onay isteği belirecektir.
5. İsteği **Onayla** veya **Reddet** seçenekleri ile sonlandırın, web sayfasının nasıl anlık tepki verdiğini gözlemleyin!

---
*Bu proje konsept kanıtlama (Proof of Concept) amacıyla tasarlanmıştır ve açık kaynak olarak paylaşılmıştır.*
