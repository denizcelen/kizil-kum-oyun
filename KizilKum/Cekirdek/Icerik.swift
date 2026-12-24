import Foundation

// Oyunun içerik listesi: adlar, açıklamalar, renkler. Sayısal denge Denge.swift'te.

protocol Icerik: CaseIterable, Codable, Hashable, RawRepresentable where RawValue == String { var ad: String { get }; var aciklama: String { get } }

enum Silah: String, Icerik {
    case gunes, sacma, fuze, simsek, alev, hilal, testere, cam, ayaz, zehir, serap, hortum, sahin, mizrak
    var ad: String { ["Güneş Topu", "Kum Saçması", "Akbaba Füzesi", "Kuru Şimşek", "Çöl Alevi", "Hilal", "Kum Testeresi", "Cam Bombası", "Gece Ayazı", "Kobra Zehri", "Serap Işını", "Hortum", "Şahin", "Obsidyen Mızrak"][sira] }
    var aciklama: String { ["Dümdüz, hızlı ve güvenilir.", "Yakında yıkıcı, geniş yelpaze.", "Hedefini kendi bulur.", "Düşmandan düşmana atlar.", "Kısa menzil, yakar bırakmaz.", "Gider, döner, iki kez vurur.", "Çevrende döner, yaklaşanı biçer.", "Düşer, patlar, alanı temizler.", "Yavaşlatır, sonunda dondurur.", "Bulaşır ve zamanla eritir.", "Kesintisiz ışın, durdukça güçlenir.", "Düşmanları içine çeker.", "Yanında uçan, kendi avlanan dost.", "Yavaş ama her şeyi deler."][sira] }
    var evrimAd: String { ["Öğle Vakti", "Kum Fırtınası", "Akbaba Sürüsü", "Gök Gürültüsü", "Ejder Nefesi", "Dolunay", "Ölüm Çarkı", "Cam Yağmuru", "Mutlak Sıfır", "Engerek Yuvası", "Gökkuşağı Serabı", "Kasırga", "Şahin Filosu", "Karanlık Yıldız"][sira] }
    var evrimAciklama: String { ["Beş kollu güneş seli.", "Saçmalar duvardan seker.", "Her füze üçe bölünür.", "Her vuruş gökten yıldırım indirir.", "Alev bütün önünü kaplar.", "Üç dev hilal aynı anda döner.", "İki halka birden, ters yönlerde.", "Bombalar küçük bombalara ayrılır.", "Donan düşman patlayıp çevresini dondurur.", "Zehirli ölen, bulut bırakır.", "Üç renkli ışın düşmandan sıçrar.", "Dev kasırga mermileri de yutar.", "Dört şahin, dört ayrı av.", "Mızrak arkasında çekim izi bırakır."][sira] }
    var renk: Renk { Renk([0xFFC93C, 0xE8A15A, 0xFF7A3D, 0x7DE3FF, 0xFF5A2A, 0xF4EFC6, 0xD9B48A, 0x8FF0DC, 0x9FD8FF, 0xA6E22E, 0xFF7AD9, 0xE6C79A, 0xFFB36B, 0x9B7BFF][sira]) }
    /// Kaçıncı rütbede açılır (1 = baştan açık)
    var rutbe: Int { [1, 1, 1, 2, 1, 3, 4, 5, 7, 8, 10, 12, 14, 17][sira] }
}

