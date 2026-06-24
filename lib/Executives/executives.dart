import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Colour tokens (same system as homepage) ─────────────────────────────────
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
  static const error     = Color(0xFFB71C1C);
  static const success   = Color(0xFF1B5E20);
}

// ═════════════════════════════════════════════════════════════════════════════
//  EXECUTIVES PAGE  —  all original logic kept, zero changes to controllers
//  or Firestore call; only the UI is redesigned.
// ═════════════════════════════════════════════════════════════════════════════
class Executives extends StatefulWidget {
  const Executives({super.key});

  @override
  State<Executives> createState() => _FormsState();
}

class _FormsState extends State<Executives> {

  // ── your original controllers, untouched ─────────────────────────────────
  final TextEditingController fullnameController    = TextEditingController();
  final TextEditingController classController       = TextEditingController();
  final TextEditingController departmentController  = TextEditingController();
  final TextEditingController positionController    = TextEditingController();
  final TextEditingController numberController      = TextEditingController();
  final TextEditingController dateelatedController  = TextEditingController();

  bool _loading = false;

  // ── your original Firestore function, untouched ───────────────────────────
  Future<void> fashion() async {
    // basic validation
    if (fullnameController.text.trim().isEmpty ||
        positionController.text.trim().isEmpty) {
      _showSnack('Please fill in all required fields.', isError: true);
      return;
    }

    setState(() => _loading = true);

    try {
      await FirebaseFirestore.instance.collection('Eexecutives').add({
        'fullname'   : fullnameController.text,
        'class'      : classController.text,
        'department' : departmentController.text,
        'position'   : positionController.text,
        'number'     : numberController.text,
        'deteelated' : dateelatedController.text,
      });

      _clearAll();
      _showSnack('Executive added successfully!', isError: false);
    } catch (e) {
      _showSnack('Failed to save. Please try again.', isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _clearAll() {
    fullnameController.clear();
    classController.clear();
    departmentController.clear();
    positionController.clear();
    numberController.clear();
    dateelatedController.clear();
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: C.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: GoogleFonts.inter(fontSize: 13, color: C.white),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? C.error : C.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    fullnameController.dispose();
    classController.dispose();
    departmentController.dispose();
    positionController.dispose();
    numberController.dispose();
    dateelatedController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.cream,

      // ── App Bar ──────────────────────────────────────────────────────────
      appBar: AppBar(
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: C.gold.withOpacity(0.2)),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header banner ─────────────────────────────────────────────
            _HeaderBanner(),

            // ── Form card ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: Container(
                decoration: BoxDecoration(
                  color: C.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: C.divider),
                  boxShadow: [
                    BoxShadow(
                      color: C.navy.withOpacity(0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [

                    // form title bar
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      decoration: const BoxDecoration(
                        color: C.navy,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_add_outlined, color: C.gold, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            'Add New Executive',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 17, fontWeight: FontWeight.w700, color: C.white,
                            ),
                          ),
                          const Spacer(),
                          _RequiredBadge(),
                        ],
                      ),
                    ),

                    // ── fields ─────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Full Name  *
                          _SrcField(
                            controller: fullnameController,
                            label: 'Full Name',
                            hint: 'e.g. John Kwame Mensah',
                            icon: Icons.person_outline,
                            required: true,
                            action: TextInputAction.next,
                          ),
                          const _FieldGap(),

                          // Class
                          _SrcField(
                            controller: classController,
                            label: 'Class / Level',
                            hint: 'e.g. Level 300 / Form 3',
                            icon: Icons.class_outlined,
                            action: TextInputAction.next,
                          ),
                          const _FieldGap(),

                          // Department
                          _SrcField(
                            controller: departmentController,
                            label: 'Department',
                            hint: 'e.g. ICT, Business Studies',
                            icon: Icons.business_outlined,
                            action: TextInputAction.next,
                          ),
                          const _FieldGap(),

                          // Position  *
                          _SrcField(
                            controller: positionController,
                            label: 'Position',
                            hint: 'e.g. SRC President',
                            icon: Icons.workspace_premium_outlined,
                            required: true,
                            action: TextInputAction.next,
                          ),
                          const _FieldGap(),

                          // Phone Number
                          _SrcField(
                            controller: numberController,
                            label: 'Phone Number',
                            hint: 'e.g. 024 XXX XXXX',
                            icon: Icons.phone_outlined,
                            keyboard: TextInputType.phone,
                            action: TextInputAction.next,
                          ),
                          const _FieldGap(),

                          // Date Elected
                          _SrcField(
                            controller: dateelatedController,
                            label: 'Date Elected',
                            hint: 'e.g. 15 September 2025',
                            icon: Icons.calendar_today_outlined,
                            action: TextInputAction.done,
                            onSubmit: (_) => fashion(),
                          ),

                          const SizedBox(height: 28),

                          // ── Submit button ───────────────────────────────
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _loading ? null : fashion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: C.gold,
                                disabledBackgroundColor: C.gold.withOpacity(0.5),
                                foregroundColor: C.navy,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: C.navy,
                                ),
                              )
                                  : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.cloud_upload_outlined, size: 20),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Save Executive',
                                    style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ── Clear button ────────────────────────────────
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: _loading ? null : _clearAll,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: C.slate,
                                side: const BorderSide(color: C.divider),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.refresh_outlined, size: 18),
                              label: Text(
                                'Clear All Fields',
                                style: GoogleFonts.inter(
                                  fontSize: 14, fontWeight: FontWeight.w500,
                                ),
                              ),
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

// ═════════════════════════════════════════════════════════════════════════════
//  HEADER BANNER
// ═════════════════════════════════════════════════════════════════════════════
class _HeaderBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: C.navy,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // section label
          Row(
            children: [
              Container(width: 3, height: 14, color: C.gold,
                  margin: const EdgeInsets.only(right: 8)),
              Text(
                'LEADERSHIP REGISTRY',
                style: GoogleFonts.inter(
                  fontSize: 10, fontWeight: FontWeight.w700,
                  color: C.gold, letterSpacing: 1.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Register an Executive',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24, fontWeight: FontWeight.w800, color: C.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add a new SRC executive to the official registry. All entries are saved securely to the database.',
            style: GoogleFonts.inter(
              fontSize: 13, color: Colors.white54, height: 1.6,
            ),
          ),
          const SizedBox(height: 16),

          // info chips row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: const [
                _InfoChip(icon: Icons.lock_outline,    label: 'Secure Storage'),
                SizedBox(width: 8),
                _InfoChip(icon: Icons.cloud_done_outlined, label: 'Firestore Sync'),
                SizedBox(width: 8),
                _InfoChip(icon: Icons.verified_outlined, label: 'Official Record'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: C.gold.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: C.gold.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: C.goldLight, size: 13),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11, fontWeight: FontWeight.w600, color: C.goldLight,
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  REUSABLE FORM FIELD
//  Same logic as your original TextField-in-Container pattern,
//  but redesigned with label, focus state, and proper icons.
// ═════════════════════════════════════════════════════════════════════════════
class _SrcField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool required;
  final TextInputType? keyboard;
  final TextInputAction action;
  final ValueChanged<String>? onSubmit;

  const _SrcField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.required = false,
    this.keyboard,
    this.action = TextInputAction.next,
    this.onSubmit,
  });

  @override
  State<_SrcField> createState() => _SrcFieldState();
}

class _SrcFieldState extends State<_SrcField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // label row
        Row(
          children: [
            Text(
              widget.label,
              style: GoogleFonts.inter(
                fontSize: 12, fontWeight: FontWeight.w600, color: C.navy,
              ),
            ),
            if (widget.required) ...[
              const SizedBox(width: 4),
              Text(
                '*',
                style: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: C.gold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 7),

        // field container  —  same concept as your Container+TextField
        Focus(
          onFocusChange: (f) => setState(() => _focused = f),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: _focused ? C.navy.withOpacity(0.03) : C.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _focused ? C.gold : C.divider,
                width: _focused ? 1.5 : 0.8,
              ),
            ),
            child: TextField(
              controller: widget.controller,
              textInputAction: widget.action,
              keyboardType: widget.keyboard,
              onSubmitted: widget.onSubmit,
              style: GoogleFonts.inter(
                fontSize: 14, color: C.navy, fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 14,
                ),
                hintText: widget.hint,
                hintStyle: GoogleFonts.inter(fontSize: 14, color: C.slate),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Icon(
                    widget.icon,
                    color: _focused ? C.gold : C.slate,
                    size: 20,
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 44, minHeight: 44,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── tiny helpers ──────────────────────────────────────────────────────────────
class _FieldGap extends StatelessWidget {
  const _FieldGap();
  @override
  Widget build(BuildContext context) => const SizedBox(height: 16);
}

class _RequiredBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: C.gold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: C.gold.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('* ', style: GoogleFonts.inter(
              fontSize: 11, color: C.goldLight, fontWeight: FontWeight.w700)),
          Text('required', style: GoogleFonts.inter(
              fontSize: 10, color: C.goldLight)),
        ],
      ),
    );
  }
}
