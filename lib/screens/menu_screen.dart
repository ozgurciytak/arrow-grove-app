import 'dart:async';

import 'package:flutter/material.dart';

import '../data/monetization_config.dart';
import '../services/ads_service.dart';
import '../services/daily_service.dart';
import '../services/save_service.dart';
import 'garden_screen.dart';
import 'level_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _isLoading = true;
  Timer? _menuRegenTimer;

  @override
  void initState() {
    super.initState();
    _loadProgress();

    // Menüdeyken 5 dakikalık can dolumunu anlık takip et ve ekranda güncelle
    _menuRegenTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final gained = SaveService.syncLivesRegeneration();
      if (gained || SaveService.data.currentLives < 3) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _menuRegenTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    await SaveService.load();
    final reward = await DailyService.checkDailyLogin();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      if (reward != null) {
        await SaveService.addSeeds(reward.seedReward);
        if (mounted) {
          _showDailyRewardDialog(reward);
        }
      }
    }
  }

  void _showDailyRewardDialog(DailyRewardDay reward) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF243328),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                reward.isBonus ? '🎁 Büyük Seri Ödülü!' : '🌟 Günlük Giriş Ödülü',
                style: const TextStyle(
                  color: Color(0xFFFFD166),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${reward.day}. Gün Serisi!',
                style: const TextStyle(color: Color(0xFFE8F1D8), fontSize: 16),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B261D),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF344E41)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🌰', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Text(
                      '+${reward.seedReward} Tohum Kazanıldı!',
                      style: const TextStyle(
                        color: Color(0xFFE8F1D8),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF588157),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Harika!'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final data = SaveService.data;
            return Dialog(
              backgroundColor: const Color(0xFF243328),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ayarlar',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            color: const Color(0xFFE8F1D8),
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 24),
                    SwitchListTile(
                      activeThumbColor: const Color(0xFF588157),
                      title: const Text('Ses Efektleri', style: TextStyle(color: Color(0xFFE8F1D8))),
                      secondary: const Icon(Icons.volume_up_rounded, color: Color(0xFFA3B18A)),
                      value: data.soundEnabled,
                      onChanged: (val) async {
                        await SaveService.toggleSound();
                        setModalState(() {});
                        setState(() {});
                      },
                    ),
                    SwitchListTile(
                      activeThumbColor: const Color(0xFF588157),
                      title: const Text('Titreşim (Haptik)', style: TextStyle(color: Color(0xFFE8F1D8))),
                      secondary: const Icon(Icons.vibration_rounded, color: Color(0xFFA3B18A)),
                      value: data.vibrationEnabled,
                      onChanged: (val) async {
                        await SaveService.toggleVibration();
                        setModalState(() {});
                        setState(() {});
                      },
                    ),
                    const Divider(color: Colors.white12, height: 32),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFA3B18A)),
                      onPressed: () => _showPrivacyPolicyDialog(),
                      icon: const Icon(Icons.privacy_tip_outlined),
                      label: const Text('Gizlilik Politikası'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: const Color(0xFFE63946)),
                      onPressed: () async {
                        await SaveService.resetAll();
                        setModalState(() {});
                        setState(() {});
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('İlerlemeyi Sıfırla'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Arrow Grove: Ok Bahçesi v1.0.0',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF344E41),
                        ),
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Kapat'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPrivacyPolicyDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF243328),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Gizlilik Politikası',
                style: TextStyle(
                  color: Color(0xFFE8F1D8),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Arrow Grove: Ok Bahçesi kişisel verilerinizi toplamaz, sunucuya göndermez veya üçüncü taraflarla paylaşmaz.\n\n'
                'Seviye ilerlemeniz, tohumlarınız, bahçe seçimleriniz ve ses/titreşim tercihleriniz yalnızca cihazınızda yerel olarak saklanır.\n\n'
                'Çocuklara ve tüm yaş gruplarına uygundur. Bu sürümde reklam bulunmamaktadır.',
                style: TextStyle(color: Color(0xFFA3B18A), fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF588157)),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Tamam'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNoLivesDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setModalState) {
          final timerStr = SaveService.getTimeUntilNextLifeString();
          return Dialog(
            backgroundColor: const Color(0xFF243328),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.favorite_border_rounded, color: Color(0xFFE63946), size: 52),
                  const SizedBox(height: 16),
                  const Text(
                    'Canlar Tükendi!',
                    style: TextStyle(
                      color: Color(0xFFE8F1D8),
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    MonetizationConfig.adsEnabled
                        ? 'Canların her 5 dakikada 1 otomatik dolar. Bekleyebilir veya reklam izleyerek hemen +1 can alabilirsin.'
                        : 'Canların her 5 dakikada 1 otomatik dolar. Bekleyebilir veya ${MonetizationConfig.extraLifeSeedCost} tohumla hemen +1 can alabilirsin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFA3B18A), fontSize: 14),
                  ),
                  if (timerStr.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0x33000000),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFD166).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.timer_outlined, color: Color(0xFFFFD166), size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Yeni can dolumu: $timerStr',
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF3A5A40),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        if (MonetizationConfig.adsEnabled) {
                          final ads = FakeAdsService();
                          final rewarded = await ads.showRewarded(RewardType.extraLife);
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (rewarded) {
                            await SaveService.updateLives(1);
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('1 Can Eklendi!')),
                            );
                          }
                        } else {
                          final ok = await SaveService.spendSeeds(MonetizationConfig.extraLifeSeedCost);
                          if (!ctx.mounted) return;
                          if (ok) {
                            await SaveService.updateLives(1);
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (!mounted) return;
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('1 Can Eklendi!')),
                            );
                          } else {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Yeterli tohum yok! (${MonetizationConfig.extraLifeSeedCost} tohum gerekli)',
                                ),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(
                        MonetizationConfig.adsEnabled
                            ? Icons.play_circle_fill_rounded
                            : Icons.favorite_rounded,
                      ),
                      label: const Text(
                        MonetizationConfig.adsEnabled
                            ? '+1 Can Al (Reklam)'
                            : '+1 Can Al (${MonetizationConfig.extraLifeSeedCost} 🌰)',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFA3B18A),
                        side: const BorderSide(color: Color(0xFF344E41), width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Kapat', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF1F2A24),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF6FAE6A)),
        ),
      );
    }

    final data = SaveService.data;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2A24),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Üst Bar: Tohum Sayacı, Canlar & Ayarlar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0x33000000),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🌰', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 6),
                        Text(
                          '${data.seedCount} Tohum',
                          style: const TextStyle(
                            color: Color(0xFFE8F1D8),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Can Göstergesi (3 Can + 5 dk Geri Sayım)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0x33000000),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.favorite_rounded, color: Color(0xFFE63946), size: 20),
                        const SizedBox(width: 6),
                        Text(
                          '${data.currentLives}/3',
                          style: const TextStyle(
                            color: Color(0xFFE8F1D8),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (data.currentLives < 3) ...[
                          const SizedBox(width: 6),
                          Text(
                            SaveService.getTimeUntilNextLifeString(),
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0x33000000),
                      foregroundColor: const Color(0xFFE8F1D8),
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: _showSettingsDialog,
                    icon: const Icon(Icons.settings_rounded),
                  ),
                ],
              ),

              const Spacer(),

              // Oyun Başlığı ve Doğa Simgesi
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF344E41),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('🏹', style: TextStyle(fontSize: 48)),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Arrow Grove',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: const Color(0xFFE8F1D8),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ok Bahçesi 🌿',
                style: TextStyle(
                  color: Color(0xFFFFD166),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sakin Ok Bulmacası & Bahçe Onarımı',
                style: TextStyle(
                  color: Color(0xFFA3B18A),
                  fontSize: 14,
                ),
              ),

              const Spacer(),

              // Mevcut Seviye Rozeti
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E3D34),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Mevcut Seviye: ${data.currentLevel}',
                  style: const TextStyle(
                    color: Color(0xFFFFD166),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // "Oyna" Butonu
              SizedBox(
                width: double.infinity,
                height: 64,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF588157),
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    if (data.currentLives <= 0) {
                      _showNoLivesDialog();
                      return;
                    }
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LevelScreen(
                          levelNumber: data.currentLevel,
                          initialSeeds: data.seedCount,
                        ),
                      ),
                    );
                    _loadProgress();
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 32),
                      SizedBox(width: 8),
                      Text('Oyna', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // "Bahçe" Butonu (Faz 4)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE8F1D8),
                    side: const BorderSide(color: Color(0xFF588157), width: 1.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const GardenScreen(),
                      ),
                    );
                    _loadProgress();
                  },
                  icon: const Icon(Icons.yard_rounded, size: 24),
                  label: const Text('Bahçeyi Onar 🌿', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 14),

              // "Günlük Seviye" Butonu (Faz 6)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF243328),
                    foregroundColor: const Color(0xFFFFD166),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFF344E41)),
                    ),
                  ),
                  onPressed: () async {
                    if (data.currentLives <= 0) {
                      _showNoLivesDialog();
                      return;
                    }
                    final now = DateTime.now();
                    final dailyLvl = DailyService.dailyLevelNumber(now);
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LevelScreen(
                          levelNumber: dailyLvl,
                          initialSeeds: data.seedCount,
                        ),
                      ),
                    );
                    _loadProgress();
                  },
                  icon: const Icon(Icons.star_rounded, size: 24, color: Color(0xFFFFD166)),
                  label: const Text('Günün Bulmacası ⭐', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
