import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _navy      = Color(0xFF0D1B2A);
const _navyLight = Color(0xFF122233);
const _gold      = Color(0xFFC9A84C);
const _goldLight = Color(0xFFE0C068);
const _white     = Color(0xFFFFFFFF);

class DuesPage extends StatelessWidget {
  const DuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ── header ────────────────────────────────────────────
        Container(
          width: double.infinity,
          color: _navy,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Badge(label: 'STUDENT DUES'),
              const SizedBox(height: 14),
              Text(
                'Pay Your Dues',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28, fontWeight: FontWeight.w900, color: _white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Stay in good standing. Your dues fund SRC programmes and student welfare.',
                style: GoogleFonts.inter(
                  fontSize: 13, color: Colors.white54, height: 1.6,
                ),
              ),
            ],
          ),
        ),

        // ── summary card ──────────────────────────────────────
        _SectionLabel('Your Status'),
        _StatusCard(),

        // ── fee breakdown ─────────────────────────────────────
        _SectionLabel('Fee Breakdown'),
        _FeeBreakdown(),

        // ── payment methods ───────────────────────────────────
        _SectionLabel('How to Pay'),
        _PaymentMethods(),

        const SizedBox(height: 32),
      ],
    );
  }
}

// ── status card ───────────────────────────────────────────────
class _StatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: _navyLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _gold.withOpacity(0.25)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_outlined,
                      color: Colors.orange, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Pending',
                        style: GoogleFonts.inter(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: _white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Academic Year 2025/2026',
                        style: GoogleFonts.inter(
                          fontSize: 12, color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xFF1A2E4A)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Amount Due',
                    style: GoogleFonts.inter(
                      fontSize: 13, color: Colors.white54,
                    )),
                Text(
                  'GHS 50.00',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 22, fontWeight: FontWeight.w800, color: _gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _navy,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Pay Now',
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── fee breakdown ─────────────────────────────────────────────
class _FeeBreakdown extends StatelessWidget {
  static const _items = [
    ('Annual SRC Dues',   'GHS 30.00'),
    ('Welfare Fund',      'GHS 10.00'),
    ('Sports Levy',       'GHS 5.00'),
    ('Newsletter',        'GHS 5.00'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: _navyLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _gold.withOpacity(0.2)),
        ),
        child: Column(
          children: List.generate(_items.length, (i) {
            final (label, amount) = _items[i];
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(label,
                          style: GoogleFonts.inter(
                            fontSize: 13, color: Colors.white70,
                          )),
                      Text(amount,
                          style: GoogleFonts.inter(
                            fontSize: 13, fontWeight: FontWeight.w700, color: _gold,
                          )),
                    ],
                  ),
                ),
                if (i < _items.length - 1)
                  const Divider(height: 0, color: Color(0xFF1A2E4A)),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ── payment methods ───────────────────────────────────────────
class _PaymentMethods extends StatelessWidget {
  static const _methods = [
    (Icons.phone_android_outlined, 'Mobile Money',   'Pay via MTN, Telecel or AirtelTigo MoMo'),
    (Icons.account_balance_outlined,'Bank Transfer',  'Pay into the SRC Fidelity account'),
    (Icons.storefront_outlined,    'Secretariat',    'Walk in and pay in person Mon–Fri'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _methods.map((m) {
          final (icon, title, desc) = m;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: _navyLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _gold.withOpacity(0.15)),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: _gold.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: _gold, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: GoogleFonts.inter(
                            fontSize: 13, fontWeight: FontWeight.w700, color: _white,
                          )),
                      const SizedBox(height: 3),
                      Text(desc,
                          style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.white54, height: 1.4,
                          )),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
              ],
            ),
          );
        }).toList(),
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