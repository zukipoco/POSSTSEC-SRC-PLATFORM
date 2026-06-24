import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:potsecsrcplatform/Executives/executive%20page.dart';
import 'package:potsecsrcplatform/staff/add%20staff.dart';

import '../Executives/executives.dart';
import '../contact/contact.dart';
import '../dues/dues.dart';
import '../elections/elections.dart';

// ════════════════════════════════════════════════════════════════
//  COLOR CONSTANTS  — unchanged
// ════════════════════════════════════════════════════════════════
class C {
  static const navy      = Color(0xFF0D1B2A);
  static const navyLight = Color(0xFF122233);
  static const gold      = Color(0xFFC9A84C);
  static const goldLight = Color(0xFFE0C068);
  static const white     = Color(0xFFFFFFFF);
  static const divider   = Color(0xFFE0E0E0);
}

// ════════════════════════════════════════════════════════════════
//  ADMIN PIN — change here if needed
// ════════════════════════════════════════════════════════════════
const _kAdminPin = '2060';

// ════════════════════════════════════════════════════════════════
//  ROOT SHELL — unchanged except notification icon logic
// ════════════════════════════════════════════════════════════════
class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _currentIndex = 0;

  final _departments = const [
    _Dept('Computer Science',     Icons.computer_outlined,       Color(0xFF1565C0)),
    _Dept('Catering',             Icons.business_center_outlined, Color(0xFF2E7D32)),
    _Dept('Engineering',          Icons.engineering_outlined,     Color(0xFF6A1B9A)),
    _Dept('Cosmetology',          Icons.local_hospital_outlined,  Color(0xFFC62828)),
    _Dept('Fashion and Textiles', Icons.checkroom_outlined,       Color(0xFFE65100)),
    _Dept('Beauty Therapy',       Icons.palette_outlined,         Color(0xFF00695C)),
  ];

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _HomeBody(departments: _departments, onNavigate: _navigate),
      const HomepageExecutive(),
      const ElectionsPage(),
      const DuesPage(),
      const ContactPage(),
    ];
  }

  void _navigate(int index) => setState(() => _currentIndex = index);

  // ── tap notification → show PIN dialog ───────────────────────
  void _onNotificationTap() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => _AdminPinDialog(
        onSuccess: () {
          Navigator.pop(context); // close dialog
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminHomepage()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: C.navy,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'SRC',
          style: GoogleFonts.playfairDisplay(
            color: C.gold, fontSize: 22, fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          // ── ONLY CHANGE: tapping opens PIN dialog ─────────────
          IconButton(
            onPressed: _onNotificationTap,
            icon: const Icon(Icons.notifications_outlined, color: C.white),
          ),
          const _AvatarButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: _navigate,
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  ADMIN PIN DIALOG
// ════════════════════════════════════════════════════════════════
class _AdminPinDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  const _AdminPinDialog({required this.onSuccess});

  @override
  State<_AdminPinDialog> createState() => _AdminPinDialogState();
}

class _AdminPinDialogState extends State<_AdminPinDialog>
    with SingleTickerProviderStateMixin {
  final List<String> _digits = [];
  bool _error = false;
  bool _obscure = true;
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _onKey(String digit) {
    if (_digits.length >= 4) return;
    setState(() {
      _digits.add(digit);
      _error = false;
    });
    if (_digits.length == 4) _verify();
  }

  void _onDelete() {
    if (_digits.isEmpty) return;
    setState(() => _digits.removeLast());
  }

  void _verify() async {
    final entered = _digits.join();
    if (entered == _kAdminPin) {
      HapticFeedback.lightImpact();
      await Future.delayed(const Duration(milliseconds: 120));
      widget.onSuccess();
    } else {
      HapticFeedback.vibrate();
      _shakeCtrl.forward(from: 0);
      setState(() {
        _error = true;
        _digits.clear();
      });
    }
  }

  Widget _buildDot(int index) {
    final filled = index < _digits.length;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 14, height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _error
            ? Colors.red.shade400
            : filled
            ? C.gold
            : Colors.white24,
        border: Border.all(
          color: _error
              ? Colors.red.shade300
              : filled
              ? C.gold
              : Colors.white30,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildKey(String label, {bool isDelete = false, bool isEmpty = false}) {
    if (isEmpty) return const SizedBox(width: 72, height: 72);

    return GestureDetector(
      onTap: isDelete ? _onDelete : () => _onKey(label),
      child: Container(
        width: 72, height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDelete
              ? Colors.white.withOpacity(0.05)
              : Colors.white.withOpacity(0.1),
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: isDelete
              ? const Icon(Icons.backspace_outlined, color: Colors.white70, size: 22)
              : Text(label,
              style: GoogleFonts.inter(
                fontSize: 22, fontWeight: FontWeight.w600, color: C.white,
              )),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Container(
        decoration: BoxDecoration(
          color: C.navy,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: C.gold.withOpacity(0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 32, offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // lock icon
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: C.gold.withOpacity(0.12),
                border: Border.all(color: C.gold.withOpacity(0.3)),
              ),
              child: const Icon(Icons.admin_panel_settings_outlined,
                  color: C.gold, size: 28),
            ),
            const SizedBox(height: 16),

            Text('Admin Access',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20, fontWeight: FontWeight.w800, color: C.white,
                )),
            const SizedBox(height: 6),
            Text('Enter your 4-digit PIN to continue.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13, color: Colors.white54)),
            const SizedBox(height: 28),

            // PIN dots — shake on error
            AnimatedBuilder(
              animation: _shakeAnim,
              builder: (_, child) {
                final offset = (_shakeAnim.value * 8) *
                    ((_shakeAnim.value * 10).toInt().isEven ? 1 : -1);
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: child,
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: _buildDot(i),
                )),
              ),
            ),

            // error text
            AnimatedOpacity(
              opacity: _error ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('Incorrect PIN. Try again.',
                    style: GoogleFonts.inter(
                      fontSize: 12, color: Colors.red.shade400,
                      fontWeight: FontWeight.w500,
                    )),
              ),
            ),

            const SizedBox(height: 28),

            // numpad
            Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _buildKey('1'), _buildKey('2'), _buildKey('3'),
                ]),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _buildKey('4'), _buildKey('5'), _buildKey('6'),
                ]),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _buildKey('7'), _buildKey('8'), _buildKey('9'),
                ]),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _buildKey('', isEmpty: true),
                  _buildKey('0'),
                  _buildKey('', isDelete: true),
                ]),
              ],
            ),

            const SizedBox(height: 20),

            // cancel
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: GoogleFonts.inter(
                    fontSize: 14, color: Colors.white38, fontWeight: FontWeight.w500,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  ADMIN HOMEPAGE
// ════════════════════════════════════════════════════════════════
class AdminHomepage extends StatefulWidget {
  const AdminHomepage({super.key});

  @override
  State<AdminHomepage> createState() => _AdminHomepageState();
}

class _AdminHomepageState extends State<AdminHomepage> {
  int _tab = 0;

  // live counts
  Stream<int> _count(String col) => FirebaseFirestore.instance
      .collection(col)
      .snapshots()
      .map((s) => s.docs.length);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F3FB),
      appBar: AppBar(
        backgroundColor: C.navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: C.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Admin Panel',
            style: GoogleFonts.playfairDisplay(
              color: C.gold, fontSize: 20, fontWeight: FontWeight.w800,
            )),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: C.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: C.gold.withOpacity(0.35)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.verified_user_outlined, color: C.gold, size: 12),
              const SizedBox(width: 5),
              Text('Admin', style: GoogleFonts.inter(
                  fontSize: 11, color: C.gold, fontWeight: FontWeight.w700)),
            ]),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: C.gold.withOpacity(0.2)),
        ),
      ),
      body: Column(
        children: [
          // ── tab bar ────────────────────────────────────────────
          Container(
            color: C.navy,
            child: Row(
              children: [
                _AdminTab(label: 'Overview',   index: 0, current: _tab, onTap: (i) => setState(() => _tab = i)),
                _AdminTab(label: 'Staff',      index: 1, current: _tab, onTap: (i) => setState(() => _tab = i)),
                _AdminTab(label: 'Executives', index: 2, current: _tab, onTap: (i) => setState(() => _tab = i)),
                _AdminTab(label: 'Add Staff',  index: 3, current: _tab, onTap: (i) => setState(() => _tab = i)),
              ],
            ),
          ),

          // ── tab content ────────────────────────────────────────
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: [
                _OverviewTab(count: _count),
                const _StaffListTab(),
                const _ExecutivesListTab(),
                const AddStaff(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTab extends StatelessWidget {
  final String label;
  final int index, current;
  final void Function(int) onTap;
  const _AdminTab({required this.label, required this.index,
    required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? C.gold : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: active ? C.gold : Colors.white38,
              )),
        ),
      ),
    );
  }
}

