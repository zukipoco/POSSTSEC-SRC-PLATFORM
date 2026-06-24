import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Colour tokens ────────────────────────────────────────────────────────────
class C {
  static const navy      = Color(0xFF0A1628);
  static const navyLight = Color(0xFF142240);
  static const gold      = Color(0xFFC9A84C);
  static const goldPale  = Color(0xFFF7EDD5);
  static const goldLight = Color(0xFFE8C96A);
  static const cream     = Color(0xFFF8F5F0);
  static const slate     = Color(0xFF6B7A99);
  static const divider   = Color(0x1A0A1628);
  static const white     = Color(0xFFFFFFFF);
}

// ─── Executive model ─────────────────────────────────────────────────────────
class Executive {
  final String id;
  final String fullname;
  final String clazz;
  final String department;
  final String position;
  final String number;
  final String dateElected;

  const Executive({
    required this.id,
    required this.fullname,
    required this.clazz,
    required this.department,
    required this.position,
    required this.number,
    required this.dateElected,
  });

  factory Executive.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Executive(
      id:          doc.id,
      fullname:    d['fullname']   ?? '',
      clazz:       d['class']      ?? '',
      department:  d['department'] ?? '',
      position:    d['position']   ?? '',
      number:      d['number']     ?? '',
      dateElected: d['deteelated'] ?? '',
    );
  }

  // initials from fullname for avatar
  String get initials {
    final parts = fullname.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }
}

// ─── Avatar colours (cycles through a palette) ───────────────────────────────
const _avatarColors = [
  Color(0xFF1565C0), Color(0xFF2E7D32), Color(0xFF6A1B9A),
  Color(0xFFC62828), Color(0xFF00695C), Color(0xFFE65100),
  Color(0xFF0A1628), Color(0xFF4527A0),
];
Color _avatarColor(int index) => _avatarColors[index % _avatarColors.length];

// ─── Position rank order (for sorting) ───────────────────────────────────────
const _rankOrder = [
  'president', 'vice president', 'general secretary', 'financial secretary',
  'welfare director', 'public relations officer', 'pro',
  'sports director', 'cultural director',
];
int _rank(String position) {
  final p = position.toLowerCase();
  final i = _rankOrder.indexWhere((r) => p.contains(r));
  return i == -1 ? 999 : i;
}

// ═════════════════════════════════════════════════════════════════════════════
//  HOMEPAGE EXECUTIVE
// ═════════════════════════════════════════════════════════════════════════════
class HomepageExecutive extends StatefulWidget {
  const HomepageExecutive({super.key});

  @override
  State<HomepageExecutive> createState() => _HomepageExecutiveState();
}

