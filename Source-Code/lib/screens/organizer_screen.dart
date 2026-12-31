import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/stay.dart';

const _forest = Color(0xFF315C4C);
const _ink = Color(0xFF24332F);
const _muted = Color(0xFF78817A);
const _paper = Color(0xFFF7F6F1);
const _terracotta = Color(0xFFB9684F);

class OrganizerScreen extends StatefulWidget {
  const OrganizerScreen({super.key});

  @override
  State<OrganizerScreen> createState() => _OrganizerScreenState();
}

class _OrganizerScreenState extends State<OrganizerScreen> {
  static const _storageKey = 'staywise.stays';

  List<Stay> _stays = [];
  int _tab = 0;
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    unawaited(_loadStays());
  }

  Future<void> _loadStays() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final stored = preferences.getStringList(_storageKey);
      final stays = stored == null
          ? _sampleStays()
          : stored
              .map((item) =>
                  Stay.fromJson(jsonDecode(item) as Map<String, dynamic>))
              .toList();
      if (stored == null) {
        final saved = await preferences.setStringList(
          _storageKey,
          stays.map((stay) => jsonEncode(stay.toJson())).toList(),
        );
        if (!saved) throw StateError('Could not initialize local stay storage.');
      }
      if (!mounted) return;
      setState(() {
        _stays = stays;
        _loading = false;
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Your saved stays could not be read.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Stays are unavailable right now. $error';
      });
    }
  }

  List<Stay> _sampleStays() {
    final today = DateTime.now();
    DateTime day(int offset) =>
        DateTime(today.year, today.month, today.day + offset);
    return [
      Stay(
        id: 'sample-kyoto',
        hotel: 'The Ritz-Carlton, Kyoto',
        city: 'Kyoto, Japan',
        checkIn: day(18),
        checkOut: day(22),
        confirmation: 'RC-4829106',
        room: 'Garden view · King',
        guests: 2,
        note: 'Ask for a quiet room overlooking the garden.',
        artwork: 0,
      ),
      Stay(
        id: 'sample-copenhagen',
        hotel: 'Hotel Sanders',
        city: 'Copenhagen, Denmark',
        checkIn: day(42),
        checkOut: day(45),
        confirmation: 'HS-138247',
        room: 'Deluxe suite',
        guests: 2,
        note: '',
        artwork: 1,
      ),
      Stay(
        id: 'sample-lisbon',
        hotel: 'Memmo Alfama',
        city: 'Lisbon, Portugal',
        checkIn: day(-65),
        checkOut: day(-61),
        confirmation: 'MA-740391',
        room: 'Terrace room',
        guests: 2,
        note: '',
        artwork: 2,
      ),
    ];
  }

  Future<void> _saveStays(List<Stay> stays) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setStringList(
      _storageKey,
      stays.map((stay) => jsonEncode(stay.toJson())).toList(),
    );
    if (!saved) throw StateError('Local storage rejected the save.');
    if (mounted) setState(() => _stays = stays);
  }

  Future<void> _addStay() async {
    final stay = await showDialog<Stay>(
      context: context,
      builder: (context) => const _StayEditorDialog(),
    );
    if (stay == null || !mounted) return;
    try {
      await _saveStays([stay, ..._stays]);
      if (mounted) _showMessage('Stay added to your collection.');
    } catch (error) {
      if (mounted) _showMessage('Could not save your stay. $error');
    }
  }

  Future<void> _removeStay(Stay stay) async {
    final stays = _stays.where((item) => item.id != stay.id).toList();
    try {
      await _saveStays(stays);
      if (mounted) _showMessage('Stay removed.');
    } catch (error) {
      if (mounted) _showMessage('Could not remove this stay. $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<Stay> get _upcoming =>
      _stays.where((stay) => stay.isUpcoming).toList()
        ..sort((a, b) => a.checkIn.compareTo(b.checkIn));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
                ? _LoadError(message: _loadError!, onRetry: _loadStays)
                : IndexedStack(
                    index: _tab,
                    children: [
                      _OverviewPage(
                        upcoming: _upcoming,
                        allStays: _stays,
                        onAdd: _addStay,
                        onSeeAll: () => setState(() => _tab = 1),
                        onRemove: _removeStay,
                      ),
                      _AllStaysPage(
                        stays: _stays,
                        onAdd: _addStay,
                        onRemove: _removeStay,
                      ),
                    ],
                  ),
      ),
      floatingActionButton: _loading || _loadError != null || _tab != 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _addStay,
              backgroundColor: _forest,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Add a stay'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage_rounded),
            label: 'My stays',
          ),
        ],
      ),
    );
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({
    required this.upcoming,
    required this.allStays,
    required this.onAdd,
    required this.onSeeAll,
    required this.onRemove,
  });

  final List<Stay> upcoming;
  final List<Stay> allStays;
  final VoidCallback onAdd;
  final VoidCallback onSeeAll;
  final ValueChanged<Stay> onRemove;

  @override
  Widget build(BuildContext context) {
    final featured = upcoming.isEmpty ? null : upcoming.first;
    final completed = allStays.where((stay) => !stay.isUpcoming).length;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STAYWISE  /  YOUR TRAVEL JOURNAL',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: _forest,
                                letterSpacing: 1.4,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Make room for\\na little getaway.',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.12,
                                letterSpacing: -0.8,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    radius: 23,
                    backgroundColor: Color(0xFFE7E6DB),
                    foregroundColor: _forest,
                    child: Text('M', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _TripSummary(upcoming: upcoming.length, completed: completed),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Next up',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  TextButton(
                    onPressed: onSeeAll,
                    child: const Text('All stays  →'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (featured == null)
                _EmptyUpcoming(onAdd: onAdd)
              else ...[
                _FeaturedStayCard(stay: featured, onRemove: onRemove),
                if (upcoming.length > 1) ...[
                  const SizedBox(height: 24),
                  Text(
                    'ON THE HORIZON',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _muted,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ...upcoming.skip(1).take(2).map(
                        (stay) => _CompactStayTile(
                          stay: stay,
                          onRemove: onRemove,
                        ),
                      ),
                ],
              ],
              const SizedBox(height: 18),
              _TravelNoteCard(onAdd: onAdd),
            ]),
          ),
        ),
      ],
    );
  }
}