// ── Tab 0: Overview ───────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final Stream<int> Function(String) count;
  const _OverviewTab({required this.count});

  @override
  Widget build(BuildContext context) {
    final cards = [
      (Icons.people_outline,         'Total Students',     'students',    const Color(0xFF1565C0)),
      (Icons.star_outline,           'Total Executives',   'Eexecutives', const Color(0xFFC9A84C)),
      (Icons.history_edu_outlined,   'Total Staff',        'staff',       const Color(0xFF2E7D32)),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 4),

        // ── welcome ──────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: C.navy,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.gold.withOpacity(0.2)),
          ),
          child: Row(children: [
            const Icon(Icons.admin_panel_settings_outlined, color: C.gold, size: 32),
            const SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome, Admin 👋',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 17, fontWeight: FontWeight.w800, color: C.white,
                    )),
                const SizedBox(height: 4),
                Text('Here\'s a live overview of your SRC platform.',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
              ],
            )),
          ]),
        ),
        const SizedBox(height: 20),

        Text('Live Statistics',
            style: GoogleFonts.inter(
              fontSize: 11, fontWeight: FontWeight.w700,
              color: const Color(0xFF6B7A99), letterSpacing: 1.4,
            )),
        const SizedBox(height: 12),

        // ── stat cards ───────────────────────────────────────────
        ...cards.map((c) {
          final (icon, label, collection, color) = c;
          return StreamBuilder<int>(
            stream: count(collection),
            builder: (_, snap) => _AdminStatCard(
              icon: icon, label: label,
              value: snap.hasData ? '${snap.data}' : '…',
              color: color,
            ),
          );
        }),

        const SizedBox(height: 8),

        // fixed dues card
        _AdminStatCard(
          icon: Icons.payment_outlined,
          label: 'Annual SRC Dues',
          value: 'GHS 50',
          color: const Color(0xFF6A1B9A),
        ),

        const SizedBox(height: 24),
        Text('Quick Admin Actions',
            style: GoogleFonts.inter(
              fontSize: 11, fontWeight: FontWeight.w700,
              color: const Color(0xFF6B7A99), letterSpacing: 1.4,
            )),
        const SizedBox(height: 12),
        _AdminActionGrid(),
      ],
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _AdminStatCard({required this.icon, required this.label,
    required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x1A0A1628)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(label,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7A99)))),
        Text(value,
            style: GoogleFonts.playfairDisplay(
              fontSize: 22, fontWeight: FontWeight.w800, color: C.navy,
            )),
      ]),
    );
  }
}

