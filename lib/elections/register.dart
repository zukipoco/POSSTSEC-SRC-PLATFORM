import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ════════════════════════════════════════════════════════════════
//  COLOURS
// ════════════════════════════════════════════════════════════════
class _C {
  static const navy      = Color(0xFF0D1B2A);
  static const navyLight = Color(0xFF122233);
  static const gold      = Color(0xFFC9A84C);
  static const goldLight = Color(0xFFE0C068);
  static const goldPale  = Color(0xFFF7EDD5);
  static const cream     = Color(0xFFF8F5F0);
  static const slate     = Color(0xFF6B7A99);
  static const white     = Color(0xFFFFFFFF);
  static const divider   = Color(0x1A0A1628);
  static const success   = Color(0xFF1B5E20);
  static const error     = Color(0xFFB71C1C);
}

// ════════════════════════════════════════════════════════════════
//  STUDENT MODEL
// ════════════════════════════════════════════════════════════════
class _Student {
  final String id;
  final String firstName;
  final String lastName;
  final String program;
  final String semester;
  final String campus;
  final String gender;
  final bool registered;

  const _Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.program,
    required this.semester,
    required this.campus,
    required this.gender,
    required this.registered,
  });

  // ── full name helper used throughout the UI ───────────────────
  String get name => '$firstName $lastName'.trim();

  factory _Student.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return _Student(
      id:         doc.id,
      firstName:  d['firstName']  ?? '',
      lastName:   d['lastName']   ?? '',
      program:    d['program']    ?? '',
      semester:   d['semester']   ?? '',
      campus:     d['campus']     ?? '',
      gender:     d['gender']     ?? '',
      registered: d['registered'] ?? false,
    );
  }

  // student ID kept for search — falls back to doc id suffix if absent
  String get studentId => '';

  // department = program for display purposes
  String get department => program;

  // class/level = semester for display purposes
  String get clazz => semester;

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty  ? lastName[0].toUpperCase()  : '';
    return '$f$l'.isNotEmpty ? '$f$l' : '?';
  }
}

// ════════════════════════════════════════════════════════════════
//  REGISTER ELECTIONS PAGE
// ════════════════════════════════════════════════════════════════
class RegisterElections extends StatefulWidget {
  const RegisterElections({super.key});

  @override
  State<RegisterElections> createState() => _RegisterElectionsState();
}

