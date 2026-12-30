# SandFly Scripts / SandFly Komut Dosyaları

Personal script source repository for the **SandFly** Android screen reader.  
**SandFly** Android ekran okuyucu için kişisel komut dosyası kaynak deposu.

## Add as a Script Source / Kaynak Olarak Ekleme

**English**
1. Open SandFly settings.
2. Go to **Scripts** > **Script sources** > **Add source**.
3. Enter: `github.com/ferhatbkr/sandfly-scripts`
4. Select **Add**.

**Türkçe**
1. SandFly ayarlarını açın.
2. **Scripts** > **Script sources** > **Add source** (Komut dosyaları > Komut dosyası kaynakları > Kaynak ekle) yolunu izleyin.
3. Şu adresi girin: `github.com/ferhatbkr/sandfly-scripts`
4. **Add** (Ekle) düğmesine basın.

> **Note / Not:** Scripts are placed directly in the repository root because SandFly only lists top-level `.lua` and `.zip` files.  
> SandFly yalnızca kök dizindeki `.lua` ve `.zip` dosyalarını listelediği için komut dosyaları doğrudan depo kökünde yer alır.

## Available Scripts / Mevcut Komut Dosyaları

| File | Version | Author | Target Apps | Description (EN / TR) |
|---|---|---|---|---|
| `YouTube-Enhancements.zip` | `1.10.0` | Ferhat | `com.google.android.youtube`, `app.revanced.android.youtube`, `com.gold.android.youtube`, `app.morphe.android.youtube` | **EN:** Based on "YouTube video actions" by Aaron Hewitt. Skips the items inside each video, mix, playlist, comment and reply in YouTube lists and puts them in the Actions menu (exempting horizontal and Shorts shelves), consolidates Shorts player and toolbar controls into Actions, adds playlist reorder actions, and includes desktop YouTube keyboard shortcuts.<br>**TR:** Aaron Hewitt'in "YouTube video actions" komut dosyası temel alınarak geliştirilmiştir. YouTube listelerindeki video, miks, oynatma listesi, yorum ve yanıt öğelerinin içindeki düğmeleri atlayıp Eylemler menüsüne taşır (yatay ve Shorts rafları hariç), Shorts oynatıcı ve araç çubuğu kontrollerini Eylemler menüsünde toplar, oynatma listesi sıralama eylemleri ekler ve masaüstü YouTube klavye kısayollarını destekler. |
| `WhatsApp-Enhancements.zip` | `3.7.2` | Ferhat | `com.whatsapp`, `com.whatsapp.w4b` | **EN:** Based on "WhatsApp messages" by Aaron Hewitt. Reads each message in a WhatsApp chat as one item (sender, content, replied message, and time) with Turkish and multi-language localization. Play, playback speed, and other message buttons move to the Actions menu, and chat photos are skipped in the chats list.<br>**TR:** Aaron Hewitt'in "WhatsApp messages" komut dosyası temel alınarak geliştirilmiştir. WhatsApp sohbetlerindeki her mesajı (gönderen, içerik, yanıtlanan mesaj ve saat) Türkçe ve çoklu dil desteğiyle tek öğe olarak okur. Oynat, oynatma hızı ve diğer mesaj düğmeleri Eylemler menüsüne taşınır; sohbet listesinde profil fotoğrafları atlanır. |
| `Spotify-Enhancements.zip` | `1.0.1` | Ferhat | `com.spotify.music` | **EN:** Groups Spotify mini player, home recommendation cards, playlist tracks, search results, and podcast episodes into single-focus items with Actions (including Add to queue), and fixes unlabeled buttons, button roles, and reversed Turkish headings.<br>**TR:** Spotify mini oynatıcıyı, ana sayfa öneri kartlarını, çalma listesi parçalarını, arama sonuçlarını ve podcast bölümlerini eylemlerle (Sıraya ekle dahil) tek odak öğesine dönüştürür; etiketsiz düğmeleri, düğme rollerini ve ters okunan Türkçe başlıkları düzeltir. |
| `CELSE-Geliştirmeleri.lua` | `1.0.4` | Ferhat | `com.adalet` | **TR:** CELSE (UYAP Avukat Mobil) uygulaması için erişilebilirlik geliştirmeleri: anasayfa bildirim pager ve haftalık ajanda iyileştirmeleri, bildirimlerde okundu/okunmadı eylemleri ve metin temizliği, ajanda takvim gün adları ve duruşma birleştirme, dosya sorgula anahtar birleştirme, dosya detay evrak/taraf eylemleri, duruşma takip özet okuma ve duruşmalarım hızlı eylemleri. Tüm özellikler ayarlardan açılıp kapatılabilir. |
| `Yemeksepeti-Geliştirmeleri.lua` | `1.0.0` | Ferhat | `com.inovel.app.yemeksepeti` | **TR:** Yemeksepeti uygulaması için erişilebilirlik geliştirmeleri: etiketsiz ve hatalı düğme düzeltmeleri, restoran kartı özetleme, ürün seçeneklerini doğru sırada tek satırda okuma, tekrarlı öğe ve gürültü sadeleştirme ile bölüm başlıkları. Tüm özellikler ayarlardan açılıp kapatılabilir. |