class _TripSummary extends StatelessWidget {
  const _TripSummary({required this.upcoming, required this.completed});

  final int upcoming;
  final int completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEEEE7)),
      ),
      child: Row(
        children: [
          _SummaryItem(
            icon: Icons.flight_takeoff_rounded,
            value: '$upcoming',
            label: 'UPCOMING',
          ),
          const _SummaryDivider(),
          _SummaryItem(
            icon: Icons.bookmark_added_outlined,
            value: '$completed',
            label: 'MEMORIES',
          ),
          const _SummaryDivider(),
          _SummaryItem(
            icon: Icons.hotel_outlined,
            value: '${upcoming.length + completed}',
            label: 'TOTAL STAYS',
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Icon(icon, size: 19, color: _forest),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 9,
                letterSpacing: 0.7,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 42,
        color: const Color(0xFFEAECE7),
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );
}

class _FeaturedStayCard extends StatelessWidget {
  const _FeaturedStayCard({required this.stay, required this.onRemove});

  final Stay stay;
  final ValueChanged<Stay> onRemove;

  @override
  Widget build(BuildContext context) {
    final daysLeft = stay.checkIn.difference(DateTime.now()).inDays;
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () => _showStayDetails(context, stay, onRemove),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HotelArtwork(
              stay: stay,
              height: 166,
              child: Positioned(
                top: 14,
                left: 14,
                child: _StatusPill(
                  label: daysLeft <= 1 ? 'UP NEXT' : 'IN $daysLeft DAYS',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 15, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stay.hotel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.more_horiz, color: _muted),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 15, color: _forest),
                      const SizedBox(width: 4),
                      Text(
                        stay.city,
                        style: const TextStyle(color: _muted, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFEEF0EB)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _DateInfo(
                          label: 'CHECK IN',
                          value: _formatDate(stay.checkIn),
                        ),
                      ),
                      Expanded(
                        child: _DateInfo(
                          label: 'CHECK OUT',
                          value: _formatDate(stay.checkOut),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4EF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${stay.nights} nights',
                          style: const TextStyle(
                            color: _forest,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactStayTile extends StatelessWidget {
  const _CompactStayTile({required this.stay, required this.onRemove});

  final Stay stay;
  final ValueChanged<Stay> onRemove;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => _showStayDetails(context, stay, onRemove),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 58,
                      height: 58,
                      child: _HotelArtwork(stay: stay, height: 58),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stay.hotel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${stay.city}  ·  ${_formatDate(stay.checkIn)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _muted),
                ],
              ),
            ),
          ),
        ),
      );
}

class _TravelNoteCard extends StatelessWidget {
  const _TravelNoteCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFECEFE7),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome_outlined, color: _forest, size: 22),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Keep every reservation in one lovely little place.',
                style: TextStyle(
                  color: _ink,
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            IconButton(
              onPressed: onAdd,
              tooltip: 'Add a stay',
              icon: const Icon(Icons.add_circle_outline, color: _forest),
            ),
          ],
        ),
      );
}

class _AllStaysPage extends StatefulWidget {
  const _AllStaysPage({
    required this.stays,
    required this.onAdd,
    required this.onRemove,
  });

