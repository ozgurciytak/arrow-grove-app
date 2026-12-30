class GardenVariant {
  const GardenVariant({
    required this.index,
    required this.name,
    required this.icon,
  });

  final int index;
  final String name;
  final String icon;
}

class GardenItem {
  const GardenItem({
    required this.id,
    required this.name,
    required this.seedCost,
    required this.variants,
  });

  final String id;
  final String name;
  final int seedCost;
  final List<GardenVariant> variants;
}

class GardenArea {
  const GardenArea({
    required this.id,
    required this.name,
    required this.description,
    this.unlockAreaId,
    required this.items,
  });

  final int id;
  final String name;
  final String description;
  final int? unlockAreaId; // null ise başlangıçta açık
  final List<GardenItem> items;
}

/// Dokümandaki 6 alan ve nesne sayıları
const List<GardenArea> allGardenAreas = [
  // 1. Alan: Giriş kapısı (4 nesne) - Başlangıçtan açık
  GardenArea(
    id: 1,
    name: 'Giriş Kapısı',
    description: 'Bahçenin terk edilmiş ana girişini canlandır.',
    unlockAreaId: null,
    items: [
      GardenItem(
        id: 'gate_door',
        name: 'Giriş Kapısı',
        seedCost: 5,
        variants: [
          GardenVariant(index: 0, name: 'Rustik Ahşap', icon: '🚪'),
          GardenVariant(index: 1, name: 'Ferforje Demir', icon: '⛩️'),
          GardenVariant(index: 2, name: 'Sarmaşıklı Çit', icon: '🌿'),
        ],
      ),
      GardenItem(
        id: 'gate_pillars',
        name: 'Taş Sütunlar',
        seedCost: 6,
        variants: [
          GardenVariant(index: 0, name: 'Doğal Granit', icon: '🏛️'),
          GardenVariant(index: 1, name: 'Eski Tuğla', icon: '🧱'),
          GardenVariant(index: 2, name: 'Yosunlu Mermer', icon: '🗿'),
        ],
      ),
      GardenItem(
        id: 'gate_arch',
        name: 'Gül Kemeri',
        seedCost: 8,
        variants: [
          GardenVariant(index: 0, name: 'Kırmızı Gül', icon: '🌹'),
          GardenVariant(index: 1, name: 'Mor Yasemin', icon: '💐'),
          GardenVariant(index: 2, name: 'Beyaz Manolya', icon: '🌸'),
        ],
      ),
      GardenItem(
        id: 'gate_sign',
        name: 'Tabela & Fener',
        seedCost: 6,
        variants: [
          GardenVariant(index: 0, name: 'Ahşap Oyma', icon: '🪧'),
          GardenVariant(index: 1, name: 'Bakır Gaz Lambası', icon: '🏮'),
          GardenVariant(index: 2, name: 'Güneş Işığı Taşı', icon: '✨'),
        ],
      ),
    ],
  ),

  // 2. Alan: Gölet (5 nesne) - 1. alan tamamlanınca
  GardenArea(
    id: 2,
    name: 'Gölet',
    description: 'Huzurlu su sesleri ve nilüferler.',
    unlockAreaId: 1,
    items: [
      GardenItem(
        id: 'pond_water',
        name: 'Nilüfer Havuzu',
        seedCost: 10,
        variants: [
          GardenVariant(index: 0, name: 'Pembe Nilüfer', icon: '🪷'),
          GardenVariant(index: 1, name: 'Mavi Su Perisi', icon: '💧'),
          GardenVariant(index: 2, name: 'Sarı Sazlık', icon: '🌾'),
        ],
      ),
      GardenItem(
        id: 'pond_pier',
        name: 'Ahşap İskele',
        seedCost: 12,
        variants: [
          GardenVariant(index: 0, name: 'Meşe Güverte', icon: '🪵'),
          GardenVariant(index: 1, name: 'Bambu Platform', icon: '🎋'),
        ],
      ),
      GardenItem(
        id: 'pond_fountain',
        name: 'Taş Fıskiye',
        seedCost: 14,
        variants: [
          GardenVariant(index: 0, name: 'Kuğu Heykeli', icon: '🦢'),
          GardenVariant(index: 1, name: 'Katmanlı Şelale', icon: '⛲'),
          GardenVariant(index: 2, name: 'Zen Taşı Su Yolu', icon: '🪨'),
        ],
      ),
      GardenItem(
        id: 'pond_tree',
        name: 'Salkım Söğüt',
        seedCost: 15,
        variants: [
          GardenVariant(index: 0, name: 'Zümrüt Söğüt', icon: '🌳'),
          GardenVariant(index: 1, name: 'Altın Huş', icon: '🍂'),
        ],
      ),
      GardenItem(
        id: 'pond_fish',
        name: 'Koi Balıkları',
        seedCost: 10,
        variants: [
          GardenVariant(index: 0, name: 'Turuncu Koi', icon: '🐟'),
          GardenVariant(index: 1, name: 'Alacalı Japon Balığı', icon: '🐠'),
        ],
      ),
    ],
  ),

  // 3. Alan: Sera (5 nesne) - 2. alan tamamlanınca
  GardenArea(
    id: 3,
    name: 'Sera',
    description: 'Dört mevsim yeşeren botanik cenneti.',
    unlockAreaId: 2,
    items: [
      GardenItem(
        id: 'greenhouse_glass',
        name: 'Cam Kubbe',
        seedCost: 16,
        variants: [
          GardenVariant(index: 0, name: 'Viktorya Camı', icon: '🏛️'),
          GardenVariant(index: 1, name: 'Prizma Geometrik', icon: '💎'),
        ],
      ),
      GardenItem(
        id: 'greenhouse_benches',
        name: 'Botanik Masaları',
        seedCost: 15,
        variants: [
          GardenVariant(index: 0, name: 'Sedir Masalar', icon: '🪴'),
          GardenVariant(index: 1, name: 'Mermer Raflar', icon: '🌱'),
        ],
      ),
      GardenItem(
        id: 'greenhouse_plants',
        name: 'Egzotik Bitkiler',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Orkide Koleksiyonu', icon: '🌺'),
          GardenVariant(index: 1, name: 'Tropikal Eğrelti Otu', icon: '🌿'),
          GardenVariant(index: 2, name: 'Sukulent Ailesi', icon: '🌵'),
        ],
      ),
      GardenItem(
        id: 'greenhouse_irrigation',
        name: 'Sulama Sistemi',
        seedCost: 14,
        variants: [
          GardenVariant(index: 0, name: 'Bakır Damlama', icon: '🚿'),
          GardenVariant(index: 1, name: 'Sisleme Püskürtücü', icon: '🌫️'),
        ],
      ),
      GardenItem(
        id: 'greenhouse_canopy',
        name: 'Güneş Tentesi',
        seedCost: 12,
        variants: [
          GardenVariant(index: 0, name: 'Keten Kanvas', icon: '⛺'),
          GardenVariant(index: 1, name: 'Hasır Gölgelik', icon: '👒'),
        ],
      ),
    ],
  ),

  // 4. Alan: Çiçek Tarlası (6 nesne) - 3. alan tamamlanınca
  GardenArea(
    id: 4,
    name: 'Çiçek Tarlası',
    description: 'Rengarenk çiçekler ve kokular vadisi.',
    unlockAreaId: 3,
    items: [
      GardenItem(
        id: 'flower_lavender',
        name: 'Lavanta Yatağı',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Provence Lavantası', icon: '🪻'),
          GardenVariant(index: 1, name: 'İngiliz Biberiyesi', icon: '🌿'),
        ],
      ),
      GardenItem(
        id: 'flower_tulips',
        name: 'Lale Tarlası',
        seedCost: 20,
        variants: [
          GardenVariant(index: 0, name: 'Gökkuşağı Lalesi', icon: '🌷'),
          GardenVariant(index: 1, name: 'Güneş Papatyaları', icon: '🌼'),
          GardenVariant(index: 2, name: 'Gece Sümbülü', icon: '🪻'),
        ],
      ),
      GardenItem(
        id: 'flower_windmill',
        name: 'Rüzgargülü',
        seedCost: 22,
        variants: [
          GardenVariant(index: 0, name: 'Pirinç Fırıldak', icon: '🌀'),
          GardenVariant(index: 1, name: 'Ahşap Yeldeğirmeni', icon: '🪁'),
        ],
      ),
      GardenItem(
        id: 'flower_fence',
        name: 'Sınır Çiti',
        seedCost: 16,
        variants: [
          GardenVariant(index: 0, name: 'Beyaz Çit', icon: '🪵'),
          GardenVariant(index: 1, name: 'Taş Duvar', icon: '🧱'),
        ],
      ),
      GardenItem(
        id: 'flower_beehive',
        name: 'Arı Kovanı',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Geleneksel Sepet', icon: '🐝'),
          GardenVariant(index: 1, name: 'Renkli Ahşap Sandık', icon: '🍯'),
        ],
      ),
      GardenItem(
        id: 'flower_butterfly',
        name: 'Kelebek Yuvası',
        seedCost: 15,
        variants: [
          GardenVariant(index: 0, name: 'Mavi Kelebek Çekici', icon: '🦋'),
          GardenVariant(index: 1, name: 'Nektar İstasyonu', icon: '🌸'),
        ],
      ),
    ],
  ),

  // 5. Alan: Köprü ve Patika (6 nesne) - 4. alan tamamlanınca
  GardenArea(
    id: 5,
    name: 'Köprü ve Patika',
    description: 'Adım adım huzura giden tahta yollar.',
    unlockAreaId: 4,
    items: [
      GardenItem(
        id: 'bridge_structure',
        name: 'Kemerli Köprü',
        seedCost: 24,
        variants: [
          GardenVariant(index: 0, name: 'Kırmızı Japon Köprüsü', icon: '🌉'),
          GardenVariant(index: 1, name: 'Antik Taş Kemer', icon: '🏛️'),
          GardenVariant(index: 2, name: 'Doğal Ağaç Kütüğü', icon: '🪵'),
        ],
      ),
      GardenItem(
        id: 'bridge_path',
        name: 'Çakıl Patika',
        seedCost: 20,
        variants: [
          GardenVariant(index: 0, name: 'Beyaz Mermer Taşlar', icon: '⚪'),
          GardenVariant(index: 1, name: 'Mozaik Parke', icon: '🧩'),
        ],
      ),
      GardenItem(
        id: 'bridge_railing',
        name: 'Korkuluk',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Halat & Kütük', icon: '🪢'),
          GardenVariant(index: 1, name: 'İşlemeli Bakır', icon: '🔱'),
        ],
      ),
      GardenItem(
        id: 'bridge_lanterns',
        name: 'Bahçe Fenerleri',
        seedCost: 22,
        variants: [
          GardenVariant(index: 0, name: 'Kağıt Asma Fener', icon: '🏮'),
          GardenVariant(index: 1, name: 'Taş Pagoda Lambası', icon: '🗿'),
          GardenVariant(index: 2, name: 'Ateşböceği Kavanozu', icon: '🫙'),
        ],
      ),
      GardenItem(
        id: 'bridge_bench',
        name: 'Göl Kenarı Bank',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Döküm Demir Bank', icon: '🪑'),
          GardenVariant(index: 1, name: 'Ahşap Salıncak', icon: '🛋️'),
        ],
      ),
      GardenItem(
        id: 'bridge_spring',
        name: 'Doğal Çeşme',
        seedCost: 20,
        variants: [
          GardenVariant(index: 0, name: 'Kaya Pınarı', icon: '🚰'),
          GardenVariant(index: 1, name: 'Bambu Oluk Su Çarkı', icon: '⚙️'),
        ],
      ),
    ],
  ),

  // 6. Alan: Ağaç Evi (8 nesne) - 5. alan tamamlanınca
  GardenArea(
    id: 6,
    name: 'Ağaç Evi',
    description: 'Büyük Çınar ağacının dallarında huzurlu bir sığınak.',
    unlockAreaId: 5,
    items: [
      GardenItem(
        id: 'treehouse_ladder',
        name: 'Asma Merdiven',
        seedCost: 22,
        variants: [
          GardenVariant(index: 0, name: 'Spiral Ahşap Merdiven', icon: '🪜'),
          GardenVariant(index: 1, name: 'Halat Basamaklar', icon: '🧗'),
        ],
      ),
      GardenItem(
        id: 'treehouse_deck',
        name: 'Ağaç Terası',
        seedCost: 28,
        variants: [
          GardenVariant(index: 0, name: 'Geniş Çam Platform', icon: '🪵'),
          GardenVariant(index: 1, name: 'Sarmaşıklı Balkon', icon: '🌿'),
        ],
      ),
      GardenItem(
        id: 'treehouse_roof',
        name: 'Çatı İskeleti',
        seedCost: 30,
        variants: [
          GardenVariant(index: 0, name: 'Saman Çatı', icon: '🛖'),
          GardenVariant(index: 1, name: 'Kırmızı Kiremit', icon: '🏠'),
          GardenVariant(index: 2, name: 'Cam Gökyüzü Penceresi', icon: '🪟'),
        ],
      ),
      GardenItem(
        id: 'treehouse_hammock',
        name: 'Dinlenme Hamağı',
        seedCost: 20,
        variants: [
          GardenVariant(index: 0, name: 'Örgü Keten Hamak', icon: '🛌'),
          GardenVariant(index: 1, name: 'Yastıklı Sallanan Koltuk', icon: '🪑'),
        ],
      ),
      GardenItem(
        id: 'treehouse_telescope',
        name: 'Gözlem Dürbünü',
        seedCost: 25,
        variants: [
          GardenVariant(index: 0, name: 'Antik Pirinç Teleskop', icon: '🔭'),
          GardenVariant(index: 1, name: 'Kuş Gözlem Dürbünü', icon: '👀'),
        ],
      ),
      GardenItem(
        id: 'treehouse_birdhouses',
        name: 'Kuş Yuvaları',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Minyatür Kulübeler', icon: '🐦'),
          GardenVariant(index: 1, name: 'Kabak Kuş Evi', icon: '🪺'),
        ],
      ),
      GardenItem(
        id: 'treehouse_lights',
        name: 'Peri Işıkları',
        seedCost: 20,
        variants: [
          GardenVariant(index: 0, name: 'Sıcak Sarı Damlalar', icon: '💡'),
          GardenVariant(index: 1, name: 'Yıldız Işıltısı', icon: '⭐'),
          GardenVariant(index: 2, name: 'Renkli Kristaller', icon: '🔮'),
        ],
      ),
      GardenItem(
        id: 'treehouse_flowers',
        name: 'Saksı Çiçekleri',
        seedCost: 18,
        variants: [
          GardenVariant(index: 0, name: 'Sarkan Petunyalar', icon: '💐'),
          GardenVariant(index: 1, name: 'Sarmaşık Sardunyalar', icon: '🌺'),
        ],
      ),
    ],
  ),
];

/// Verilen alanın kilidinin açık olup olmadığını kontrol eder.
bool isAreaUnlocked(GardenArea area, Set<String> unlockedItems) {
  if (area.unlockAreaId == null) return true;

  // Önceki alanın TÜM nesneleri tamamlanmış mı?
  final prevArea = allGardenAreas.firstWhere((a) => a.id == area.unlockAreaId);
  return prevArea.items.every((item) => unlockedItems.contains(item.id));
}