enum Gemi: String, Icerik {
    case sahin, engerek, tosbaga, ceylan, firuze, kor, hayalet, vaha, gunes
    var ad: String { ["Kum Şahini", "Engerek", "Tosbağa", "Ceylan", "Firuze", "Kor", "Hayalet", "Vaha", "Güneş Kayığı"][sira] }
    var aciklama: String { ["Dengeli ilk göz ağrın.", "Zayıf zırh, zehirli diş.", "Ağır, sağlam, inatçı.", "Çölün en hızlısı.", "Şimşek toplar, saçar.", "Yaktıkça güçlenir.", "Serap gibi: vurulmak zor.", "Zamanla kendini onarır.", "Firavunların kayıp gemisi."][sira] }
    var gucAd: String { ["Sürü Hücumu", "Zehir Örtüsü", "Taş Kabuk", "Sıçrayış", "Yıldırım Çemberi", "Kor Halkası", "Kum Saati", "Pınar", "Güneş Patlaması"][sira] }
    var gucAciklama: String { ["Şahin sürüsü ekranı boydan boya tarar.", "Bütün düşmanlar ağır zehirlenir.", "6 sn hiçbir şey işlemez, çarpan ezilir.", "Işık hızında dalış, değdiğini biçer.", "Her düşmana yıldırım düşer.", "Yayılan ateş halkası, mermileri de yakar.", "Zaman 5 sn yavaşlar, sen hariç.", "Can doldurur, düşmanı iter.", "Ekranı kaplayan ışık."][sira] }
    var silah: Silah { [.gunes, .zehir, .sacma, .hilal, .simsek, .alev, .serap, .ayaz, .mizrak][sira] }
    var renk: Renk { Renk([0xE9A23B, 0x8BC34A, 0x9C8B6A, 0xF2D3A0, 0x2FC7C9, 0xF0562D, 0xB9A6FF, 0x4FC38A, 0xFFD65A][sira]) }
    var fiyat: Int { [0, 600, 1200, 2200, 3600, 5500, 8000, 11000, 18000][sira] }
}

enum Dusman: String, Icerik {
    case tilki, cingirak, akbaba, sirtlan, kirpi, kaktus, varan, tatu, kobra, devekusu, yarasa, vatoz
    case mumya, iskelet, golem, golemcik, cin, testi, sfenks, camgoz, kurt, yengec, semender, ruh
    var ad: String { ["Fennek", "Çıngıraklı", "Leş Akbabası", "Sırtlan", "Çöl Kirpisi", "Yürüyen Kaktüs", "Varan", "Tatu", "Tüküren Kobra", "Kum Deve Kuşu", "Alaca Yarasa", "Kum Vatozu", "Mumya", "Kemik Muhafız", "Kum Golemi", "Kum Yavrusu", "Duman Cini", "Lanetli Testi", "Taş Sfenks", "Cam Göz", "Ayaz Kurdu", "Tuz Yengeci", "Kor Semenderi", "Fırtına Ruhu"][sira] }
    var aciklama: String { ["Küçük, meraklı ve dalmaya bayılır.", "Kıvrıla kıvrıla iner; sesi önce gelir.", "Tepeden taş bırakır.", "Tek gelmez. Asla.", "Ölürken dikenlerini saçar.", "Yavaş yürür, dört yana diken atar.", "Dili uzun, sabrı kısa.", "Yuvarlanır ve duvardan seker.", "Yelpaze gibi zehir tükürür.", "Yandan koşar, önüne çıkma.", "Sürüyle iner, gözünü karartır.", "Kuma dalar, dibinde çıkar.", "Bir kez ölmek yetmez.", "Kalkanı önden geçirmez.", "Ölünce ikiye bölünür.", "Büyüyünce golem olacak.", "Bir var, bir yok.", "Kırma! İçi yarasa dolu.", "Yanındakileri taşla korur.", "Önce bakar, sonra yakar.", "Nefesi geminin kanadını dondurur.", "Yan yan gelir, kıskaçla savuşturur.", "Geçtiği yer yanar.", "İkisi bir araya gelirse şimşek çeker."][sira] }
    var renk: Renk { Renk([0xF0B565, 0xB98B4A, 0x7A4B52, 0xA98A63, 0x8A6B52, 0x5FA04E, 0x7E8F4C, 0xB07A5A, 0x3FA37A, 0xD98C8C, 0x7C5AA6, 0xC9A36A, 0xD8CBA6, 0xEDE6D2, 0xD6A35C, 0xE3BA7B, 0x6B7FE0, 0x3E8FA8, 0xC7B08A, 0x7FE0E8, 0x9CC4F2, 0xF2C6CE, 0xFF6A33, 0xB08CFF][sira]) }
}