  final List<Stay> stays;
  final VoidCallback onAdd;
  final ValueChanged<Stay> onRemove;

  @override
  State<_AllStaysPage> createState() => _AllStaysPageState();
}

class _AllStaysPageState extends State<_AllStaysPage> {
  bool _showPast = false;

  @override
  Widget build(BuildContext context) {
    final stays = widget.stays
        .where((stay) => stay.isUpcoming != _showPast)
        .toList()
      ..sort((a, b) => _showPast
          ? b.checkIn.compareTo(a.checkIn)
          : a.checkIn.compareTo(b.checkIn));

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 36),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'YOUR COLLECTION',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _forest,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'My stays',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Upcoming')),
                  ButtonSegment(value: true, label: Text('Past stays')),
                ],
                selected: {_showPast},
                onSelectionChanged: (selection) =>
                    setState(() => _showPast = selection.first),
                showSelectedIcon: false,
              ),
              const SizedBox(height: 18),
              if (stays.isEmpty)
                _EmptyStays(showPast: _showPast, onAdd: widget.onAdd)
              else
                ...stays.map(
                  (stay) => _CollectionStayCard(
                    stay: stay,
                    onRemove: widget.onRemove,
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _CollectionStayCard extends StatelessWidget {
  const _CollectionStayCard({
    required this.stay,
    required this.onRemove,
  });

  final Stay stay;
  final ValueChanged<Stay> onRemove;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showStayDetails(context, stay, onRemove),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HotelArtwork(stay: stay, height: 140),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stay.hotel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${stay.city}  ·  ${_formatDate(stay.checkIn)} – ${_formatDate(stay.checkOut)}',
                        style: const TextStyle(color: _muted, fontSize: 12),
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

class _HotelArtwork extends StatelessWidget {
  const _HotelArtwork({
    required this.stay,
    required this.height,
    this.child,
  });

  final Stay stay;
  final double height;
  final Widget? child;

  static const _palettes = [
    [Color(0xFF718C79), Color(0xFFBAC6AA), Color(0xFFE3D8C1)],
    [Color(0xFF607D83), Color(0xFF9FB6A8), Color(0xFFE2D3B7)],
    [Color(0xFFAB765F), Color(0xFFD4AA83), Color(0xFFEEE0C8)],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = _palettes[stay.artwork % _palettes.length];
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: palette,
              ),
            ),
          ),
          Positioned(
            left: -24,
            bottom: -78,
            child: Container(
              width: 205,
              height: 145,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(110),
              ),
            ),
          ),
          Positioned(
            right: 33,
            bottom: 0,
            child: _HotelBuilding(color: Colors.white.withValues(alpha: 0.78)),
          ),
          Positioned(
            right: 12,
            bottom: 0,
            child: _HotelBuilding(
              width: 80,
              height: height * 0.48,
              color: const Color(0xFF34544A).withValues(alpha: 0.4),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 15,
            right: 130,
            child: Text(
              stay.city.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 10,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w800,
                shadows: const [
                  Shadow(color: Color(0x44333D36), blurRadius: 8),
                ],
              ),
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _HotelBuilding extends StatelessWidget {
  const _HotelBuilding({
    this.width = 105,
    this.height = 114,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
        ),
        child: Column(
          children: [
            for (var row = 0; row < 3; row++) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  3,
                  (_) => Container(
                    width: 9,
                    height: 13,
                    decoration: BoxDecoration(
                      color: const Color(0xFF52675B).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
            ],
          ],
        ),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: _forest,
            fontSize: 9,
            letterSpacing: 0.7,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class _DateInfo extends StatelessWidget {
  const _DateInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 9,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
}

class _EmptyUpcoming extends StatelessWidget {
  const _EmptyUpcoming({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => _EmptyState(
        icon: Icons.bed_outlined,
        title: 'A new chapter awaits.',
        message: 'Add your next reservation and keep all the details close.',
        actionLabel: 'Add your first stay',
        onPressed: onAdd,
      );
}

class _EmptyStays extends StatelessWidget {
  const _EmptyStays({required this.showPast, required this.onAdd});

  final bool showPast;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => _EmptyState(
        icon: showPast ? Icons.photo_album_outlined : Icons.luggage_outlined,
        title: showPast ? 'Your story starts here.' : 'No stays on the calendar.',
        message: showPast
            ? 'Past visits will find a home here.'
            : 'Add a reservation to start planning your getaway.',
        actionLabel: showPast ? null : 'Add a stay',
        onPressed: onAdd,
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Icon(icon, color: _forest, size: 34),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: _ink,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, height: 1.5, fontSize: 13),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onPressed,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 40, color: _muted),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
}

class _StayEditorDialog extends StatefulWidget {
  const _StayEditorDialog();

  @override
  State<_StayEditorDialog> createState() => _StayEditorDialogState();
}

class _StayEditorDialogState extends State<_StayEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _hotelController = TextEditingController();
  final _cityController = TextEditingController();
  final _confirmationController = TextEditingController();
  final _roomController = TextEditingController();
  final _noteController = TextEditingController();
  DateTimeRange? _dates;
  int _guests = 2;
  bool _datesInvalid = false;

  @override
  void dispose() {
    _hotelController.dispose();
    _cityController.dispose();
    _confirmationController.dispose();
    _roomController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final dates = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateTime(today.year + 4),
      initialDateRange: _dates,
      helpText: 'CHOOSE YOUR STAY DATES',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: _forest),
        ),
        child: child!,
      ),
    );
    if (dates != null) setState(() => _dates = dates);
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    setState(() =>
        _datesInvalid = _dates == null || !_dates!.end.isAfter(_dates!.start));
    if (!valid || _dates == null) return;
    final dates = _dates!;
    Navigator.of(context).pop(
      Stay(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        hotel: _hotelController.text.trim(),
        city: _cityController.text.trim(),
        checkIn: dates.start,
        checkOut: dates.end,
        confirmation: _confirmationController.text.trim(),
        room: _roomController.text.trim(),
        guests: _guests,
        note: _noteController.text.trim(),
        artwork: DateTime.now().millisecond % 3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 690),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Add a stay',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    children: [
                      _TextField(
                        controller: _hotelController,
                        label: 'Hotel name',
                        icon: Icons.hotel_outlined,
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Add the hotel name'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _TextField(
                        controller: _cityController,
                        label: 'City and country',
                        icon: Icons.location_on_outlined,
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Add the destination'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _pickDates,
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(
                          _dates == null
                              ? 'Choose check-in & check-out'
                              : '${_formatDate(_dates!.start)}  –  ${_formatDate(_dates!.end)}',
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          alignment: Alignment.centerLeft,
                          foregroundColor: _forest,
                          side: BorderSide(
                            color: _datesInvalid ? Colors.red : const Color(0xFFD8DED7),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      if (_datesInvalid)
                        const Padding(
                          padding: EdgeInsets.only(left: 12, top: 6),
                          child: Text(
                            'Choose dates with check-out after check-in',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 14),
                      _TextField(
                        controller: _confirmationController,
                        label: 'Confirmation number',
                        icon: Icons.confirmation_number_outlined,
                        requiredField: false,
                      ),
                      const SizedBox(height: 14),
                      _TextField(
                        controller: _roomController,
                        label: 'Room type or details',
                        icon: Icons.king_bed_outlined,
                        requiredField: false,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.people_outline,
                              color: _muted, size: 21),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Guests',
                              style: TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _guests > 1
                                ? () => setState(() => _guests--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: _forest,
                          ),
                          Text('$_guests'),
                          IconButton(
                            onPressed: _guests < 12
                                ? () => setState(() => _guests++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: _forest,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _TextField(
                        controller: _noteController,
                        label: 'A note for your stay',
                        icon: Icons.sticky_note_2_outlined,
                        requiredField: false,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: _forest,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        child: const Text('Save reservation'),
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

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.requiredField = true,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final bool requiredField;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        validator: validator ??
            (requiredField
                ? (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null
                : null),
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: _muted, size: 20),
          filled: true,
          fillColor: const Color(0xFFFAFAF7),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E5DF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE2E5DF)),
          ),
        ),
      );
}

void _showStayDetails(
  BuildContext context,
  Stay stay,
  ValueChanged<Stay> onRemove,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.83,
      ),
      decoration: const BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Stay details',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _HotelArtwork(stay: stay, height: 165),
                ),
                const SizedBox(height: 17),
                Text(
                  stay.hotel,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  stay.city,
                  style: const TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 18),
                _DetailRow(
                  icon: Icons.calendar_month_outlined,
                  title: 'Your dates',
                  value:
                      '${_formatDate(stay.checkIn)} – ${_formatDate(stay.checkOut)}  ·  ${stay.nights} nights',
                ),
                _DetailRow(
                  icon: Icons.people_outline,
                  title: 'Guests & room',
                  value:
                      '${stay.guests} guests${stay.room.isEmpty ? '' : '  ·  ${stay.room}'}',
                ),
                if (stay.confirmation.isNotEmpty)
                  _DetailRow(
                    icon: Icons.confirmation_number_outlined,
                    title: 'Confirmation',
                    value: stay.confirmation,
                  ),
                if (stay.note.isNotEmpty)
                  _DetailRow(
                    icon: Icons.sticky_note_2_outlined,
                    title: 'Your note',
                    value: stay.note,
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onRemove(stay);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove this stay'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _terracotta,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _forest, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}';
}
