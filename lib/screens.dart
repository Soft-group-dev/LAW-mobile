import 'package:flutter/material.dart';

import 'design.dart';
import 'legal_data.dart';
import 'tools.dart';
import 'video_meeting.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: darkSystemBars,
      child: Scaffold(
        body: CanvasBackground(
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (index) => setState(() => _page = index),
                    children: const [
                      WelcomeArt(),
                      AboutContent(),
                      AboutContent(mission: true),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(33, 8, 33, 15),
                  child: SizedBox(
                    width: 250,
                    child: GoldButton(
                      label: _page == 1
                          ? 'Biz bilan birga bo‘ling!'
                          : 'Boshlash',
                      icon: Icons.arrow_forward_rounded,
                      onTap: widget.onFinish,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    return IconButton(
                      tooltip: ['Kirish', 'Afzalliklar', 'Maqsad'][index],
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _pages.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                      ),
                      icon: Icon(
                        Icons.circle,
                        size: 9,
                        color: index == _page ? gold : const Color(0xFF637CAF),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeArt extends StatelessWidget {
  const WelcomeArt({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 530,
                minHeight: constraints.maxHeight,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(art('emblem'), width: 204, fit: BoxFit.contain),
                  const SizedBox(height: 12),
                  const Text(
                    'LEGAL AI',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 53,
                      fontWeight: FontWeight.w900,
                      color: gold,
                      letterSpacing: 0.5,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Your Rights. Your Protection.\nYour Future.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0, 0.12, 0.85, 1],
                      ).createShader(bounds),
                      child: Image.asset(
                        art('courthouse'),
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AboutContent extends StatelessWidget {
  const AboutContent({super.key, this.mission = false});
  final bool mission;

  @override
  Widget build(BuildContext context) {
    const benefits = [
      'Huquqiy savollarga tezkor javob',
      'Malakali advokatlarni topish',
      'Hujjatlarni oson tayyorlash',
      'Vaqt va mablag‘ni tejash',
      'Huquqiy bilimlarni oshirish',
    ];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        PageTitle(mission ? 'Bizning maqsadimiz' : 'Nima uchun LEGAL AI?'),
        const SizedBox(height: 23),
        if (mission) ...[
          const Text(
            'Odamlarga o‘z huquqlarini tushunish va huquqiy yordam topishni osonlashtirish.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 19, color: Colors.white, height: 1.4),
          ),
          const SizedBox(height: 26),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(art('mission')),
          ),
          const SizedBox(height: 24),
          const Text(
            'Birgalikda kuchlimiz!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: gold,
              fontFamily: 'serif',
              fontSize: 27,
              fontStyle: FontStyle.italic,
            ),
          ),
        ] else ...[
          for (final benefit in benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: gold,
                    foregroundColor: navy,
                    radius: 16,
                    child: Icon(Icons.check_rounded, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      benefit,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Image.asset(
                art('benefits'),
                width: 146,
                height: 174,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.data});
  final LocalData data;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  void _select(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: IndexedStack(
            index: _tab,
            children: [
              HomeScreen(data: widget.data, onSelect: _select),
              const LawyersScreen(),
              DocumentsScreen(data: widget.data),
              ProfileScreen(data: widget.data),
            ],
          ),
        ),
      ),
    );
    return AnnotatedRegion(
      value: _tab == 3
          ? lightSystemBars
          : darkSystemBars.copyWith(
              systemNavigationBarColor: light,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      child: Scaffold(
        body: _tab == 3
            ? ColoredBox(color: light, child: content)
            : CanvasBackground(child: content),
        bottomNavigationBar: NavigationBar(
          height: 65,
          backgroundColor: const Color(0xFFF6F8FF),
          surfaceTintColor: Colors.transparent,
          indicatorColor: const Color(0xFFDCEAFF),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected) ? blue : muted,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
              fontSize: 12,
            ),
          ),
          selectedIndex: _tab,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: muted),
              selectedIcon: Icon(Icons.home_rounded, color: blue),
              label: 'Asosiy',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded, color: muted),
              selectedIcon: Icon(Icons.people_alt_rounded, color: blue),
              label: 'Advokatlar',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined, color: muted),
              selectedIcon: Icon(Icons.description_rounded, color: blue),
              label: 'Hujjatlar',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, color: muted),
              selectedIcon: Icon(Icons.person_rounded, color: blue),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.data, required this.onSelect});
  final LocalData data;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final extra = ((MediaQuery.sizeOf(context).height - 730) / 8).clamp(
      0.0,
      20.0,
    );
    void chat() => openScreen(context, ChatScreen(data: data));
    void laws() => openScreen(context, const LawsScreen());
    final tiles = <(IconData, String, VoidCallback)>[
      (Icons.smart_toy_rounded, 'AI Yordamchi', chat),
      (Icons.people_alt_rounded, 'Advokat\ntopish', () => onSelect(1)),
      (Icons.menu_book_rounded, 'Qonunlar', laws),
      (
        Icons.description_rounded,
        'Hujjat\ntayyorlash',
        () => openScreen(context, DraftEditor(data: data)),
      ),
      (
        Icons.verified_user_rounded,
        'Shartnoma\ntahlili',
        () => openScreen(context, const ContractScreen()),
      ),
      (
        Icons.grid_view_rounded,
        'Boshqa\nxizmatlar',
        () => openScreen(context, const MoreScreen()),
      ),
    ];
    return ListView(
      padding: EdgeInsets.fromLTRB(17, 6 + extra / 2, 17, 14),
      children: [
        Row(
          children: [
            ClipOval(
              child: Image.asset(
                art('emblem'),
                width: 42,
                height: 37,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'LEGAL AI',
              style: TextStyle(
                color: gold,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Bildirishnomalar',
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white,
                size: 27,
              ),
              onPressed: () => openScreen(
                context,
                const DarkPage(
                  title: 'Bildirishnomalar',
                  child: Center(
                    child: EmptyMessage(
                      'Hozircha yangi bildirishnoma yo‘q.',
                      icon: Icons.notifications_none_rounded,
                      onDark: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6 + extra / 2),
        PageTitle('Assalomu alaykum,\n${data.name}! 👋'),
        SizedBox(height: 17 + extra / 5),
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(gradient: goldGradient),
            child: InkWell(
              onTap: chat,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18 + extra / 2,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Huquqiy yordam\nendi yanada oson!',
                        style: TextStyle(
                          color: navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.16,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: navy,
                      foregroundColor: gold,
                      child: Icon(Icons.arrow_forward_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 11 + extra / 5),
        SearchBox(
          hint: 'Qidiruv...',
          onTap: () => openScreen(context, const LawsScreen(autofocus: true)),
        ),
        SizedBox(height: 11 + extra / 5),
        GridView.count(
          crossAxisCount: 3,
          mainAxisExtent: 98 + extra,
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (icon, title, action) in tiles)
              ServiceTile(
                icon: icon,
                title: title,
                onTap: action,
                compact: true,
              ),
          ],
        ),
        SizedBox(height: 12 + extra / 4),
        IllustratedBanner(
          artwork: 'home_scales',
          title: 'Huquqingizni bilish\n— kuchdir!',
          caption: 'LEGAL AI bilan birga bo‘ling',
          imageFirst: true,
          height: 96 + extra,
          onTap: laws,
        ),
      ],
    );
  }
}

class IllustratedBanner extends StatelessWidget {
  const IllustratedBanner({
    super.key,
    required this.artwork,
    required this.title,
    required this.onTap,
    this.caption,
    this.imageFirst = false,
    this.height = 96,
  });
  final String artwork;
  final String title;
  final String? caption;
  final bool imageFirst;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final picture = SizedBox(
      width: 116,
      height: height,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          begin: imageFirst ? Alignment.centerLeft : Alignment.centerRight,
          end: imageFirst ? Alignment.centerRight : Alignment.centerLeft,
          colors: const [Colors.black, Colors.black, Colors.transparent],
          stops: const [0, 0.79, 1],
        ).createShader(bounds),
        child: Image.asset(art(artwork), fit: BoxFit.cover),
      ),
    );
    final words = Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: imageFirst ? gold : Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.16,
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: 6),
              Text(
                caption!,
                style: const TextStyle(color: Color(0xFFE0EAFF), fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
    return Material(
      color: const Color(0xFF08183A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFF355E9C)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(children: imageFirst ? [picture, words] : [words, picture]),
      ),
    );
  }
}

class LawyersScreen extends StatefulWidget {
  const LawyersScreen({super.key});

  @override
  State<LawyersScreen> createState() => _LawyersScreenState();
}

class _LawyersScreenState extends State<LawyersScreen> {
  String _query = '';
  String? _area;

  @override
  Widget build(BuildContext context) {
    final areas = [null, ...lawyers.map((lawyer) => lawyer.area)];
    final matches = lawyers.where(
      (lawyer) =>
          (_area == null || _area == lawyer.area) &&
          searchable('${lawyer.name} ${lawyer.area}')
              .contains(searchable(_query)),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 15, 17, 17),
      children: [
        const PageTitle('Advokatlar'),
        const SizedBox(height: 17),
        SearchBox(
          hint: 'Advokat qidirish...',
          onChanged: (text) => setState(() => _query = text),
        ),
        const SizedBox(height: 12),
        SilverCard(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final area in areas)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(area ?? 'Barchasi'),
                          selected: _area == area,
                          labelStyle: TextStyle(
                            color: _area == area ? Colors.white : ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          backgroundColor: const Color(0xFFE2EAFF),
                          selectedColor: deepBlue,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _area = area),
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Taqdimotdagi namunaviy profillar',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
              for (final lawyer in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _LawyerCard(lawyer: lawyer),
                ),
              if (matches.isEmpty)
                const EmptyMessage(
                  'Mos advokat topilmadi.',
                  icon: Icons.search_off,
                ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => openLink(context, advocateRegistry),
                  icon: const Icon(Icons.arrow_outward_rounded, size: 17),
                  label: const Text('Rasmiy advokatlar reyestri'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LawyerCard extends StatelessWidget {
  const _LawyerCard({required this.lawyer});
  final Lawyer lawyer;

  @override
  Widget build(BuildContext context) {
    void showLawyer() {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  lawyer.name,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(lawyer.area),
                const SizedBox(height: 12),
                const Text(
                  'Bu taqdimotdagi namunaviy profil. Amaldagi advokatlarni rasmiy reyestr orqali topishingiz mumkin.',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    openScreen(context, ConsultationScreen(lawyer: lawyer));
                  },
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Video uchrashuv'),
                ),
                TextButton(
                  onPressed: () => openLink(sheetContext, advocateRegistry),
                  child: const Text('Rasmiy reyestrni ochish'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SilverCard(
      onTap: showLawyer,
      padding: const EdgeInsets.all(9),
      radius: 16,
      child: Row(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundImage: AssetImage(art(lawyer.avatar)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lawyer.name,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                Text(
                  lawyer.area,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '★ ${lawyer.rating} (${lawyer.reviews})',
                      style: const TextStyle(
                        color: Color(0xFF80531A),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${lawyer.price} so‘m',
                      style: const TextStyle(
                        color: ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: showLawyer,
            tooltip: 'Konsultatsiya tafsilotlari',
            icon: const Icon(Icons.call_rounded, size: 19),
          ),
        ],
      ),
    );
  }
}

class ConsultationScreen extends StatefulWidget {
  const ConsultationScreen({super.key, required this.lawyer});
  final Lawyer lawyer;

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final _room = VideoMeeting.createRoom();
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && success != null) showMessage(context, success);
    } on Exception {
      if (mounted) {
        showMessage(context, 'Amal bajarilmadi. Qayta urinib ko‘ring.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightPage(
      title: 'Video uchrashuv',
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SilverCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.lawyer.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bir xil havola orqali video uchrashuvga qo‘shiling.',
                ),
                const SizedBox(height: 12),
                SelectableText(VideoMeeting.link(_room).toString()),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() => VideoMeeting.open(_room)),
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Video qo‘ng‘iroqqa qo‘shilish'),
                ),
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(
                          () => VideoMeeting.copyLink(_room),
                          success: 'Taklif havolasi nusxalandi.',
                        ),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Havolani nusxalash'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
