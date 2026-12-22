part of '../main.dart';

const levels = ['Kolay', 'Orta', 'İleri'];
const goals = [
  'Konuşurken takılma yaşıyorum.',
  'Kelimeleri hatırlamakta zorlanıyorum.',
  'Cümle kurmakta zorlanıyorum.',
  'Söylenenleri anlamakta zorlanıyorum.',
  'Kendimi konuşarak ifade etmekte zorlanıyorum.',
  'Günlük konuşma pratiği yapmak istiyorum.',
];
const groups = [
  'Konuşma Pratiği',
  'Dil ve Kelime Egzersizleri',
  'Günlük Yaşam Senaryoları',
  'Kendi Dünyam',
];
const activities = [
  (
    'Sesli Okuma',
    'Kısa metinleri kendi hızında oku.',
    Icons.menu_book_outlined,
  ),
  ('Serbest Konuşma', 'Bir konu seç ve düşüncelerini paylaş.', Icons.mic_none),
  ('Görsel Anlatımı', 'Resimde gördüklerini anlat.', Icons.landscape_outlined),
  (
    'Hikâye Tamamlama',
    'Hikâyeye kendi sonunu ekle.',
    Icons.auto_stories_outlined,
  ),
  ('Ritimli Okuma', 'İstersen ritimle birlikte oku.', Icons.graphic_eq),
  ('Nesne Adlandırma', 'Nesnenin adını hatırla.', Icons.apple),
  ('Dinle ve Bul', 'Duyduğun kelimenin resmini seç.', Icons.headphones),
  ('Kelime Tamamlama', 'Eksik harfi bul.', Icons.spellcheck),
  ('Cümle Oluşturma', 'Kelimeleri sıraya diz.', Icons.short_text),
  ('Anlamsal Eşleştirme', 'Birlikte kullanılan nesneleri bul.', Icons.link),
  ('Kategori Bulma', 'Nesnenin grubunu seç.', Icons.category_outlined),
  (
    'Yönerge Takibi',
    'Yönergeye uygun resmi dokunarak seç.',
    Icons.touch_app_outlined,
  ),
  ('Kafede Sipariş Verme', 'İçeceğini seç.', Icons.local_cafe_outlined),
  (
    'Market Alışverişi',
    'Alışverişini tamamla.',
    Icons.shopping_basket_outlined,
  ),
  ('Hastanede İletişim', 'Danışmadan bilgi al.', Icons.local_hospital_outlined),
  ('Telefon Görüşmesi', 'Bir arkadaşınla plan yap.', Icons.phone_outlined),
  ('Kendini Tanıtma', 'Yeni bir komşuyla tanış.', Icons.waving_hand_outlined),
  ('Yol Tarifi Sorma', 'Gideceğin yeri sor.', Icons.map_outlined),
  (
    'Fotoğraflarım',
    'Kendi kartlarını oluştur ve hatırla.',
    Icons.photo_library_outlined,
  ),
];
const readings = [
  'Camı açtım. İçeri serin hava girdi. Bir kuş öttü.',
  'Bugün hava açık. Sahilde yürüdüm. Mavi bir taş buldum.',
  'Çayı demledim. İki bardak çıkardım. Arkadaşım geldi.',
  'Kedi uyandı. Patilerini uzattı. Güneşe doğru yürüdü.',
  'Yağmur başlayınca küçük bir dükkâna sığındık. Raflarda renk renk defterler vardı. Yeşil olanı seçtim.',
  'Pazar sabahı erkenden yola çıktık. Gölün kenarında durup ördeklerin suya dalışını izledik.',
  'Balkona üç saksı yerleştirdim. İlkine nane, diğerlerine fesleğen ektim. Şimdi her sabah onları suluyorum.',
  'Eski bir kutuda dedemin saatini buldum. Saat durmuştu ama kayışı hâlâ onun sabunu gibi kokuyordu.',
  'Vapur iskeleden uzaklaştıkça kıyıdaki sesler birbirine karışıyordu. Güvertede oturan bir yolcu, yanından hiç ayırmadığı küçük defterine şehrin siluetini çiziyordu.',
  'Kütüphanedeki en eski atlası açtığımda sayfaların arasından kurutulmuş bir yaprak düştü. Onu oraya bırakan kişinin hangi ülkeye gitmeyi hayal ettiğini merak ettim.',
  'Mahallemizde yıllardır boş duran arsayı birlikte bir bahçeye dönüştürdük. İlk domatesleri topladığımız gün, emeği geçen herkesin buluştuğu uzun bir sofra kurduk.',
  'Konser başlamadan hemen önce salonun ışıkları yavaşça söndü. Kemanın ilk notaları duyulduğunda, çocukluğumda annemin mırıldandığı o tanıdık ezgiyi hemen hatırladım.',
];
const topics = [
  'Sabah rutinin nasıl?',
  'En sevdiğin yemek nasıl yapılır?',
  'Mahalleni anlat.',
  'Bir arkadaşını tanıt.',
  'Hangi mevsimi seversin?',
  'Bugün seni ne güldürdü?',
  'Bir tatil anını anlat.',
  'Hafta sonu ne yapmak istersin?',
  'En sevdiğin şarkı sana ne hissettiriyor?',
  'Nasıl bir evde yaşamak isterdin?',
  'Pazardan neler alırsın?',
  'Bir çocukluk oyununu anlat.',
  'Hangi şehri görmek istersin?',
  'Sevdiğin bir filmi anlat.',
  'En son ne öğrendin?',
  'Bir misafiri nasıl karşılarsın?',
  'Hangi hayvanı seversin?',
  'En sevdiğin koku nedir?',
  'Bir bayram gününü anlat.',
  'Bugün kendine nasıl vakit ayırdın?',
];
const stories = [
  'Kapının önünde ismimin yazılı olduğu küçük bir paket vardı. Açınca…',
  'Son otobüsü kaçırmıştım. Tam o sırada…',
  'Bahçede toprağı kazarken parlak bir kutu bulduk. İçinde…',
  'Kedim bu sabah eve bir mektupla döndü. Mektupta…',
  'Tren durunca herkes pencereye koştu. Dışarıda…',
  'Fırıncı bana fazladan bir ekmek verdi ve…',
  'Deniz kıyısında bir şişe buldum. Üzerinde…',
  'Telefonum çaldı. Yıllardır duymadığım bir ses…',
  'Sahneye çıktığımda ışıklar kesildi. Sonra…',
  'Fotoğraf albümünde tanımadığım bir yer gördüm. Anneme sorunca…',
];
const sentences = [
  ['ben su içiyorum', 'su içiyorum ben'],
  ['bugün eve geldim', 'eve bugün geldim'],
  ['sabah sıcak çay içtim', 'sıcak çay içtim sabah'],
  ['çocuk bahçede top oynuyor', 'bahçede çocuk top oynuyor'],
  ['dün annemle pazara erken gittik', 'annemle dün pazara erken gittik'],
  [
    'bugün parkta eski arkadaşımı gördüm',
    'parkta bugün eski arkadaşımı gördüm',
  ],
];
const pairs = [
  ('Anahtar', 'Kapı'),
  ('Diş fırçası', 'Diş macunu'),
  ('Kaşık', 'Çorba'),
  ('Kalem', 'Defter'),
  ('Yastık', 'Yatak'),
  ('Bardak', 'Su'),
  ('Çivi', 'Çekiç'),
  ('Yağmur', 'Şemsiye'),
];