class _RegisterElectionsState extends State<RegisterElections>
    with SingleTickerProviderStateMixin {

  final _searchCtrl = TextEditingController();
  String _search    = '';
  String _filter    = 'All'; // All | Registered | Unregistered
  late AnimationController _headerAnim;

  // live counts from Firestore
  Stream<int> _countAll() => FirebaseFirestore.instance
      .collection('Students').snapshots().map((s) => s.docs.length);

  Stream<int> _countRegistered() => FirebaseFirestore.instance
      .collection('Students')
      .where('registered', isEqualTo: true)
      .snapshots().map((s) => s.docs.length);

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── filter the snapshot list ──────────────────────────────────
  List<_Student> _filtered(List<_Student> all) {
    var list = all;

    if (_filter == 'Registered') {
      list = list.where((s) => s.registered).toList();
    } else if (_filter == 'Unregistered') {
      list = list.where((s) => !s.registered).toList();
    }

    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((s) =>
      s.name.toLowerCase().contains(q)      ||
          s.firstName.toLowerCase().contains(q) ||
          s.lastName.toLowerCase().contains(q)  ||
          s.program.toLowerCase().contains(q)   ||
          s.semester.toLowerCase().contains(q)  ||
          s.campus.toLowerCase().contains(q)    ||
          s.gender.toLowerCase().contains(q)
      ).toList();
    }

    return list;
  }

  // ── register / unregister a student ──────────────────────────
  Future<void> _register(_Student student) async {
    if (student.registered) {
      // already registered — confirm unregister
      final confirm = await _showConfirmDialog(
        title:   'Remove Registration',
        message: '${student.name} is already registered. Do you want to remove their registration?',
        confirmLabel: 'Remove',
        isDestructive: true,
      );
      if (confirm != true) return;
      await FirebaseFirestore.instance
          .collection('Students')
          .doc(student.id)
          .update({'registered': false, 'registeredAt': null});
      _showSnack('${student.name}\'s registration removed.', isError: false, isRemove: true);
    } else {
      // confirm register
      final confirm = await _showConfirmDialog(
        title:   'Register to Vote',
        message: 'Register ${student.name} for the SRC Election 2026?',
        confirmLabel: 'Register',
        isDestructive: false,
      );
      if (confirm != true) return;
      await FirebaseFirestore.instance
          .collection('Students')
          .doc(student.id)
          .update({
        'registered':   true,
        'registeredAt': FieldValue.serverTimestamp(),
      });
      HapticFeedback.lightImpact();
      _showSnack('${student.name} registered successfully! ✓', isError: false);
    }
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required bool isDestructive,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _C.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title,
            style: GoogleFonts.playfairDisplay(
                fontSize: 18, fontWeight: FontWeight.w700, color: _C.navy)),
        content: Text(message,
            style: GoogleFonts.inter(fontSize: 14, color: _C.slate, height: 1.6)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel',
                  style: GoogleFonts.inter(color: _C.slate, fontWeight: FontWeight.w500))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    color: isDestructive ? Colors.red.shade600 : _C.gold,
                  ))),
        ],
      ),
    );
  }

  void _showSnack(String msg, {required bool isError, bool isRemove = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(
              isError ? Icons.error_outline
                  : isRemove ? Icons.remove_circle_outline
                  : Icons.check_circle_outline,
              color: _C.white, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(msg,
              style: GoogleFonts.inter(fontSize: 13, color: _C.white))),
        ]),
        backgroundColor: isError ? _C.error
            : isRemove ? Colors.orange.shade700
            : _C.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ── show full student detail + register button as bottom sheet ─
  void _showStudentDetail(BuildContext context, _Student student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StudentDetailSheet(
        student: student,
        onRegister: () async {
          Navigator.pop(context);
          await _register(student);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.cream,
      appBar: AppBar(
        backgroundColor: _C.navy,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: _C.white, size: 18),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text('Voter Registration',
            style: GoogleFonts.playfairDisplay(
                color: _C.gold, fontSize: 20, fontWeight: FontWeight.w800)),
        actions: [
          // live total badge
          StreamBuilder<int>(
            stream: _countRegistered(),
            builder: (_, snap) => Center(
              child: Container(
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: _C.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _C.gold.withOpacity(0.35)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.how_to_vote_outlined, color: _C.gold, size: 13),
                  const SizedBox(width: 5),
                  Text(snap.hasData ? '${snap.data} Registered' : '…',
                      style: GoogleFonts.inter(
                          fontSize: 11, color: _C.goldLight, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _C.gold.withOpacity(0.2)),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Students')
            .orderBy('firstName')
            .snapshots(),
        builder: (ctx, snap) {

          if (snap.connectionState == ConnectionState.waiting) {
            return const _LoadingView();
          }
          if (snap.hasError) {
            return _ErrorView(error: snap.error.toString());
          }

          final docs     = snap.data?.docs ?? [];
          final students = docs.map((d) => _Student.fromDoc(d)).toList();
          final filtered = _filtered(students);
          final regCount = students.where((s) => s.registered).length;

          return CustomScrollView(
            slivers: [

              // ── animated header ─────────────────────────────────
              SliverToBoxAdapter(
                child: _AnimatedHeader(
                  anim: _headerAnim,
                  total: students.length,
                  registered: regCount,
                ),
              ),

              // ── search bar ──────────────────────────────────────
              SliverToBoxAdapter(
                child: _SearchBar(
                  ctrl: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),

              // ── filter pills ────────────────────────────────────
              SliverToBoxAdapter(
                child: _FilterPills(
                  selected: _filter,
                  total:        students.length,
                  registered:   regCount,
                  unregistered: students.length - regCount,
                  onSelect: (f) => setState(() => _filter = f),
                ),
              ),

              // ── count label ─────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(children: [
                    Container(width: 3, height: 14, color: _C.gold,
                        margin: const EdgeInsets.only(right: 8)),
                    Text(
                      filtered.isEmpty
                          ? 'No results'
                          : '${filtered.length} student${filtered.length == 1 ? '' : 's'} found',
                      style: GoogleFonts.inter(
                          fontSize: 13, fontWeight: FontWeight.w700, color: _C.navy),
                    ),
                  ]),
                ),
              ),

              // ── empty state ─────────────────────────────────────
              if (filtered.isEmpty)
                const SliverFillRemaining(child: _EmptyState()),

              // ── student cards ───────────────────────────────────
              if (filtered.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (_, i) => _StudentCard(
                        student:  filtered[i],
                        index:    i,
                        onTap:    () => _showStudentDetail(context, filtered[i]),
                        onToggle: () => _register(filtered[i]),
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
}

// ════════════════════════════════════════════════════════════════
//  ANIMATED HEADER BANNER
// ════════════════════════════════════════════════════════════════
class _AnimatedHeader extends StatelessWidget {
  final AnimationController anim;
  final int total, registered;
  const _AnimatedHeader({required this.anim, required this.total, required this.registered});

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(begin: const Offset(0, -0.25), end: Offset.zero)
        .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic));
    final fade = CurvedAnimation(parent: anim, curve: Curves.easeIn);
    final pct = total == 0 ? 0.0 : registered / total;

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: Container(
          color: _C.navy,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // label
            Row(children: [
              Container(width: 3, height: 14, color: _C.gold,
                  margin: const EdgeInsets.only(right: 8)),
              Text('SRC ELECTION 2026',
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700,
                      color: _C.gold, letterSpacing: 1.8)),
            ]),
            const SizedBox(height: 8),
            Text('Voter Registration',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 24, fontWeight: FontWeight.w900, color: _C.white)),
            const SizedBox(height: 6),
            Text('Search a student by name or ID, then tap Register to add them to the electoral roll.',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.white54, height: 1.55)),

            const SizedBox(height: 18),

            // progress bar
            Row(children: [
              Text('$registered of $total registered',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
              const Spacer(),
              Text('${(pct * 100).toStringAsFixed(1)}%',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700,
                      color: _C.gold)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: pct),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) => LinearProgressIndicator(
                  value: val,
                  minHeight: 8,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation(_C.gold),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // chip row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _HeaderChip(icon: Icons.people_outline,         label: '$total Total'),
                const SizedBox(width: 8),
                _HeaderChip(icon: Icons.how_to_vote_outlined,   label: '$registered Registered'),
                const SizedBox(width: 8),
                _HeaderChip(icon: Icons.pending_outlined,
                    label: '${total - registered} Pending'),
                const SizedBox(width: 8),
                _HeaderChip(icon: Icons.calendar_today_outlined, label: '15 Sep 2026'),
              ]),
            ),
          ]),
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
        color: _C.gold.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.gold.withOpacity(0.25)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: _C.goldLight, size: 12),
        const SizedBox(width: 5),
        Text(label, style: GoogleFonts.inter(
            fontSize: 10, fontWeight: FontWeight.w600, color: _C.goldLight)),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  SEARCH BAR
// ════════════════════════════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  final TextEditingController ctrl;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.ctrl, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _C.navy,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        decoration: BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _C.divider),
        ),
        child: TextField(
          controller: ctrl,
          onChanged: onChanged,
          style: GoogleFonts.inter(fontSize: 14, color: _C.navy),
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            hintText: 'Search by name, programme, campus…',
            hintStyle: GoogleFonts.inter(fontSize: 14, color: _C.slate),
            prefixIcon: const Icon(Icons.search, color: _C.slate, size: 20),
            suffixIcon: ctrl.text.isNotEmpty
                ? IconButton(
                icon: const Icon(Icons.close, color: _C.slate, size: 18),
                onPressed: () { ctrl.clear(); onChanged(''); })
                : null,
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  FILTER PILLS
// ════════════════════════════════════════════════════════════════
class _FilterPills extends StatelessWidget {
  final String selected;
  final int total, registered, unregistered;
  final ValueChanged<String> onSelect;

  const _FilterPills({
    required this.selected, required this.total,
    required this.registered, required this.unregistered,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('All', '$total'),
      ('Registered', '$registered'),
      ('Unregistered', '$unregistered'),
    ];

    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.map((f) {
          final (label, count) = f;
          final active = selected == label;
          return GestureDetector(
            onTap: () => onSelect(label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? _C.navy : _C.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? _C.gold : _C.divider,
                  width: active ? 1.5 : 0.8,
                ),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(label,
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600,
                        color: active ? _C.gold : _C.slate)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: active ? _C.gold.withOpacity(0.2) : _C.divider,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(count,
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700,
                          color: active ? _C.gold : _C.slate)),
                ),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  STUDENT CARD  (staggered entrance + press animation)
// ════════════════════════════════════════════════════════════════
const _avatarColors = [
  Color(0xFF1565C0), Color(0xFF2E7D32), Color(0xFF6A1B9A),
  Color(0xFFC62828), Color(0xFF00695C), Color(0xFFE65100),
  Color(0xFF0A1628), Color(0xFF4527A0),
];

class _StudentCard extends StatefulWidget {
  final _Student student;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  const _StudentCard({
    required this.student, required this.index,
    required this.onTap, required this.onToggle,
  });

  @override
  State<_StudentCard> createState() => _StudentCardState();
}

class _StudentCardState extends State<_StudentCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    Future.delayed(Duration(milliseconds: 60 * widget.index), () {
      if (mounted) _anim.forward();
    });
  }

  @override
  void dispose() { _anim.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final fade  = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    final slide = Tween<Offset>(begin: const Offset(0.12, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    final s     = widget.student;
    final color = _avatarColors[widget.index % _avatarColors.length];
    final isReg = s.registered;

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
            margin: const EdgeInsets.only(bottom: 10),
            transform: Matrix4.identity()..scale(_pressed ? 0.97 : 1.0),
            decoration: BoxDecoration(
              color: _C.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isReg ? _C.gold.withOpacity(0.4) : _C.divider,
                width: isReg ? 1.5 : 0.8,
              ),
              boxShadow: [BoxShadow(
                color: _C.navy.withOpacity(_pressed ? 0.03 : 0.07),
                blurRadius: _pressed ? 3 : 10,
                offset: const Offset(0, 2),
              )],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [

                // avatar
                Stack(children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle,
                      border: Border.all(
                        color: isReg ? _C.gold : color.withOpacity(0.3),
                        width: isReg ? 2.5 : 1.5,
                      ),
                    ),
                    child: Center(child: Text(s.initials,
                        style: GoogleFonts.playfairDisplay(
                            fontSize: 18, fontWeight: FontWeight.w800, color: _C.white))),
                  ),
                  // registered tick
                  if (isReg)
                    Positioned(
                      right: 0, bottom: 0,
                      child: Container(
                        width: 18, height: 18,
                        decoration: const BoxDecoration(
                            color: _C.gold, shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: _C.navy, size: 12),
                      ),
                    ),
                ]),
                const SizedBox(width: 14),

                // info
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name,
                        style: GoogleFonts.inter(fontSize: 14,
                            fontWeight: FontWeight.w700, color: _C.navy)),
                    const SizedBox(height: 3),
                    // programme
                    if (s.program.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(children: [
                        const Icon(Icons.school_outlined, size: 11, color: _C.slate),
                        const SizedBox(width: 3),
                        Flexible(child: Text(s.program,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 11, color: _C.slate))),
                      ]),
                    ],
                    // semester + campus
                    if (s.semester.isNotEmpty || s.campus.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(children: [
                        if (s.semester.isNotEmpty) ...[
                          const Icon(Icons.timeline_outlined, size: 11, color: _C.slate),
                          const SizedBox(width: 3),
                          Text(s.semester,
                              style: GoogleFonts.inter(fontSize: 11, color: _C.slate)),
                          const SizedBox(width: 8),
                        ],
                        if (s.campus.isNotEmpty) ...[
                          const Icon(Icons.location_city_outlined, size: 11, color: _C.slate),
                          const SizedBox(width: 3),
                          Flexible(child: Text(s.campus,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontSize: 11, color: _C.slate))),
                        ],
                      ]),
                    ],
                    // gender badge
                    if (s.gender.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: s.gender.toLowerCase() == 'female'
                              ? Colors.pink.shade50 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: s.gender.toLowerCase() == 'female'
                                  ? Colors.pink.shade200 : Colors.blue.shade200),
                        ),
                        child: Text(s.gender,
                            style: GoogleFonts.inter(
                                fontSize: 10, fontWeight: FontWeight.w600,
                                color: s.gender.toLowerCase() == 'female'
                                    ? Colors.pink.shade700 : Colors.blue.shade700)),
                      ),
                    ],
                  ],
                )),

                const SizedBox(width: 8),

                // register / registered button
                GestureDetector(
                  onTap: widget.onToggle,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isReg ? _C.gold : _C.navy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        isReg ? Icons.how_to_vote : Icons.app_registration_outlined,
                        color: isReg ? _C.navy : _C.gold, size: 18,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isReg ? 'Registered' : 'Register',
                        style: GoogleFonts.inter(
                          fontSize: 10, fontWeight: FontWeight.w700,
                          color: isReg ? _C.navy : _C.gold,
                        ),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  STUDENT DETAIL BOTTOM SHEET
// ════════════════════════════════════════════════════════════════
class _StudentDetailSheet extends StatelessWidget {
  final _Student student;
  final VoidCallback onRegister;
  const _StudentDetailSheet({required this.student, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    final color  = _avatarColors[student.name.length % _avatarColors.length];
    final isReg  = student.registered;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: _C.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(controller: ctrl, padding: EdgeInsets.zero, children: [

          // drag handle
          Center(child: Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(color: _C.divider,
                borderRadius: BorderRadius.circular(2)),
          )),

          // navy header
          Container(
            color: _C.navy,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(children: [
              Stack(alignment: Alignment.bottomRight, children: [
                Container(
                  width: 84, height: 84,
                  decoration: BoxDecoration(
                    color: color, shape: BoxShape.circle,
                    border: Border.all(
                        color: isReg ? _C.gold : color.withOpacity(0.4), width: 3),
                    boxShadow: [BoxShadow(color: color.withOpacity(0.35),
                        blurRadius: 16, offset: const Offset(0, 6))],
                  ),
                  child: Center(child: Text(student.initials,
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 30, fontWeight: FontWeight.w900, color: _C.white))),
                ),
                if (isReg)
                  Container(
                    width: 26, height: 26,
                    decoration: const BoxDecoration(
                        color: _C.gold, shape: BoxShape.circle),
                    child: const Icon(Icons.check, color: _C.navy, size: 16),
                  ),
              ]),
              const SizedBox(height: 14),
              Text(student.name,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 22, fontWeight: FontWeight.w800, color: _C.white)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: (isReg ? Colors.green : Colors.orange).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: (isReg ? Colors.green : Colors.orange).withOpacity(0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(isReg ? Icons.how_to_vote_outlined : Icons.pending_outlined,
                      color: isReg ? Colors.greenAccent.shade200
                          : Colors.orange.shade300, size: 14),
                  const SizedBox(width: 6),
                  Text(isReg ? 'Registered to Vote' : 'Not Yet Registered',
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700,
                          color: isReg ? Colors.greenAccent.shade200
                              : Colors.orange.shade300)),
                ]),
              ),
            ]),
          ),

          // details
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Student Details',
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 16, fontWeight: FontWeight.w700, color: _C.navy)),
              const SizedBox(height: 14),
              // ── your exact Firestore fields ────────────────
              _DetailRow(icon: Icons.person_outline,
                  label: 'First Name', value: student.firstName),
              _DetailRow(icon: Icons.person_outline,
                  label: 'Last Name', value: student.lastName),
              if (student.gender.isNotEmpty)
                _DetailRow(icon: Icons.wc_outlined,
                    label: 'Gender', value: student.gender),
              if (student.program.isNotEmpty)
                _DetailRow(icon: Icons.school_outlined,
                    label: 'Programme', value: student.program),
              if (student.semester.isNotEmpty)
                _DetailRow(icon: Icons.timeline_outlined,
                    label: 'Semester / Trim', value: student.semester),
              if (student.campus.isNotEmpty)
                _DetailRow(icon: Icons.location_city_outlined,
                    label: 'Campus', value: student.campus),
              _DetailRow(icon: Icons.how_to_vote_outlined,
                  label: 'Voter Status',
                  value: isReg ? 'Registered' : 'Not Registered',
                  valueColor: isReg ? Colors.green.shade700 : Colors.orange.shade700),
              const SizedBox(height: 22),

              // action button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: onRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isReg ? Colors.red.shade600 : _C.gold,
                    foregroundColor: isReg ? _C.white : _C.navy,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(isReg ? Icons.remove_circle_outline
                      : Icons.how_to_reg_outlined, size: 20),
                  label: Text(
                      isReg ? 'Remove Registration' : 'Register to Vote',
                      style: GoogleFonts.inter(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _C.slate,
                    side: const BorderSide(color: _C.divider),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Close', style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w500)),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color? valueColor;
  const _DetailRow({required this.icon, required this.label,
    required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _C.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _C.divider),
      ),
      child: Row(children: [
        Container(width: 34, height: 34,
            decoration: BoxDecoration(
              color: _C.gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: _C.gold, size: 17)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w600,
              color: _C.slate, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.inter(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: valueColor ?? _C.navy)),
        ]),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  UTILITY VIEWS
// ════════════════════════════════════════════════════════════════
class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const CircularProgressIndicator(color: _C.gold, strokeWidth: 2.5),
      const SizedBox(height: 16),
      Text('Loading students…',
          style: GoogleFonts.inter(fontSize: 14, color: _C.slate)),
    ],
  ));
}

class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.error_outline, color: _C.error, size: 48),
      const SizedBox(height: 16),
      Text('Something went wrong', style: GoogleFonts.playfairDisplay(
          fontSize: 18, fontWeight: FontWeight.w700, color: _C.navy)),
      const SizedBox(height: 8),
      Text(error, textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 13, color: _C.slate, height: 1.5)),
    ]),
  ));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.search_off_outlined,
          color: _C.slate.withOpacity(0.3), size: 60),
      const SizedBox(height: 16),
      Text('No students found', style: GoogleFonts.playfairDisplay(
          fontSize: 18, fontWeight: FontWeight.w700, color: _C.navy)),
      const SizedBox(height: 6),
      Text('Try a different name or clear your search.',
          style: GoogleFonts.inter(fontSize: 13, color: _C.slate)),
    ],
  ));
}