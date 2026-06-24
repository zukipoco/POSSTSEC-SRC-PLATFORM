import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:potsecsrcplatform/elections/register.dart';

const _navy      = Color(0xFF0D1B2A);
const _navyLight = Color(0xFF122233);
const _gold      = Color(0xFFC9A84C);
const _goldLight = Color(0xFFE0C068);
const _white     = Color(0xFFFFFFFF);

class ElectionsPage extends StatelessWidget {
  const ElectionsPage({super.key});

  void _showPinDialog(BuildContext context) {
    final pinController = TextEditingController();
    bool hasError = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: _navyLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: _gold.withOpacity(0.3)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _gold.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_outline, color: _gold, size: 28),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      'Enter PIN',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enter your 4-digit PIN to proceed',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // PIN field
                    TextField(
                      controller: pinController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _white,
                        letterSpacing: 8,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '● ● ● ●',
                        hintStyle: GoogleFonts.inter(
                          color: Colors.white24,
                          fontSize: 18,
                          letterSpacing: 6,
                        ),
                        errorText: hasError ? 'Incorrect PIN. Try again.' : null,
                        errorStyle: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.redAccent,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: _gold.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: _gold, width: 1.5),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.redAccent),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                        ),
                        filled: true,
                        fillColor: _navy,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onChanged: (_) {
                        if (hasError) setState(() => hasError = false);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Buttons
                    Row(
                      children: [
                        // Cancel
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: _gold.withOpacity(0.3)),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white54,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Confirm
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (pinController.text.trim() == '2060') {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RegisterElections(),
                                  ),
                                );
                              } else {
                                setState(() => hasError = true);
                                pinController.clear();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _gold,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Confirm',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _navy,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ── header banner ─────────────────────────────────────
        Container(
          width: double.infinity,
          color: _navy,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Badge(label: 'ELECTIONS 2026'),
              const SizedBox(height: 14),
              Text(
                'SRC Elections',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28, fontWeight: FontWeight.w900, color: _white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Exercise your democratic right. Every vote shapes our future.',
                style: GoogleFonts.inter(
                  fontSize: 13, color: Colors.white54, height: 1.6,
                ),
              ),
            ],
          ),
        ),

        // ── timeline ──────────────────────────────────────────
        _SectionLabel('Key Dates'),
        const _Timeline(),

        // ── candidates teaser ─────────────────────────────────
        _SectionLabel('Positions Up for Election'),
        _PositionsGrid(),

        // ── CTA card ──────────────────────────────────────────
        _SectionLabel('Get Involved'),
        GestureDetector(
          onTap: () => _showPinDialog(context),  // ← PIN gate here
          child: const _CtaCard(
            icon: Icons.how_to_reg_outlined,
            title: 'Register to Vote',
            subtitle: 'Ensure your name is on the electoral roll before Aug 31.',
            actionLabel: 'Register Now',
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

// ── timeline items ────────────────────────────────────────────
class _Timeline extends StatelessWidget {
  const _Timeline();

  static const _items = [
    ('Aug 1',  'Nominations open',   true),
    ('Aug 31', 'Nomination deadline',false),
    ('Sep 5',  'Vetting & approval', false),
    ('Sep 15', 'Voting day',         false),
    ('Sep 17', 'Results announced',  false),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        children: List.generate(_items.length, (i) {
          final (date, label, active) = _items[i];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 14, height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? _gold : Colors.grey.shade300,
                      border: Border.all(
                        color: active ? _gold : Colors.grey.shade400, width: 2,
                      ),
                    ),
                  ),
                  if (i < _items.length - 1)
                    Container(width: 2, height: 36, color: Colors.grey.shade300),
                ],
              ),
              const SizedBox(width: 14),
              Padding(
                padding: const EdgeInsets.only(top: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: active ? _gold : Colors.grey.shade500,
                      ),
                    ),
                    Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 13, color: _navy, height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ── positions grid ────────────────────────────────────────────
class _PositionsGrid extends StatelessWidget {
  final _positions = const [
    (Icons.account_circle_outlined, 'President'),
    (Icons.people_alt_outlined,     'Vice President'),
    (Icons.edit_outlined,           'Secretary'),
    (Icons.monetization_on_outlined,'Financial Sec.'),
    (Icons.campaign_outlined,       'PRO'),
    (Icons.sports_outlined,         'Sports Director'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.05,
        children: _positions.map((p) {
          final (icon, title) = p;
          return Container(
            decoration: BoxDecoration(
              color: _navyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gold.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: _gold, size: 26),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: _white, height: 1.2,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── CTA card ─────────────────────────────────────────────────
class _CtaCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle, actionLabel;
  const _CtaCard({
    required this.icon, required this.title,
    required this.subtitle, required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: _navyLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _gold.withOpacity(0.25)),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: _gold.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _gold, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w700, color: _white,
                      )),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.white54, height: 1.4,
                      )),
                  const SizedBox(height: 10),
                  Text(
                    actionLabel,
                    style: GoogleFonts.inter(
                      fontSize: 13, fontWeight: FontWeight.w700, color: _gold,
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
}

// ── shared helpers ────────────────────────────────────────────
class _Badge extends StatelessWidget {
  final String label;
  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _gold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _gold.withOpacity(0.35)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: _goldLight, letterSpacing: 1.2,
        ),
      ),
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
      child: Row(
        children: [
          Container(
            width: 3, height: 16, color: _gold,
            margin: const EdgeInsets.only(right: 8),
          ),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14, fontWeight: FontWeight.w700, color: _navy,
            ),
          ),
        ],
      ),
    );
  }
}