class _AdminActionGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.person_add_outlined,    'Add Staff',      () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AddStaff()))),
      (Icons.person_add_outlined,    'Add Executive',      () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const Executives()))),

    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12, mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: actions.map((a) {
        final (icon, label, onTap) = a;
        return GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x1A0A1628)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: C.gold, size: 28),
                const SizedBox(height: 8),
                Text(label, style: GoogleFonts.inter(
                    fontSize: 13, fontWeight: FontWeight.w600, color: C.navy)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Tab 1: Full Staff List ────────────────────────────────────────────────
class _StaffListTab extends StatefulWidget {
  const _StaffListTab();

  @override
  State<_StaffListTab> createState() => _StaffListTabState();
}

class _StaffListTabState extends State<_StaffListTab> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x1A0A1628)),
            ),
            child: TextField(
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
              style: GoogleFonts.inter(fontSize: 14, color: C.navy),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                hintText: 'Search staff…',
                hintStyle: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7A99)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF6B7A99), size: 20),
              ),
            ),
          ),
        ),

        // list
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('staff').snapshots(),
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: C.gold, strokeWidth: 2));
              }
              var docs = snap.data?.docs ?? [];
              if (_search.isNotEmpty) {
                docs = docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  return (data['name'] ?? '').toString().toLowerCase().contains(_search) ||
                      (data['department'] ?? '').toString().toLowerCase().contains(_search) ||
                      (data['role'] ?? '').toString().toLowerCase().contains(_search);
                }).toList();
              }

              if (docs.isEmpty) {
                return Center(child: Text('No staff found.',
                    style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7A99))));
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  return _AdminStaffCard(data: data, docId: docs[i].id);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AdminStaffCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  const _AdminStaffCard({required this.data, required this.docId});

  Uint8List? _imageBytes() {
    final img = data['image'];
    if (img == null || (img as String).isEmpty) return null;
    try { return base64Decode(img); } catch (_) { return null; }
  }

  String get _initials {
    final n = (data['name'] ?? '') as String;
    final parts = n.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  bool get _isActive => (data['status'] ?? '').toString().toLowerCase() == 'active';

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove Staff',
            style: GoogleFonts.playfairDisplay(
                fontSize: 17, fontWeight: FontWeight.w700, color: C.navy)),
        content: Text(
            'Are you sure you want to remove ${data['name'] ?? 'this staff member'}?',
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7A99), height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF6B7A99)))),
          TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await FirebaseFirestore.instance.collection('staff').doc(docId).delete();
              },
              child: Text('Remove',
                  style: GoogleFonts.inter(color: Colors.red.shade600, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _imageBytes();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x1A0A1628)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          // avatar
          Container(
            width: 48, height: 48,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: C.navy),
            child: ClipOval(
              child: bytes != null
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : Center(child: Text(_initials,
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 16, fontWeight: FontWeight.w800, color: C.gold))),
            ),
          ),
          const SizedBox(width: 12),

          // info
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data['name'] ?? '—',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: C.navy)),
              const SizedBox(height: 2),
              Text('${data['role'] ?? '—'} · ${data['department'] ?? '—'}',
                  style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF6B7A99))),
              if ((data['gmail'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(data['gmail'],
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF6B7A99))),
              ],
            ],
          )),

          // status + delete
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _isActive ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: _isActive ? Colors.green.shade300 : Colors.red.shade300),
                ),
                child: Text(data['status'] ?? '—',
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700,
                        color: _isActive ? Colors.green.shade700 : Colors.red.shade700)),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => _confirmDelete(context),
                child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

