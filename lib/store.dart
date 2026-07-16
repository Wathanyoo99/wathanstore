import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// GreenPoint - Profile Screen (interactive version)
// A Flutter re-creation of the provided GreenPoint app profile UI.
// Every element that looks tappable now responds: bottom nav switches tabs,
// the bell opens a notification sheet, achievements & history items open
// detail views, and small elements give tap feedback (ripple + SnackBar).
// Drop this file into your project as lib/main.dart (or import it from
// main.dart) and run.
// ---------------------------------------------------------------------------

void main() => runApp(const GreenPointApp());

class GreenPointApp extends StatelessWidget {
  const GreenPointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WathanStore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'NotoSansThai', // swap for your Thai-supporting font
        scaffoldBackgroundColor: const Color(0xFFFFF7FA),
        useMaterial3: true,
        splashFactory: InkRipple.splashFactory,
      ),
      home: const GreenPointProfileScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Color palette
// ---------------------------------------------------------------------------
class AppColors {
  // Pink / white palette
  static const primaryGreen = Color(0xFFE85D9E); // main accent
  static const lightGreenBg = Color(0xFFFFF0F6);
  static const cardGreenBg = Color(0xFFFDE6EF);
  static const chipGreenBg = Color(0xFFFBDCE9);
  static const streakOrange = Color(0xFFFF8FAB);
  static const goldBadge = Color(0xFFF2A6C6);
  static const bronzeBadge = Color(0xFFE58FB3);
  static const silverBadge = Color(0xFFF6C6DA);
  static const redMinus = Color(0xFFE0447A);
  static const textDark = Color(0xFF3A2430);
  static const textGrey = Color(0xFF9A7C8A);

  // Soft shadow used across cards for a smoother, elevated look
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFFE85D9E).withOpacity(0.08),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Small helper: shows a light, consistent snackbar
// ---------------------------------------------------------------------------
void showGpSnackBar(BuildContext context, String message, {IconData? icon}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 90, left: 16, right: 16),
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

// ---------------------------------------------------------------------------
// Root screen — now stateful so the bottom nav actually switches tabs and
// the notification bell can clear its unread dot.
// ---------------------------------------------------------------------------
class GreenPointProfileScreen extends StatefulWidget {
  const GreenPointProfileScreen({super.key});

  @override
  State<GreenPointProfileScreen> createState() =>
      _GreenPointProfileScreenState();
}

class _GreenPointProfileScreenState extends State<GreenPointProfileScreen> {
  int _selectedNavIndex = 3; // Profile tab selected by default
  bool _hasUnreadNotification = true;

  static const _navLabels = ['Home', 'Partner Store', 'Scan', 'Profile'];
  static const _navIcons = [
    Icons.home_outlined,
    Icons.storefront_outlined,
    Icons.crop_free,
    Icons.person,
  ];

  void _onNavTap(int index) {
    if (index == _selectedNavIndex) return;
    setState(() => _selectedNavIndex = index);
  }

  void _openNotifications() {
    setState(() => _hasUnreadNotification = false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => const _NotificationSheet(),
    );
  }