class _HomepageExecutiveState extends State<HomepageExecutive>
    with SingleTickerProviderStateMixin {

  // ── state ──────────────────────────────────────────────────────────────
  String _search       = '';
  String _filterDept   = 'All';
  late final AnimationController _headerAnim;

  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── filter executives list ─────────────────────────────────────────────
  List<Executive> _filtered(List<Executive> all) {
    var list = all;

    if (_filterDept != 'All') {
      list = list.where((e) =>
          e.department.toLowerCase().contains(_filterDept.toLowerCase())
      ).toList();
    }

    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((e) =>
      e.fullname.toLowerCase().contains(q)  ||
          e.position.toLowerCase().contains(q)  ||
          e.department.toLowerCase().contains(q)
      ).toList();
    }

    // sort by rank
    list.sort((a, b) => _rank(a.position).compareTo(_rank(b.position)));
    return list;
  }

  // ── unique departments for filter chips ───────────────────────────────
  List<String> _departments(List<Executive> all) {
    final depts = all.map((e) => e.department).where((d) => d.isNotEmpty).toSet().toList();
    depts.sort();
    return ['All', ...depts];
  }

  // ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.cream,
      appBar: _buildAppBar(),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Eexecutives')
            .snapshots(),
        builder: (ctx, snap) {

          // ── loading ──────────────────────────────────────────────────
          if (snap.connectionState == ConnectionState.waiting) {
            return const _LoadingView();
          }

          // ── error ────────────────────────────────────────────────────
          if (snap.hasError) {
            return _ErrorView(error: snap.error.toString());
          }

          // ── empty ────────────────────────────────────────────────────
          final docs = snap.data?.docs ?? [];
          final all  = docs.map((d) => Executive.fromDoc(d)).toList();

          final depts    = _departments(all);
          final filtered = _filtered(all);

          return CustomScrollView(
            slivers: [

              // ── header banner ─────────────────────────────────────────
              SliverToBoxAdapter(child: _AnimatedHeader(anim: _headerAnim, total: all.length)),

              // ── search bar ────────────────────────────────────────────
              SliverToBoxAdapter(child: _SearchBar(
                ctrl: _searchCtrl,
                onChanged: (v) => setState(() => _search = v),
              )),

              // ── department filter chips ───────────────────────────────
              SliverToBoxAdapter(child: _DeptFilter(
                departments: depts,
                selected: _filterDept,
                onSelect: (d) => setState(() => _filterDept = d),
              )),

              // ── results count ─────────────────────────────────────────
              SliverToBoxAdapter(child: _ResultsCount(
                shown: filtered.length, total: all.length,
              )),

              // ── empty state ───────────────────────────────────────────
              if (filtered.isEmpty)
                const SliverFillRemaining(child: _EmptyState()),

              // ── executive cards ───────────────────────────────────────
              if (filtered.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _ExecCard(
                        exec: filtered[i],
                        index: i,
                        onTap: () => _showDetails(context, filtered[i], i),
                      ),
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: C.navy,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: C.white, size: 18),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text(
        'POSTSEC SRC',
        style: GoogleFonts.playfairDisplay(
          color: C.gold, fontSize: 20, fontWeight: FontWeight.w800,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.sort_outlined, color: C.white),
          tooltip: 'Sorted by rank',
          onPressed: () => _showSortInfo(context),
        ),
        const SizedBox(width: 6),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: C.gold.withOpacity(0.2)),
      ),
    );
  }

  // ── modal bottom sheet — executive details ──────────────────────────────
  void _showDetails(BuildContext context, Executive exec, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,               // full height if needed
      backgroundColor: Colors.transparent,
      builder: (_) => _ExecDetailSheet(exec: exec, colorIndex: index),
    );
  }

  void _showSortInfo(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort Order', style: GoogleFonts.playfairDisplay(
                fontSize: 18, fontWeight: FontWeight.w700, color: C.navy)),
            const SizedBox(height: 4),
            Text('Executives are sorted by rank, highest first.',
                style: GoogleFonts.inter(fontSize: 13, color: C.slate, height: 1.5)),
            const SizedBox(height: 16),
            ..._rankOrder.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(color: C.gold, shape: BoxShape.circle),
                  child: Center(child: Text('${e.key + 1}',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700,
                          color: C.navy))),
                ),
                const SizedBox(width: 10),
                Text(e.value.split(' ').map((w) => '${w[0].toUpperCase()}${w.substring(1)}').join(' '),
                    style: GoogleFonts.inter(fontSize: 13, color: C.navy)),
              ]),
            )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  ANIMATED HEADER BANNER
// ═════════════════════════════════════════════════════════════════════════════
class _AnimatedHeader extends StatelessWidget {
  final AnimationController anim;
  final int total;
  const _AnimatedHeader({required this.anim, required this.total});