enum Boss: String, Icerik {
    case ejder, kanat, uckobra, mamut, firavun, kale, aykurdu, obsidyen, tanri, serap
    var ad: String { ["Kum Ejderi", "Kızıl Kanat", "Üç Başlı Kobra", "Kemik Mamut", "Unutulan Firavun", "Tuz Kalesi", "Ay Kurdu", "Obsidyen Dev", "Kum Tanrısı", "Serap"][sira] }
    var aciklama: String { ["Kumulların altında uyurdu. Uyandırdın.", "Kanyonun gölgesi aslında onun kanadı.", "Üçü de senden nefret ediyor.", "Öleli bin yıl oldu, hâlâ kızgın.", "Adını hatırlayan kalmadı; o hepsini hatırlıyor.", "Sırtında bir şehir taşıyan dev yengeç.", "Ay doğdu mu av başlar.", "Volkan soğudu, o soğumadı.", "Çöl dediğin şey onun derisi.", "Kendinden kaçamazsın."][sira] }
    var renk: Renk { Renk([0xE0A040, 0xC4453A, 0x3FA37A, 0xE9E0C8, 0xE8C24A, 0xF0A8B8, 0xA9C8FF, 0x8A5BFF, 0xFFB03A, 0xB9A6FF][sira]) }
}

enum Bolge: String, Icerik {
    case kumul, kanyon, vaha, kemik, harabe, tuz, gece, cam, firtina
    var ad: String { ["Altın Kumullar", "Kızıl Kanyon", "Zehirli Vaha", "Kemik Ovası", "Gömülü Şehir", "Tuz Çölü", "Ayaz Gecesi", "Obsidyen Tarlası", "Fırtınanın Gözü"][sira] }
    var aciklama: String { ["Çölün kapısı. Güneş tepede.", "Daralan kayalar, tepende kanatlar.", "Su var. İçme.", "Devlerin gelip öldüğü yer.", "Kumun altında bir imparatorluk.", "Göz alan beyaz, çatlayan zemin.", "Güneş battı, avcılar uyandı.", "Zemin cam, altı lav.", "Hiçbir harita buradan sonrasını göstermez."][sira] }
    var boss: Boss { Boss.allCases[sira] }
    var renk: Renk { Renk([0xF2B84B, 0xD9553A, 0x4FB58A, 0xE6D9B8, 0xC79A4B, 0xF4B6C2, 0x5B7FD6, 0x7A4BE0, 0xE08A3A][sira]) }
}

enum Tuzak: String, Icerik {
    case goktasi, mayin, cit, sahte, girdap, hortum, ayaz, kaya, gayzer, zehir
    var ad: String { ["Göktaşı Yağmuru", "Kum Mayını", "Güneş Çiti", "Sahte Sandık", "Yutan Kum", "Gezgin Hortum", "Ayaz Bulutu", "Yuvarlanan Kaya", "Gayzer", "Zehir Bulutu"][sira] }
    var aciklama: String { ["Gölgeyi gör, altından çekil.", "Yaklaşırsan sayar: üç, iki, bir…", "İki dikilitaş arasında yanan ışın. Boşluktan geç.", "Dişleri olan hediye.", "Seni ortasına çeker.", "Gemini savurur.", "İçinde ağırlaşırsın.", "Kırılmaz. Kaç.", "Önce çatlak, sonra ateş.", "İçinde durdukça canın erir."][sira] }
}

enum Esya: String, Icerik {
    case cevher1, cevher2, cevher3, altin, hurma, matara, miknatis, bomba, kalkan, sandik
    var ad: String { ["Küçük Cevher", "Cevher", "Büyük Cevher", "Altın", "Hurma", "Su Matarası", "Mıknatıs", "Kum Bombası", "Kalkan", "Sandık"][sira] }
    var aciklama: String { ["Deneyim verir.", "Bolca deneyim.", "Çok deneyim.", "Hangarda harcanır.", "Özel gücünü doldurur.", "Can verir.", "Yerdeki her şeyi çeker.", "Ekranı temizler.", "Bir vuruşu yutar.", "Boss ganimeti."][sira] }
}