  Widget _buildTab(int index) {
    switch (index) {
      case 0:
        return _HomeTab(
          key: const ValueKey('home'),
          hasUnread: _hasUnreadNotification,
          onBellTap: _openNotifications,
          onNavigate: _onNavTap,
        );
      case 1:
        return _PartnerStoreTab(
          key: const ValueKey('partner'),
          hasUnread: _hasUnreadNotification,
          onBellTap: _openNotifications,
        );
      case 2:
        return _ScanTab(key: const ValueKey('scan'), onNavigate: _onNavTap);
      default:
        return _ProfileTab(
          key: const ValueKey('profile'),
          hasUnread: _hasUnreadNotification,
          onBellTap: _openNotifications,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.02),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _buildTab(_selectedNavIndex),
              ),
            ),
            _BottomNavBar(selectedIndex: _selectedNavIndex, onTap: _onNavTap),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile tab — wraps the original profile content so it can be swapped
// in/out through AnimatedSwitcher just like the other tabs.
// ---------------------------------------------------------------------------
class _ProfileTab extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onBellTap;
  const _ProfileTab({
    super.key,
    required this.hasUnread,
    required this.onBellTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _TopBar(hasUnread: hasUnread, onBellTap: onBellTap),
          const SizedBox(height: 16),
          const _ProfileCard(),
          const SizedBox(height: 16),
          const _MascotMessage(),
          const SizedBox(height: 16),
          const _StreakCard(),
          const SizedBox(height: 20),
          const _AchievementsSection(),
          const SizedBox(height: 20),
          const _HistorySection(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Placeholder shown when a non-Profile tab is tapped (demo purposes)
// ---------------------------------------------------------------------------
class _PlaceholderTab extends StatelessWidget {
  final String label;
  final IconData icon;
  const _PlaceholderTab({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.cardGreenBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 38, color: AppColors.primaryGreen),
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'หน้านี้กำลังจะมาเร็วๆ นี้',
            style: TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notification bottom sheet content
// ---------------------------------------------------------------------------
class _NotificationSheet extends StatelessWidget {
  const _NotificationSheet();

  @override
  Widget build(BuildContext context) {
    final notifications = [
      ('คุณได้รับ 10 XP', 'จากการสแกน QR ที่ Cha-ji Coffee', Icons.eco),
      (
        'ใกล้เลื่อนระดับแล้ว!',
        'อีก 150 XP เพื่อเป็น Level 6',
        Icons.trending_up,
      ),
      (
        'สิทธิพิเศษใหม่',
        'แลกกระบอกน้ำตราหมีได้แล้ววันนี้',
        Icons.card_giftcard,
      ),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0D5E2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'การแจ้งเตือน',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            ...notifications.map(
              (n) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.cardGreenBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        n.$3,
                        color: AppColors.primaryGreen,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.$1,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            n.$2,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar: logo + title + notification bell (tappable)
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onBellTap;
  const _TopBar({required this.hasUnread, required this.onBellTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: AppColors.primaryGreen,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.eco, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        const Text(
          'WathanStore',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryGreen,
          ),
        ),
        const Spacer(),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onBellTap,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    size: 28,
                    color: AppColors.textDark,
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.redMinus,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Profile card: avatar (tappable), name, level chip (tappable), XP bar
// ---------------------------------------------------------------------------
class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  void _showLevelInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Level 5 — Eco Enthusiast'),
        content: const Text(
          'คุณมี 350 XP จาก 500 XP สะสมอีก 150 XP เพื่อเลื่อนเป็น Level 6 '
          'และปลดล็อกสิทธิพิเศษใหม่!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('เข้าใจแล้ว'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const currentXp = 350;
    const nextLevelXp = 500;
    final progress = currentXp / nextLevelXp;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF3F8), Color(0xFFFFE6F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFF6C6DA),
                child: Icon(Icons.person, size: 46, color: Colors.white),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: Colors.black26,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => showGpSnackBar(
                      context,
                      'เปิดตัวเลือกเปลี่ยนรูปโปรไฟล์',
                      icon: Icons.camera_alt_outlined,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        size: 16,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Wathan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.chipGreenBg,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _showLevelInfo(context),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.eco,
                                size: 12,
                                color: AppColors.primaryGreen,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Level 5',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'รักษ์โลกในแบบของเรา 🌱',
                  style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: const [
                    Text(
                      '350 XP',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '/ 500 XP',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF3D9E4),
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'อีก 150 XP เพื่อเลื่อนเป็น Level 6',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mascot speech bubble (tappable — shows an encouragement message)
// ---------------------------------------------------------------------------
class _MascotMessage extends StatelessWidget {
  const _MascotMessage();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => showGpSnackBar(
          context,
          'สู้ๆ นะ! อีกนิดเดียวก็ถึง Level 6 แล้ว 🌱',
          icon: Icons.eco,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFDE6EF), Color(0xFFFCEFF5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: AppColors.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.recycling,
                  color: AppColors.primaryGreen,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'ยอดเยี่ยมมาก! คุณกำลังช่วยโลก\nไปพร้อมกับสร้างสิ่งดีๆ ให้ตัวเอง',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                    height: 1.4,
                  ),
                ),
              ),
              const Icon(
                Icons.eco_outlined,
                color: AppColors.primaryGreen,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Streak card with 7-day tracker (each day is tappable)
// ---------------------------------------------------------------------------
class _StreakCard extends StatelessWidget {
  const _StreakCard();

  static const days = ['จ.', 'อ.', 'พ.', 'พฤ.', 'ศ.', 'ส.', 'อา.'];
  static const completed = [true, true, true, true, true, true, false];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.streakOrange.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_fire_department,
                  color: AppColors.streakOrange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ใช้แอปต่อเนื่อง',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                  Text(
                    '12 วัน',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'เก่งมาก! รักษ์โลกอย่างต่อเนื่อง',
            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(days.length, (i) {
              final done = completed[i];
              return Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => showGpSnackBar(
                    context,
                    done
                        ? 'วัน${days[i]} — เช็คอินแล้ว ✅'
                        : 'วัน${days[i]} — ยังไม่ได้เช็คอิน',
                    icon: done ? Icons.check_circle : Icons.circle_outlined,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Column(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: done
                                ? AppColors.primaryGreen
                                : const Color(0xFFE9ECEA),
                            shape: BoxShape.circle,
                          ),
                          child: done
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 16,
                                )
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          days[i],
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Achievements section (badges + "ดูทั้งหมด" are tappable)
// ---------------------------------------------------------------------------
class _Achievement {
  final String label;
  final IconData icon;
  final Color color;
  final bool locked;
  final String description;
  const _Achievement(
    this.label,
    this.icon,
    this.color,
    this.description, {
    this.locked = false,
  });
}

class _AchievementsSection extends StatelessWidget {
  const _AchievementsSection();

  static const achievements = [
    _Achievement(
      'Eco Starter',
      Icons.eco,
      AppColors.bronzeBadge,
      'สแกน QR code ครั้งแรกสำเร็จ ยินดีด้วย!',
    ),
    _Achievement(
      'Green Shopper',
      Icons.shopping_bag,
      AppColors.bronzeBadge,
      'ซื้อสินค้าที่ร้านพาร์ทเนอร์ครบ 5 ครั้ง',
    ),
    _Achievement(
      'Eco Explorer',
      Icons.location_on,
      AppColors.silverBadge,
      'เยี่ยมชมร้านพาร์ทเนอร์ครบ 10 ร้าน',
    ),
    _Achievement(
      'No Plastic',
      Icons.card_giftcard,
      AppColors.goldBadge,
      'ปฏิเสธถุงพลาสติกครบ 20 ครั้ง',
    ),
    _Achievement(
      'Eco Hero',
      Icons.lock,
      Colors.grey,
      'สะสม XP ให้ถึง 1,000 เพื่อปลดล็อกรางวัลนี้',
      locked: true,
    ),
  ];

  void _showAllAchievements(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Achievements ทั้งหมด',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              ...achievements.map(
                (a) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: a.locked
                        ? const Color(0xFFF5EBF0)
                        : a.color,
                    child: Icon(
                      a.icon,
                      color: a.locked ? Colors.grey.shade500 : Colors.white,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    a.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: Text(
                    a.description,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAchievementDetail(BuildContext context, _Achievement a) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: a.locked ? const Color(0xFFF5EBF0) : a.color,
              child: Icon(
                a.icon,
                color: a.locked ? Colors.grey.shade500 : Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(a.label)),
          ],
        ),
        content: Text(a.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Achievements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showAllAchievements(context),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'ดูทั้งหมด >',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: achievements.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) {
              final a = achievements[i];
              return InkWell(
                borderRadius: BorderRadius.circular(32),
                onTap: () => _showAchievementDetail(context, a),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: a.locked
                            ? null
                            : LinearGradient(
                                colors: [a.color.withOpacity(0.85), a.color],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        color: a.locked ? const Color(0xFFF5EBF0) : null,
                        boxShadow: a.locked
                            ? null
                            : [
                                BoxShadow(
                                  color: a.color.withOpacity(0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Icon(
                        a.icon,
                        color: a.locked ? Colors.grey.shade500 : Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      a.label,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Transaction history section (rows + "ดูทั้งหมด" are tappable)
// ---------------------------------------------------------------------------
class _HistoryItem {
  final String title;
  final String date;
  final String place;
  final String xp;
  final bool isPositive;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  const _HistoryItem({
    required this.title,
    required this.date,
    required this.place,
    required this.xp,
    required this.isPositive,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });
}

class _HistorySection extends StatelessWidget {
  const _HistorySection();

  static const items = [
    _HistoryItem(
      title: 'สแกน QR code ที่ร้านกระเจี๊ยบ',
      date: '02/09/2568 • 14:32',
      place: 'Cha-ji Coffee',
      xp: '+10 XP',
      isPositive: true,
      icon: Icons.qr_code_scanner,
      iconBg: AppColors.cardGreenBg,
      iconColor: AppColors.primaryGreen,
    ),
    _HistoryItem(
      title: 'สแกน QR code ที่ร้านลูกชิ้นอ้วน',
      date: '01/09/2568 • 10:18',
      place: 'ร้านลูกชิ้นอ้วน',
      xp: '+5 XP',
      isPositive: true,
      icon: Icons.qr_code_scanner,
      iconBg: AppColors.cardGreenBg,
      iconColor: AppColors.primaryGreen,
    ),
    _HistoryItem(
      title: 'แลกกระบอกน้ำตราหมี',
      date: '03/08/2568 • 17:45',
      place: 'WathanStore Shop',
      xp: '-50 XP',
      isPositive: false,
      icon: Icons.card_giftcard,
      iconBg: Color(0xFFFBE3E1),
      iconColor: AppColors.redMinus,
    ),
    _HistoryItem(
      title: 'โบนัสกิจกรรม แต้ม x2',
      date: '28/07/2568 • 09:20',
      place: 'งาน Green Life',
      xp: '+20 XP',
      isPositive: true,
      icon: Icons.star,
      iconBg: AppColors.cardGreenBg,
      iconColor: AppColors.primaryGreen,
    ),
  ];

  void _showAllHistory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ประวัติการทำรายการทั้งหมด',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 20),
                  itemBuilder: (context, i) => _historyTile(context, items[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showItemDetail(BuildContext context, _HistoryItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: item.iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: item.iconColor, size: 26),
              ),
              const SizedBox(height: 14),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${item.date} • ${item.place}',
                style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'คะแนนที่ได้รับ',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                  Text(
                    item.xp,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: item.isPositive
                          ? AppColors.primaryGreen
                          : AppColors.redMinus,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyTile(BuildContext context, _HistoryItem item) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _showItemDetail(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: item.iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item.icon, color: item.iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.date} • ${item.place}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              item.xp,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: item.isPositive
                    ? AppColors.primaryGreen
                    : AppColors.redMinus,
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textGrey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'ประวัติการทำรายการ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showAllHistory(context),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'ดูทั้งหมด >',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            children: List.generate(items.length, (i) {
              final item = items[i];
              return Column(
                children: [
                  _historyTile(context, item),
                  if (i != items.length - 1)
                    const Divider(height: 1, color: Color(0xFFF5E4EC)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Home tab: greeting, quick stats, promo carousel, quick actions, and
// previews of nearby stores + recent activity (everything tappable).
// ---------------------------------------------------------------------------
class _HomeTab extends StatefulWidget {
  final bool hasUnread;
  final VoidCallback onBellTap;
  final ValueChanged<int> onNavigate;
  const _HomeTab({
    super.key,
    required this.hasUnread,
    required this.onBellTap,
    required this.onNavigate,
  });

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final _bannerController = PageController();
  int _bannerIndex = 0;

  static const _banners = [
    (
      'ท้าทายประจำสัปดาห์',
      'สแกน QR ครบ 5 ร้าน รับ 50 XP พิเศษ',
      Icons.emoji_events,
    ),
    (
      'ลดพลาสติกกับเรา',
      'พกถุงผ้ามาเองที่ร้านพาร์ทเนอร์ รับแต้มเพิ่ม',
      Icons.shopping_bag,
    ),
    ('เพื่อนชวนเพื่อน', 'แนะนำเพื่อนใหม่ รับคนละ 100 XP', Icons.group_add),
  ];

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _TopBar(hasUnread: widget.hasUnread, onBellTap: widget.onBellTap),
          const SizedBox(height: 18),

          // Greeting
          const Text(
            'สวัสดี, Wathan 👋',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'วันนี้อากาศดี ไปช่วยโลกด้วยกันเถอะ',
            style: TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 16),

          // Quick stats card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF3F8), Color(0xFFFFE6F0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.softShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _statBlock(
                    'Level',
                    '5',
                    Icons.eco,
                    onTap: () => widget.onNavigate(3),
                  ),
                ),
                Container(width: 1, height: 36, color: const Color(0xFFF0D5E2)),
                Expanded(
                  child: _statBlock(
                    'XP สะสม',
                    '350',
                    Icons.bolt,
                    onTap: () => widget.onNavigate(3),
                  ),
                ),
                Container(width: 1, height: 36, color: const Color(0xFFF0D5E2)),
                Expanded(
                  child: _statBlock(
                    'สตรีค',
                    '12 วัน',
                    Icons.local_fire_department,
                    onTap: () => widget.onNavigate(3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Promo carousel
          SizedBox(
            height: 118,
            child: PageView.builder(
              controller: _bannerController,
              itemCount: _banners.length,
              onPageChanged: (i) => setState(() => _bannerIndex = i),
              itemBuilder: (context, i) {
                final (title, subtitle, icon) = _banners[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => showGpSnackBar(context, title, icon: icon),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryGreen,
                            AppColors.primaryGreen.withOpacity(0.75),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.22),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: Colors.white, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                _banners.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _bannerIndex == i ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _bannerIndex == i
                        ? AppColors.primaryGreen
                        : const Color(0xFFF0D5E2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Quick actions
          const Text(
            'บริการด่วน',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _quickAction(
                  'สแกน QR',
                  Icons.qr_code_scanner,
                  () => widget.onNavigate(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _quickAction(
                  'ร้านพาร์ทเนอร์',
                  Icons.storefront_outlined,
                  () => widget.onNavigate(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _quickAction(
                  'แลกรางวัล',
                  Icons.card_giftcard,
                  () => showGpSnackBar(
                    context,
                    'ระบบแลกรางวัลกำลังพัฒนา เร็วๆ นี้!',
                    icon: Icons.card_giftcard,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Nearby stores preview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ร้านใกล้คุณ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => widget.onNavigate(1),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    'ดูทั้งหมด >',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _PartnerStoreTabState._stores.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final s = _PartnerStoreTabState._stores[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => widget.onNavigate(1),
                  child: Container(
                    width: 148,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: s.iconBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            s.icon,
                            color: s.locked
                                ? Colors.grey.shade600
                                : Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '★ ${s.rating}  •  ${s.distanceKm} km',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Recent activity preview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'กิจกรรมล่าสุด',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => widget.onNavigate(3),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Text(
                    'ดูทั้งหมด >',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppColors.softShadow,
            ),
            child: Column(
              children: List.generate(2, (i) {
                final item = _HistorySection.items[i];
                return Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => widget.onNavigate(3),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: item.iconBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.icon,
                                color: item.iconColor,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                            Text(
                              item.xp,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: item.isPositive
                                    ? AppColors.primaryGreen
                                    : AppColors.redMinus,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (i == 0)
                      const Divider(height: 1, color: Color(0xFFF5E4EC)),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _statBlock(
    String label,
    String value,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.cardGreenBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryGreen, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Partner Store tab: search, category filter, list/map toggle, featured
// store, and the list of participating stores. Everything tappable.
// ---------------------------------------------------------------------------
class _PartnerStore {
  final String name;
  final bool verified;
  final double rating;
  final int? reviewCount; // null → featured card style ("11 ✓")
  final int? rank; // shown instead of reviewCount for the featured store
  final String category;
  final double distanceKm;
  final int points;
  final int fromItems;
  final List<String> tags;
  final bool locked;
  final IconData icon;
  final Color iconBg;

  const _PartnerStore({
    required this.name,
    required this.verified,
    required this.rating,
    this.reviewCount,
    this.rank,
    required this.category,
    required this.distanceKm,
    required this.points,
    required this.fromItems,
    required this.tags,
    required this.icon,
    required this.iconBg,
    this.locked = false,
  });
}

class _PartnerStoreTab extends StatefulWidget {
  final bool hasUnread;
  final VoidCallback onBellTap;
  const _PartnerStoreTab({
    super.key,
    required this.hasUnread,
    required this.onBellTap,
  });

  @override
  State<_PartnerStoreTab> createState() => _PartnerStoreTabState();
}

class _PartnerStoreTabState extends State<_PartnerStoreTab> {
  int _selectedCategory = 0;
  bool _showMap = false;
  bool _featuredFavorited = false;
  String _sortLabel = 'ใกล้สุด';

  static const _categories = [
    ('ทั้งหมด', Icons.grid_view_rounded),
    ('คาเฟ่', Icons.local_cafe_outlined),
    ('ร้านอาหาร', Icons.restaurant_outlined),
    ('ช้อปปิ้ง', Icons.shopping_bag_outlined),
    ('อื่นๆ', Icons.more_horiz),
  ];

  static const _featured = _PartnerStore(
    name: 'ร้านคาเฟ่พิเศษ',
    verified: true,
    rating: 4.8,
    rank: 11,
    category: 'คาเฟ่',
    distanceKm: 116.4,
    points: 0,
    fromItems: 8,
    tags: [],
    icon: Icons.local_cafe,
    iconBg: Color(0xFFF6C6DA),
  );

  static const _stores = [
    _PartnerStore(
      name: 'G1',
      verified: true,
      rating: 4.3,
      reviewCount: 99,
      category: 'คาเฟ่',
      distanceKm: 116.5,
      points: 0,
      fromItems: 0,
      tags: ['รักษ์โลก', 'Eco-Friendly', 'แก้วพกพา'],
      icon: Icons.local_florist,
      iconBg: Color(0xFFFFE082),
    ),
    _PartnerStore(
      name: 'Light up cafe x Nimman',
      verified: true,
      rating: 4.2,
      reviewCount: 22,
      category: 'คาเฟ่',
      distanceKm: 115.5,
      points: 0,
      fromItems: 0,
      tags: ['รักษ์โลก', 'Eco-Friendly', 'ไม่ใช้หลอด'],
      icon: Icons.lock,
      iconBg: Color(0xFFE3E3E3),
      locked: true,
    ),
    _PartnerStore(
      name: 'Cha-ji Coffee',
      verified: true,
      rating: 4.6,
      reviewCount: 58,
      category: 'คาเฟ่',
      distanceKm: 2.1,
      points: 10,
      fromItems: 3,
      tags: ['รักษ์โลก', 'ลดพลาสติก'],
      icon: Icons.coffee,
      iconBg: Color(0xFFE58FB3),
    ),
  ];

  void _showStoreDetail(_PartnerStore s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: s.iconBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      s.icon,
                      color: s.locked ? Colors.grey.shade600 : Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                s.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (s.verified) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified,
                                color: AppColors.primaryGreen,
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '★ ${s.rating}  •  ${s.category}  •  ${s.distanceKm} km',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (s.tags.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: s.tags.map((t) => _tagChip(t)).toList(),
                ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardGreenBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'แต้มสะสมจากร้านนี้',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                    Text(
                      '${s.points} GP จาก ${s.fromItems} รายการ',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.chipGreenBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }

  void _pickSort() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['ใกล้สุด', 'คะแนนสูงสุด', 'แต้มมากสุด']
              .map(
                (label) => ListTile(
                  title: Text(label),
                  trailing: _sortLabel == label
                      ? const Icon(Icons.check, color: AppColors.primaryGreen)
                      : null,
                  onTap: () {
                    setState(() => _sortLabel = label);
                    Navigator.pop(context);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _TopBar(hasUnread: widget.hasUnread, onBellTap: widget.onBellTap),
          const SizedBox(height: 16),

          // Search bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7EDF2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.textGrey, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onSubmitted: (v) => showGpSnackBar(
                      context,
                      v.isEmpty ? 'ค้นหาร้านค้า' : 'ค้นหา "$v"',
                      icon: Icons.search,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'ค้นหาร้านค้า, ประเภท, สถานที่...',
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textGrey,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => showGpSnackBar(
                    context,
                    'เปิดตัวกรองการค้นหา',
                    icon: Icons.tune,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.tune,
                      color: AppColors.textGrey,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Category chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final selected = _selectedCategory == i;
                final (label, icon) = _categories[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedCategory = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryGreen : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryGreen
                            : const Color(0xFFF0D5E2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 16,
                          color: selected ? Colors.white : AppColors.textGrey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // List / Map toggle
          Row(
            children: [
              _listMapTab('รายชื่อร้าน', !_showMap, () {
                setState(() => _showMap = false);
              }),
              const SizedBox(width: 28),
              _listMapTab('แผนที่', _showMap, () {
                setState(() => _showMap = true);
                showGpSnackBar(
                  context,
                  'แสดงร้านค้าบนแผนที่',
                  icon: Icons.map_outlined,
                );
              }),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFF5E4EC)),

          if (_showMap)
            Container(
              height: 220,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.cardGreenBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 36,
                    color: AppColors.primaryGreen,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'มุมมองแผนที่ (ตัวอย่าง)',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                ],
              ),
            )
          else ...[
            // Featured store card
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => _showStoreDetail(_featured),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardGreenBg,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.eco,
                            size: 12,
                            color: AppColors.primaryGreen,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'ร้านที่คุณสนับสนุนมากที่สุด',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${_featured.rank}',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.verified,
                                    color: AppColors.primaryGreen,
                                    size: 18,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '★ ${_featured.rating}  |  ${_featured.category}  |  ${_featured.distanceKm} km',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textGrey,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'แต้มสะสมจากร้านนี้',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                        Text(
                                          '${_featured.points} GP จาก ${_featured.fromItems} รายการ',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: AppColors.textGrey,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Stack(
                          children: [
                            Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                color: _featured.iconBg,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                _featured.icon,
                                color: Colors.white,
                                size: 34,
                              ),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => setState(
                                  () =>
                                      _featuredFavorited = !_featuredFavorited,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _featuredFavorited
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    size: 16,
                                    color: AppColors.redMinus,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showStoreDetail(_featured),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'ดูรายละเอียด',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Section header + sort
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.groups_outlined,
                        size: 18,
                        color: AppColors.primaryGreen,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'ร้านค้าที่ร่วมโครงการ WathanStore',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreen,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _pickSort,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'เรียงตาม: $_sortLabel',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 16,
                          color: AppColors.textGrey,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ..._stores.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _showStoreDetail(s),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: s.iconBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                s.icon,
                                color: s.locked
                                    ? Colors.grey.shade600
                                    : Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          s.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textDark,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (s.verified) ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified,
                                          color: AppColors.primaryGreen,
                                          size: 15,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '★ ${s.rating} (${s.reviewCount} รีวิว)  |  ${s.category}  |  ${s.distanceKm} km',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'แต้มจากร้านนี้',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                                Text(
                                  '${s.points} GP',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (s.tags.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: s.tags.map((t) => _tagChip(t)).toList(),
                          ),
                        ],
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _showStoreDetail(s),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryGreen,
                              side: const BorderSide(
                                color: AppColors.primaryGreen,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'ดูรายละเอียด',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _listMapTab(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.primaryGreen : AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 40,
            height: 2.5,
            color: active ? AppColors.primaryGreen : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Scan tab: animated QR viewfinder + simulated scan flow. Everything
// tappable (flash toggle, gallery, camera switch, manual entry, scan button).
// ---------------------------------------------------------------------------
class _ScanTab extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const _ScanTab({super.key, required this.onNavigate});

  @override
  State<_ScanTab> createState() => _ScanTabState();
}

class _ScanTabState extends State<_ScanTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanAnim;
  bool _flashOn = false;
  bool _scanning = false;
  bool _manualEntry = false;
  final _manualController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scanAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanAnim.dispose();
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _simulateScan() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() => _scanning = false);
    _showSuccess();
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.cardGreenBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppColors.primaryGreen,
                size: 36,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'สแกนสำเร็จ!',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'คุณได้รับ +10 XP จาก Cha-ji Coffee',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('สแกนต่อ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              widget.onNavigate(3);
            },
            child: const Text('ดูโปรไฟล์'),
          ),
        ],
      ),
    );
  }

  Widget _controlButton(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return Column(
      children: [
        Material(
          color: active ? AppColors.primaryGreen : const Color(0xFFF7EDF2),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(
                icon,
                size: 22,
                color: active ? Colors.white : AppColors.textDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'สแกน QR Code',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'สแกนที่ร้านค้าพาร์ทเนอร์เพื่อรับแต้มสะสม',
            style: TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 20),

          // Viewfinder
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: const Color(0xFF2A1B24)),
                  // corner brackets
                  ..._corners(),
                  // scanning line
                  AnimatedBuilder(
                    animation: _scanAnim,
                    builder: (context, child) => Align(
                      alignment: Alignment(0, -1 + 2 * _scanAnim.value),
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 36),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryGreen.withOpacity(0),
                              AppColors.primaryGreen,
                              AppColors.primaryGreen.withOpacity(0),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGreen.withOpacity(0.7),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_scanning)
                    Container(
                      color: Colors.black.withOpacity(0.35),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Text(
                      _scanning ? 'กำลังสแกน...' : 'จัดกรอบ QR ให้อยู่ในเฟรม',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Controls row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _controlButton(
                _flashOn ? Icons.flash_on : Icons.flash_off,
                'แฟลช',
                _flashOn,
                () {
                  setState(() => _flashOn = !_flashOn);
                  showGpSnackBar(
                    context,
                    _flashOn ? 'เปิดแฟลชแล้ว' : 'ปิดแฟลชแล้ว',
                    icon: _flashOn ? Icons.flash_on : Icons.flash_off,
                  );
                },
              ),
              _controlButton(
                Icons.photo_library_outlined,
                'อัลบั้ม',
                false,
                () => showGpSnackBar(
                  context,
                  'เลือกรูป QR จากอัลบั้ม',
                  icon: Icons.photo_library_outlined,
                ),
              ),
              _controlButton(
                Icons.cameraswitch_outlined,
                'สลับกล้อง',
                false,
                () => showGpSnackBar(
                  context,
                  'สลับกล้องหน้า/หลัง',
                  icon: Icons.cameraswitch_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _simulateScan,
              icon: Icon(
                _scanning ? Icons.hourglass_top : Icons.qr_code_scanner,
              ),
              label: Text(_scanning ? 'กำลังสแกน...' : 'จำลองการสแกน'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Center(
            child: TextButton(
              onPressed: () => setState(() => _manualEntry = !_manualEntry),
              child: Text(
                _manualEntry ? 'ซ่อนช่องกรอกโค้ด' : 'กรอกโค้ดด้วยตนเอง',
                style: const TextStyle(color: AppColors.primaryGreen),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _manualEntry
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _manualController,
                      decoration: InputDecoration(
                        hintText: 'กรอกโค้ดร้านค้า',
                        filled: true,
                        fillColor: const Color(0xFFF7EDF2),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      showGpSnackBar(
                        context,
                        _manualController.text.isEmpty
                            ? 'กรุณากรอกโค้ด'
                            : 'ยืนยันโค้ด "${_manualController.text}"',
                        icon: Icons.check,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: const Text('ยืนยัน'),
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  List<Widget> _corners() {
    const size = 28.0;
    const thickness = 4.0;
    const inset = 18.0;
    Widget corner({required bool top, required bool left}) {
      return Positioned(
        top: top ? inset : null,
        bottom: top ? null : inset,
        left: left ? inset : null,
        right: left ? null : inset,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Positioned(
                top: top ? 0 : null,
                bottom: top ? null : 0,
                left: left ? 0 : null,
                right: left ? null : 0,
                child: Container(
                  width: size,
                  height: thickness,
                  color: AppColors.primaryGreen,
                ),
              ),
              Positioned(
                top: top ? 0 : null,
                bottom: top ? null : 0,
                left: left ? 0 : null,
                right: left ? null : 0,
                child: Container(
                  width: thickness,
                  height: size,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return [
      corner(top: true, left: true),
      corner(top: true, left: false),
      corner(top: false, left: true),
      corner(top: false, left: false),
    ];
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation bar (tappable, highlights the active tab)
// ---------------------------------------------------------------------------
class _BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({required this.selectedIndex, required this.onTap});

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.storefront_outlined, 'Partner Store'),
    (Icons.crop_free, 'Scan'),
    (Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE85D9E).withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (i) {
          final (icon, label) = _items[i];
          return _NavItem(
            icon: icon,
            label: label,
            active: selectedIndex == i,
            onTap: () => onTap(i),
          );
        }),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primaryGreen : AppColors.textGrey;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (active)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  width: 20,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