// ── Tab 2: Executives List ────────────────────────────────────────────────
class _ExecutivesListTab extends StatelessWidget {
  const _ExecutivesListTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('Eexecutives').snapshots(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: C.gold, strokeWidth: 2));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text('No executives found.',
              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7A99))));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _AdminExecCard(data: data, docId: docs[i].id);
          },
        );
      },
    );
  }
}

class _AdminExecCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  const _AdminExecCard({required this.data, required this.docId});

  String get _initials {
    final n = (data['fullname'] ?? '') as String;
    final parts = n.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove Executive',
            style: GoogleFonts.playfairDisplay(
                fontSize: 17, fontWeight: FontWeight.w700, color: C.navy)),
        content: Text(
            'Remove ${data['fullname'] ?? 'this executive'} from the registry?',
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7A99), height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.inter(color: const Color(0xFF6B7A99)))),
          TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await FirebaseFirestore.instance.collection('Eexecutives').doc(docId).delete();
              },
              child: Text('Remove',
                  style: GoogleFonts.inter(color: Colors.red.shade600, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x1A0A1628)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: C.navy),
            child: Center(child: Text(_initials,
                style: GoogleFonts.playfairDisplay(
                    fontSize: 16, fontWeight: FontWeight.w800, color: C.gold))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data['fullname'] ?? '—',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: C.navy)),
              const SizedBox(height: 2),
              Text(data['position'] ?? '—',
                  style: GoogleFonts.inter(fontSize: 11, color: C.gold, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${data['department'] ?? '—'} · ${data['class'] ?? '—'}',
                  style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF6B7A99))),
            ],
          )),
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
          ),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  ALL UNCHANGED WIDGETS BELOW