  @override
  Widget build(BuildContext context) {
    final slideAnim = Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic));
    final fadeAnim  = CurvedAnimation(parent: anim, curve: Curves.easeIn);

    return FadeTransition(
      opacity: fadeAnim,
      child: SlideTransition(
        position: slideAnim,
        child: Container(
          width: double.infinity,
          color: C.navy,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(width: 3, height: 14, color: C.gold,
                    margin: const EdgeInsets.only(right: 8)),
                Text('LEADERSHIP',
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700,
                        color: C.gold, letterSpacing: 1.8)),
              ]),
              const SizedBox(height: 6),
              Text('Meet Your Executives',
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 24, fontWeight: FontWeight.w900, color: C.white)),
              const SizedBox(height: 6),
              Text('$total elected leaders serving you this academic year.',
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.white54, height: 1.5)),
              const SizedBox(height: 14),
              // stat chips row
              Row(children: [
                _HeaderChip(icon: Icons.people_outline, label: '$total Executives'),
                const SizedBox(width: 8),
                _HeaderChip(icon: Icons.how_to_vote_outlined, label: 'Elected 2025'),
                const SizedBox(width: 8),
                _HeaderChip(icon: Icons.verified_outlined, label: 'Official'),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeaderChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: C.gold.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.gold.withOpacity(0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: C.goldLight, size: 12),
        const SizedBox(width: 5),
        Text(label, style: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w600, color: C.goldLight)),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  SEARCH BAR
// ═════════════════════════════════════════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  final TextEditingController ctrl;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.ctrl, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: C.navy,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.divider),
        ),
        child: TextField(
          controller: ctrl,
          onChanged: onChanged,
          style: GoogleFonts.inter(fontSize: 14, color: C.navy),
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            hintText: 'Search by name, position, or department…',
            hintStyle: GoogleFonts.inter(fontSize: 14, color: C.slate),
            prefixIcon: const Icon(Icons.search, color: C.slate, size: 20),
            suffixIcon: ctrl.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.close, color: C.slate, size: 18),
              onPressed: () {
                ctrl.clear();
                onChanged('');
              },
            )
                : null,
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  DEPARTMENT FILTER CHIPS
// ═════════════════════════════════════════════════════════════════════════════
class _DeptFilter extends StatelessWidget {
  final List<String> departments;
  final String selected;
  final ValueChanged<String> onSelect;
  const _DeptFilter({required this.departments, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: departments.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final dept = departments[i];
          final active = dept == selected;
          return GestureDetector(
            onTap: () => onSelect(dept),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? C.navy : C.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? C.gold : C.divider,
                  width: active ? 1.5 : 0.8,
                ),
              ),
              child: Text(dept,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? C.gold : C.slate,
                  )),
            ),
          );
        },
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  RESULTS COUNT
// ═════════════════════════════════════════════════════════════════════════════
class _ResultsCount extends StatelessWidget {
  final int shown, total;
  const _ResultsCount({required this.shown, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(children: [
        Container(width: 3, height: 14, color: C.gold,
            margin: const EdgeInsets.only(right: 8)),
        Text(
          shown == total
              ? 'All $total Executives'
              : 'Showing $shown of $total',
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700,
              color: C.navy),
        ),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  EXECUTIVE CARD  (animated entrance)
// ═════════════════════════════════════════════════════════════════════════════
class _ExecCard extends StatefulWidget {
  final Executive exec;
  final int index;
  final VoidCallback onTap;
  const _ExecCard({required this.exec, required this.index, required this.onTap});

  @override
  State<_ExecCard> createState() => _ExecCardState();
}

class _ExecCardState extends State<_ExecCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    // staggered entrance
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _anim.forward();
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(begin: const Offset(0.15, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    final fade  = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    final color = _avatarColor(widget.index);

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: GestureDetector(
          onTapDown:   (_) => setState(() => _pressed = true),
          onTapUp:     (_) => setState(() => _pressed = false),
          onTapCancel: ()  => setState(() => _pressed = false),
          onTap:       widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            margin: const EdgeInsets.only(bottom: 12),
            transform: Matrix4.identity()
              ..scale(_pressed ? 0.97 : 1.0),
            decoration: BoxDecoration(
              color: C.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: C.divider),
              boxShadow: [
                BoxShadow(
                  color: C.navy.withOpacity(_pressed ? 0.04 : 0.07),
                  blurRadius: _pressed ? 4 : 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                // avatar
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.goldPale, width: 2.5),
                  ),
                  child: Center(
                    child: Text(widget.exec.initials,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20, fontWeight: FontWeight.w800, color: C.white,
                        )),
                  ),
                ),
                const SizedBox(width: 14),

                // info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.exec.fullname,
                          style: GoogleFonts.inter(fontSize: 15,
                              fontWeight: FontWeight.w700, color: C.navy)),
                      const SizedBox(height: 3),
                      // position badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: C.goldPale,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(widget.exec.position,
                            style: GoogleFonts.inter(fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7A5E1A))),
                      ),
                      const SizedBox(height: 6),
                      if (widget.exec.department.isNotEmpty)
                        Row(children: [
                          const Icon(Icons.business_outlined, size: 13, color: C.slate),
                          const SizedBox(width: 4),
                          Text(widget.exec.department,
                              style: GoogleFonts.inter(fontSize: 12, color: C.slate)),
                        ]),
                    ],
                  ),
                ),

                // chevron
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: C.gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.chevron_right, color: C.gold, size: 20),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  EXECUTIVE DETAIL MODAL BOTTOM SHEET
// ═════════════════════════════════════════════════════════════════════════════
class _ExecDetailSheet extends StatelessWidget {
  final Executive exec;
  final int colorIndex;
  const _ExecDetailSheet({required this.exec, required this.colorIndex});

