import 'package:flutter/material.dart';

import '../data/garden_data.dart';
import '../services/save_service.dart';

class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: allGardenAreas.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showVariantPicker(GardenItem item, int currentVariant) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF243328),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.name} – Stil Seç',
                style: const TextStyle(
                  color: Color(0xFFE8F1D8),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Bahçene en uygun görünümü seçebilirsin:',
                style: TextStyle(color: Color(0xFFA3B18A), fontSize: 14),
              ),
              const SizedBox(height: 20),
              ...item.variants.map((variant) {
                final isSelected = variant.index == currentVariant;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected ? const Color(0xFF6FAE6A) : Colors.white12,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    tileColor: isSelected ? const Color(0xFF344E41) : const Color(0xFF1B261D),
                    leading: Text(variant.icon, style: const TextStyle(fontSize: 28)),
                    title: Text(
                      variant.name,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFFFFD166) : const Color(0xFFE8F1D8),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: Color(0xFF6FAE6A))
                        : null,
                    onTap: () async {
                      await SaveService.setGardenItemVariant(item.id, variant.index);
                      if (mounted) setState(() {});
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Future<void> _repairItem(GardenItem item) async {
    final success = await SaveService.spendSeeds(item.seedCost);
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yeterli tohum yok! Bulmaca çözerek tohum kazan.')),
      );
      return;
    }

    await SaveService.unlockGardenItem(item.id, variant: 0);
    if (!mounted) return;
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF344E41),
        content: Row(
          children: [
            const Text('✨', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${item.name} başarıyla onarıldı!',
                style: const TextStyle(color: Color(0xFFE8F1D8), fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final save = SaveService.data;
    final unlockedItems = save.unlockedGardenItems;
    final variants = save.gardenItemVariants;

    return Scaffold(
      backgroundColor: const Color(0xFF19241C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2A24),
        foregroundColor: const Color(0xFFE8F1D8),
        title: const Text('Bahçe Onarımı 🌿', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x33000000),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🌰', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Text(
                  '${save.seedCount}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFF6FAE6A),
          indicatorWeight: 3,
          labelColor: const Color(0xFFE8F1D8),
          unselectedLabelColor: const Color(0xFFA3B18A),
          tabs: allGardenAreas.map((area) {
            final unlocked = isAreaUnlocked(area, unlockedItems);
            return Tab(
              child: Row(
                children: [
                  if (!unlocked) ...[
                    const Icon(Icons.lock_rounded, size: 16, color: Colors.white38),
                    const SizedBox(width: 6),
                  ],
                  Text(area.name),
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: allGardenAreas.map((area) {
          final unlocked = isAreaUnlocked(area, unlockedItems);

          if (!unlocked) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Color(0x22FFFFFF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_rounded, size: 40, color: Colors.white54),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${area.name} Kilitli',
                      style: const TextStyle(
                        color: Color(0xFFE8F1D8),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bu alanı açmak için lütfen önceki alanı tamamen onar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFA3B18A), fontSize: 15),
                    ),
                  ],
                ),
              ),
            );
          }

          // Alan Açık: İlerleme ve Nesne Listesi
          final repairedCount = area.items.where((i) => unlockedItems.contains(i.id)).length;
          final totalCount = area.items.length;
          final progress = repairedCount / totalCount;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              // Alan Başlığı & İlerleme Çubuğu
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF243328),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF344E41)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          area.name,
                          style: const TextStyle(
                            color: Color(0xFFE8F1D8),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '$repairedCount / $totalCount Onarıldı',
                          style: const TextStyle(
                            color: Color(0xFFFFD166),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      area.description,
                      style: const TextStyle(color: Color(0xFFA3B18A), fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation(Color(0xFF6FAE6A)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Nesnelerin Kartları
              ...area.items.map((item) {
                final isRepaired = unlockedItems.contains(item.id);
                final currentVariantIndex = variants[item.id] ?? 0;
                final currentVariant = item.variants.firstWhere(
                  (v) => v.index == currentVariantIndex,
                  orElse: () => item.variants.first,
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isRepaired ? const Color(0xFF223126) : const Color(0xFF1D2620),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isRepaired ? const Color(0xFF4A6B53) : Colors.white12,
                      width: isRepaired ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Simge
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: isRepaired ? const Color(0xFF344E41) : Colors.white10,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            isRepaired ? currentVariant.icon : '🏚️',
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Nesne İsmi ve Durumu
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                color: Color(0xFFE8F1D8),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isRepaired
                                  ? 'Stil: ${currentVariant.name}'
                                  : 'Gereken: ${item.seedCost} Tohum',
                              style: TextStyle(
                                color: isRepaired
                                    ? const Color(0xFFA3B18A)
                                    : const Color(0xFFFFD166),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Eylem Butonu
                      if (isRepaired)
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFA3B18A),
                            side: const BorderSide(color: Color(0xFF4A6B53)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _showVariantPicker(item, currentVariantIndex),
                          child: const Text('Stil'),
                        )
                      else
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: save.seedCount >= item.seedCost
                                ? const Color(0xFF588157)
                                : Colors.white24,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => _repairItem(item),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🌰', style: TextStyle(fontSize: 14)),
                              const SizedBox(width: 4),
                              Text('${item.seedCost}'),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          );
        }).toList(),
      ),
    );
  }
}