// ════════════════════════════════════════════════════════════════
class _HomeBody extends StatelessWidget {
  final List<_Dept> departments;
  final void Function(int) onNavigate;
  const _HomeBody({required this.departments, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _GreetingBanner(),
        const _SectionLabel('SRC at a Glance'),
        _LiveStatsGrid(),
        const _SectionLabel('Quick Actions'),
        _QuickActions(onNavigate: onNavigate),
        const _SectionLabel('Departments'),
        _DeptGrid(departments: departments),
        const _SectionLabel('Latest Announcement'),
        const _AnnouncementCard(),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _LiveStatsGrid extends StatelessWidget {
  const _LiveStatsGrid();

  Stream<int> _count(String collection) => FirebaseFirestore.instance
      .collection(collection).snapshots().map((s) => s.docs.length);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GridView.count(
        crossAxisCount: 2, shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
        children: [
          StreamBuilder<int>(
            stream: _count('Students'),
            builder: (_, snap) => _StatCard(icon: Icons.people_outline,
                value: snap.hasData ? '${snap.data}' : '…', label: 'Total Students'),
          ),
          StreamBuilder<int>(
            stream: _count('Eexecutives'),
            builder: (_, snap) => _StatCard(icon: Icons.star_outline,
                value: snap.hasData ? '${snap.data}' : '…', label: 'Current Executives'),
          ),
          const _StatCard(icon: Icons.payment_outlined, value: 'GHS 50', label: 'Annual Dues'),
          StreamBuilder<int>(
            stream: _count('staff'),
            builder: (_, snap) => _StatCard(icon: Icons.history_edu_outlined,
                value: snap.hasData ? '${snap.data}' : '…', label: 'Staffs'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _StatCard({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.gold.withOpacity(0.2))),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: C.gold, size: 22),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: GoogleFonts.playfairDisplay(
                  fontSize: 22, fontWeight: FontWeight.w800, color: C.gold)),
              Text(label, style: GoogleFonts.inter(
                  fontSize: 11, color: Colors.white54, height: 1.3)),
            ]),
          ]),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final void Function(int) onNavigate;
  const _QuickActions({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.people_outline, 'Executives', 1),
      (Icons.how_to_vote_outlined, 'Elections', 2),
      (Icons.payment_outlined, 'Pay Dues', 3),
      (Icons.contact_mail_outlined, 'Contact', 4),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: actions.map((a) {
          final (icon, label, navIndex) = a;
          return _ActionChip(icon: icon, label: label, onTap: () => onNavigate(navIndex));
        }).toList(),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionChip({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(width: 60, height: 60,
            decoration: BoxDecoration(color: C.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.divider)),
            child: Icon(icon, color: C.gold, size: 26)),
        const SizedBox(height: 6),
        Text(label, style: GoogleFonts.inter(
            fontSize: 11, fontWeight: FontWeight.w600, color: C.navy)),
      ]),
    );
  }
}

class _Dept {
  final String name;
  final IconData icon;
  final Color accent;
  const _Dept(this.name, this.icon, this.accent);
}

class _DeptGrid extends StatelessWidget {
  final List<_Dept> departments;
  const _DeptGrid({required this.departments});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GridView.count(
        crossAxisCount: 3, shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.1,
        children: departments.map((d) => _DeptCard(dept: d)).toList(),
      ),
    );
  }
}