enum DusmanMermi: String, CaseIterable, Codable { case kum, diken, zehir, kor, buz, kemik, simsek, sargi
    /// Çıkıştan sonraki hız eğrisi. Fırlatılan ağır şeyler hızlı çıkıp havada yavaşlar; damla ve kor toparlanıp gelir; sivri olanlar gerilip fırlar. Ortalama hız aynı kalır.
    func akis(_ yas: Double) -> Double {
        let (ilk, son, sure) = switch self { case .kum, .kemik, .sargi: (1.30, 0.95, 0.60); case .zehir, .kor: (0.60, 1.05, 0.50); case .diken, .buz, .simsek: (0.35, 1.08, 0.50) }
        let t = min(max(yas / sure, 0), 1); return ilk + (son - ilk) * t * t * (3 - 2 * t)
    }
    /// Çarpınca ya da silinince neye dağılır
    var dagilma: (Efekt, Renk) {
        switch self { case .kum: (.kum, Renk(0xF0B868)); case .diken: (.kum, Renk(0xC4DC80)); case .zehir: (.damla, Renk(0xA8F040)); case .kor: (.alevParca, Renk(0xFF8A48))
        case .buz: (.buzKirik, Renk(0xBFE8FF)); case .kemik: (.kemikParca, Renk(0xEDE6D2)); case .simsek: (.kivilcim, Renk(0xD8A0FF)); case .sargi: (.toz, Renk(0xD8CBA6)) }
    }
}

/// Koşu içinde seviye atlayınca seçilen pasif kartlar (her biri 5 seviye)
enum Kart: String, Icerik {
    case hasar, atis, kritik, can, zirh, miknatis, ceviklik, alan, sure, sans, bilgelik, ozel, vampir, diken, ikizler, simurg
    var ad: String { ["Kor Barutu", "Hızlı Tetik", "Keskin Göz", "Deve Hörgücü", "Taş Deri", "Mıknatıs", "Rüzgâr Ayağı", "Geniş Ufuk", "Uzun Gölge", "Falcı Kahvesi", "Bilge Baykuş", "Hurma Bahçesi", "Kan Tutkusu", "Kirpi Zırhı", "İkizler", "Simurg Tüyü"][sira] }
    var aciklama: String { ["Bütün hasar +\u{2060}%12", "Ateş hızı +\u{2060}%10", "Kritik şansı +\u{2060}%6, kritik hasarı +\u{2060}%15", "En yüksek can +20, 20 can doldurur", "Alınan hasar -\u{2060}%8", "Çekim alanı +\u{2060}%35", "Gemi hızı +\u{2060}%8, vurulunca kısa dokunulmazlık +\u{2060}%15", "Patlama ve alan etkileri +\u{2060}%14", "Süreli etkiler +\u{2060}%18", "Eşya düşme şansı +\u{2060}%15", "Deneyim +\u{2060}%10", "Özel güç %15 daha çabuk dolar", "Öldürünce %3 şansla 2 can", "Çarpan düşmana 40 hasar, çarpma hasarı -\u{2060}%10", "%8 şansla her atış iki kez çıkar", "Bir kez küllerinden doğarsın (en çok 2)"][sira] }
    var renk: Renk { Renk([0xFF6A3D, 0xFFC93C, 0xFF4D6D, 0xE07A5F, 0xA0917B, 0x5AA9E6, 0x9BE3C1, 0xF4A259, 0xB58DF0, 0xC98B5B, 0x7DA7D9, 0xD98C3F, 0xD7263D, 0x8AA06A, 0x6FD6D0, 0xFFB000][sira]) }
    var enCok: Int { self == .simurg ? 2 : 5 }
}