  @override
  Widget build(BuildContext context) {
    final color = _avatarColor(colorIndex);

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: scrollCtrl,
          padding: EdgeInsets.zero,
          children: [

            // drag handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: C.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── navy header ────────────────────────────────────────────
            Container(
              color: C.navy,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                children: [
                  // avatar
                  Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: C.gold, width: 3),
                      boxShadow: [
                        BoxShadow(color: color.withOpacity(0.4),
                            blurRadius: 16, offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Center(
                      child: Text(exec.initials,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 32, fontWeight: FontWeight.w800, color: C.white,
                          )),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(exec.fullname,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22, fontWeight: FontWeight.w800, color: C.white,
                      )),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: C.gold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: C.gold.withOpacity(0.4)),
                    ),
                    child: Text(exec.position,
                        style: GoogleFonts.inter(fontSize: 13,
                            fontWeight: FontWeight.w700, color: C.goldLight)),
                  ),
                ],
              ),
            ),

            // ── details ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile Details',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 17, fontWeight: FontWeight.w700, color: C.navy,
                      )),
                  const SizedBox(height: 16),

                  _DetailRow(icon: Icons.class_outlined,
                      label: 'Class / Level', value: exec.clazz),
                  _DetailRow(icon: Icons.business_outlined,
                      label: 'Department', value: exec.department),
                  _DetailRow(icon: Icons.phone_outlined,
                      label: 'Phone Number', value: exec.number),
                  _DetailRow(icon: Icons.calendar_today_outlined,
                      label: 'Date Elected', value: exec.dateElected),

                  const SizedBox(height: 24),

                  // ── action buttons ──────────────────────────────────
                  Text('Actions',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 17, fontWeight: FontWeight.w700, color: C.navy,
                      )),
                  const SizedBox(height: 14),

                  Row(children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: C.navy, foregroundColor: C.white,
                          elevation: 0, padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.phone_outlined, size: 18),
                        label: Text('Call', style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: C.gold, foregroundColor: C.navy,
                          elevation: 0, padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.mail_outline, size: 18),
                        label: Text('Message', style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: C.slate,
                        side: const BorderSide(color: C.divider),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 16),
                      label: Text('Close', style: GoogleFonts.inter(
                          fontWeight: FontWeight.w500, fontSize: 14)),
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── detail row inside modal ────────────────────────────────────────────────
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: C.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.divider),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: C.gold.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: C.gold, size: 18),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w600,
              color: C.slate, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.inter(
              fontSize: 14, fontWeight: FontWeight.w600, color: C.navy)),
        ]),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  UTILITY VIEWS
// ═════════════════════════════════════════════════════════════════════════════
class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircularProgressIndicator(color: C.gold, strokeWidth: 2.5),
        const SizedBox(height: 16),
        Text('Loading executives…',
            style: GoogleFonts.inter(fontSize: 14, color: C.slate)),
      ]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, color: Color(0xFFB71C1C), size: 48),
          const SizedBox(height: 16),
          Text('Something went wrong', style: GoogleFonts.playfairDisplay(
              fontSize: 18, fontWeight: FontWeight.w700, color: C.navy)),
          const SizedBox(height: 8),
          Text(error, textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13, color: C.slate, height: 1.5)),
        ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.search_off_outlined, color: C.slate.withOpacity(0.4), size: 56),
        const SizedBox(height: 16),
        Text('No executives found', style: GoogleFonts.playfairDisplay(
            fontSize: 18, fontWeight: FontWeight.w700, color: C.navy)),
        const SizedBox(height: 6),
        Text('Try a different name or department.',
            style: GoogleFonts.inter(fontSize: 13, color: C.slate)),
      ]),
    );
  }
}