class _DeptCard extends StatelessWidget {
  final _Dept dept;
  const _DeptCard({required this.dept});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context, isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _DeptStaffSheet(dept: dept),
      ),
      child: Container(
        decoration: BoxDecoration(color: C.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.divider)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 40, height: 40,
              decoration: BoxDecoration(
                  color: dept.accent.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(dept.icon, color: dept.accent, size: 20)),
          const SizedBox(height: 7),
          Text(dept.name, textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700,
                  color: C.navy, height: 1.2)),
        ]),
      ),
    );
  }
}

class _DeptStaffSheet extends StatelessWidget {
  final _Dept dept;
  const _DeptStaffSheet({required this.dept});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7, minChildSize: 0.4, maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(color: Color(0xFFF8F5F0),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('staff')
              .where('department', isEqualTo: dept.name).snapshots(),
          builder: (ctx, snap) {
            final docs = snap.data?.docs ?? [];
            return CustomScrollView(controller: scrollCtrl, slivers: [
              SliverToBoxAdapter(child: Column(children: [
                Center(child: Container(width: 40, height: 4,
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(color: Colors.black12,
                        borderRadius: BorderRadius.circular(2)))),
                Container(width: double.infinity, color: C.navy,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Row(children: [
                    Container(width: 46, height: 46,
                        decoration: BoxDecoration(color: dept.accent.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: dept.accent.withOpacity(0.5))),
                        child: Icon(dept.icon, color: dept.accent, size: 22)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(dept.name, style: GoogleFonts.playfairDisplay(
                          fontSize: 18, fontWeight: FontWeight.w800, color: C.white)),
                      Text(snap.connectionState == ConnectionState.waiting
                          ? 'Loading…' : '${docs.length} staff member${docs.length == 1 ? '' : 's'}',
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
                    ])),
                    IconButton(icon: const Icon(Icons.close, color: Colors.white54),
                        onPressed: () => Navigator.pop(context)),
                  ]),
                ),
              ])),
              if (snap.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(child: Center(
                    child: CircularProgressIndicator(color: C.gold, strokeWidth: 2))),
              if (snap.connectionState != ConnectionState.waiting && docs.isEmpty)
                SliverFillRemaining(child: Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.people_outline, color: Colors.black12, size: 56),
                  const SizedBox(height: 14),
                  Text('No staff in this department yet.',
                      style: GoogleFonts.inter(fontSize: 14, color: Colors.black38)),
                ]))),
              if (docs.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  sliver: SliverList(delegate: SliverChildBuilderDelegate(
                        (_, i) {
                      final data = docs[i].data() as Map<String, dynamic>;
                      return _StaffCard(data: data, accent: dept.accent, index: i);
                    }, childCount: docs.length,
                  )),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

class _StaffCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final Color accent;
  final int index;
  const _StaffCard({required this.data, required this.accent, required this.index});

  Uint8List? _imageBytes() {
    final img = data['image'];
    if (img == null || (img as String).isEmpty) return null;
    try { return base64Decode(img); } catch (_) { return null; }
  }

  String get _initials {
    final n = (data['name'] ?? '') as String;
    final parts = n.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  bool get _isActive => (data['status'] ?? '').toString().toLowerCase() == 'active';

  @override
  Widget build(BuildContext context) {
    final bytes = _imageBytes();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x1A0A1628)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 2))]),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(width: 52, height: 52,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent,
                  border: Border.all(color: accent.withOpacity(0.3), width: 2)),
              child: ClipOval(child: bytes != null
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : Center(child: Text(_initials, style: GoogleFonts.playfairDisplay(
                  fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white))))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data['name'] ?? '—', style: GoogleFonts.inter(
                fontSize: 15, fontWeight: FontWeight.w700, color: C.navy)),
            const SizedBox(height: 3),
            Text(data['role'] ?? '—', style: GoogleFonts.inter(
                fontSize: 12, color: const Color(0xFF6B7A99))),
            if ((data['phone'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF6B7A99)),
                const SizedBox(width: 4),
                Text(data['phone'], style: GoogleFonts.inter(
                    fontSize: 12, color: const Color(0xFF6B7A99))),
              ]),
            ],
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _isActive ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _isActive ? Colors.green.shade300 : Colors.red.shade300),
            ),
            child: Text(data['status'] ?? '—', style: GoogleFonts.inter(
                fontSize: 11, fontWeight: FontWeight.w600,
                color: _isActive ? Colors.green.shade700 : Colors.red.shade700)),
          ),
        ]),
      ),
    );
  }
}