/// Atölye: kalıcı geliştirmeler (altınla)
enum Gelistirme: String, Icerik {
    case govde, namlu, tetik, pervane, zirh, cekim, ogrenme, kese, guc, kader, onarim, baslangic
    var ad: String { ["Gövde", "Namlu", "Tetik", "Pervane", "Zırh", "Çekim", "Seyir Defteri", "Kese", "Özel Güç", "Kader", "Onarım", "Hazırlık"][sira] }
    var aciklama: String { ["En yüksek can +8", "Hasar +\u{2060}%4", "Ateş hızı +\u{2060}%3", "Gemi hızı +\u{2060}%3", "Alınan hasar -\u{2060}%2", "Çekim alanı +\u{2060}%10", "Deneyim +\u{2060}%4", "Kazanılan altın +\u{2060}%8", "Özel güç %5 daha çabuk dolar", "Kart ekranında +1 yeniden çekme hakkı", "Her bölge sonunda +\u{2060}%5 can", "Koşuya +1 kartla başla"][sira] }
    var enCok: Int { [10, 10, 10, 6, 10, 6, 8, 8, 8, 3, 5, 3][sira] }
    var ilkFiyat: Int { [80, 100, 100, 90, 90, 60, 90, 70, 90, 400, 120, 900][sira] }
    func fiyat(_ seviye: Int) -> Int { Int((Double(ilkFiyat) * pow(1.55, Double(seviye))) / 10) * 10 }
}

enum Zorluk: Int, CaseIterable, Codable { case sakin, dengeli, cehennem
    var ad: String { ["Sakin", "Dengeli", "Cehennem"][rawValue] }
    var aciklama: String { ["Rahat rahat uç.", "Terletir ama ezmez.", "Ödül çok, merhamet yok."][rawValue] }
    var altinCarpani: Double { [0.8, 1, 1.6][rawValue] }
}

/// Gemi izi: katman ödülü. Her biri ayrı şekilde, yalnız renkle ayrılmaz
enum Iz: String, Icerik { case halka, yildiz, cam, kor
    var ad: String { ["Halka", "Yıldız", "Cam", "Kor"][sira] }
    var aciklama: String { ["Ardında genişleyen halkalar.", "Dört köşeli yıldızlar.", "Savrulan cam kırıkları.", "Yükselen kor parçaları."][sira] }
    var efekt: Efekt { [.halka, .parilti, .cam, .alevParca][sira] }
    var renk: Renk { Renk([0x7DE3FF, 0xFFE08A, 0xE8F6FF, 0xFF8A3D][sira]) }
    /// Hangi katman bitince açılır
    var katman: Int { [2, 4, 6, 8][sira] }
}

enum Mod: String, CaseIterable, Codable { case sefer, sonsuz, gunluk, avcilar
    var ad: String { switch self { case .sefer: "Sefer"; case .sonsuz: "Sonsuz Çöl"; case .gunluk: "Günün Koşusu"; case .avcilar: "Dev Avı" } }
    var aciklama: String { switch self { case .sefer: "Dokuz bölge, dokuz dev. Kazandıkça silahlarınla devam et."; case .sonsuz: "Bitmeyen dalgalar. Ne kadar dayanırsın?"; case .gunluk: "Her gün tek harita, aynı gemi, aynı kurallar."; case .avcilar: "On dev arka arkaya. Nefes yok." } }
    /// Açılması için bitirilmesi gereken bölge sayısı
    var kilit: Int { switch self { case .sefer: 0; case .gunluk: 1; case .sonsuz: 2; case .avcilar: 4 } }
}

extension Icerik { var sira: Int { Self.allCases.firstIndex(of: self) as! Int } }

/// Boss çiziminin oyuna yarayan noktaları (çizimle aynı koordinatta)
struct BossNokta { var carp: [(V, Double)]; var agiz: [V] }

enum Efekt: String, CaseIterable { case parlama, halka, kivilcim, duman, toz, parilti, buzKirik, damla, kemikParca, tasParca, cam, kalkan, golge, uyari, hedef, yildirimUc, alevParca, kum }

enum SesTuru: String, CaseIterable { case vurus, vurusAgir, vurusZirh, patlamaKucuk, patlamaBuyuk, bossPatlama, bossKukreme, hasar, oldu, cevher, altin, hurma, can, guclen, bomba, kart, kartSec, seviye, evrim, gucHazir, guc, uyari, dalga, kazandi, kaybetti, dugme, satinAl, hata, sandik, sayac, kalkanKirildi, simurg, kombo, buz, lazerHazir, lazer, tukur, kukreKucuk }
enum Muzik: String, CaseIterable { case menu, kumul, kanyon, vaha, kemik, harabe, tuz, gece, cam, firtina, boss, sonBoss }