class _GreetingBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, color: C.navy,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(color: C.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: C.gold.withOpacity(0.35))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.verified_user_outlined, color: C.gold, size: 13),
            const SizedBox(width: 6),
            Text('OFFICIAL STUDENT BODY', style: GoogleFonts.inter(
                fontSize: 10, fontWeight: FontWeight.w700,
                color: C.goldLight, letterSpacing: 1.2)),
          ]),
        ),
        const SizedBox(height: 14),
        Text('Hello 👋', style: GoogleFonts.inter(
            fontSize: 14, color: Colors.white60, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        RichText(text: TextSpan(
          style: GoogleFonts.playfairDisplay(fontSize: 28,
              fontWeight: FontWeight.w900, color: C.white, height: 1.2),
          children: const [
            TextSpan(text: 'Welcome to\n'),
            TextSpan(text: 'Potsec ', style: TextStyle(color: C.gold)),
            TextSpan(text: 'SRC'),
          ],
        )),
        const SizedBox(height: 10),
        Text('Representing the voice of every student — promoting welfare, leadership & academic excellence.',
            style: GoogleFonts.inter(fontSize: 13, color: Colors.white54, height: 1.6)),
      ]),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(children: [
        Container(width: 3, height: 16, color: C.gold,
            margin: const EdgeInsets.only(right: 8)),
        Text(text, style: GoogleFonts.inter(
            fontSize: 14, fontWeight: FontWeight.w700, color: C.navy)),
      ]),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(shape: BoxShape.circle,
            color: C.gold.withOpacity(0.15),
            border: Border.all(color: C.gold.withOpacity(0.4))),
        child: ClipOval(child: Image.asset('assets/image/logo.JPG', fit: BoxFit.cover)),
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Container(
        decoration: BoxDecoration(color: C.navyLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.gold.withOpacity(0.2))),
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: C.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: C.gold.withOpacity(0.3))),
              child: Text('ELECTIONS', style: GoogleFonts.inter(fontSize: 10,
                  fontWeight: FontWeight.w700, color: C.goldLight, letterSpacing: 1.0)),
            ),
            const Spacer(),
            Text('June 22, 2026', style: GoogleFonts.inter(fontSize: 11, color: Colors.white38)),
          ]),
          const SizedBox(height: 10),
          Text('SRC Election 2026 — Nominations Open August 1st',
              style: GoogleFonts.playfairDisplay(fontSize: 16,
                  fontWeight: FontWeight.w700, color: C.white, height: 1.3)),
          const SizedBox(height: 6),
          Text('All eligible students are invited to register to vote or submit nomination forms at the SRC Secretariat.',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white54, height: 1.55)),
          const SizedBox(height: 14),
          Row(children: [
            const Icon(Icons.calendar_today_outlined, color: C.gold, size: 13),
            const SizedBox(width: 5),
            Text('Voting: 15 Sep 2026',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
            const Spacer(),
            Text('Read more →', style: GoogleFonts.inter(
                fontSize: 13, fontWeight: FontWeight.w600, color: C.gold)),
          ]),
        ]),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF1A2E4A), width: 0.5))),
      child: BottomNavigationBar(
        currentIndex: currentIndex, onTap: onTap,
        backgroundColor: C.navy, selectedItemColor: C.gold,
        unselectedItemColor: Colors.white38, type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 10),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people), label: 'Executives'),
          BottomNavigationBarItem(icon: Icon(Icons.how_to_vote_outlined),
              activeIcon: Icon(Icons.how_to_vote), label: 'Elections'),
          BottomNavigationBarItem(icon: Icon(Icons.payment_outlined),
              activeIcon: Icon(Icons.payment), label: 'Dues'),
          BottomNavigationBarItem(icon: Icon(Icons.contact_mail_outlined),
              activeIcon: Icon(Icons.contact_mail), label: 'Contact'),
        ],
      ),
    );
  }
}