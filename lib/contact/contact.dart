import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _navy      = Color(0xFF0D1B2A);
const _navyLight = Color(0xFF122233);
const _gold      = Color(0xFFC9A84C);
const _goldLight = Color(0xFFE0C068);
const _white     = Color(0xFFFFFFFF);

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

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
              _Badge(label: 'GET IN TOUCH'),
              const SizedBox(height: 14),
              Text(
                'Contact Us',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28, fontWeight: FontWeight.w900, color: _white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We\'re here to help. Reach the SRC through any of the channels below.',
                style: GoogleFonts.inter(
                  fontSize: 13, color: Colors.white54, height: 1.6,
                ),
              ),
            ],
          ),
        ),

        // ── contact channels ──────────────────────────────────
        _SectionLabel('Contact Channels'),
        _ContactChannels(),

        // ── office hours ──────────────────────────────────────
        _SectionLabel('Office Hours'),
        _OfficeHours(),

        // ── send message form ─────────────────────────────────
        _SectionLabel('Send a Message'),
        const _MessageForm(),

        const SizedBox(height: 32),
      ],
    );
  }
}

// ── contact channels ──────────────────────────────────────────
class _ContactChannels extends StatelessWidget {
  static const _channels = [
    (Icons.phone_outlined,        'Phone',     '+233 59 106 0160'),
    (Icons.email_outlined,        'Email',     'src@postsec.edu.gh'),
    (Icons.location_on_outlined,  'Location',  'Ejisu Krapa'),
    (Icons.facebook_outlined,     'Facebook',  'Postsec SRC'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _channels.map((c) {
          final (icon, label, value) = c;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: _navyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gold.withOpacity(0.15)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: _gold.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _gold, size: 20),
              ),
              title: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12, color: Colors.white54,
                ),
              ),
              subtitle: Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 13, fontWeight: FontWeight.w600, color: _white,
                ),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
              onTap: () {},
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── office hours ──────────────────────────────────────────────
class _OfficeHours extends StatelessWidget {
  static const _hours = [
    ('Monday – Friday', '8:00 AM – 5:00 PM'),
    ('Saturday',        '9:00 AM – 1:00 PM'),
    ('Sunday',          'Closed'),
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
          children: List.generate(_hours.length, (i) {
            final (day, time) = _hours[i];
            final isClosed = time == 'Closed';
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(day,
                          style: GoogleFonts.inter(
                            fontSize: 13, color: Colors.white70,
                          )),
                      Text(time,
                          style: GoogleFonts.inter(
                            fontSize: 13, fontWeight: FontWeight.w700,
                            color: isClosed ? Colors.red.shade300 : _gold,
                          )),
                    ],
                  ),
                ),
                if (i < _hours.length - 1)
                  const Divider(height: 0, color: Color(0xFF1A2E4A)),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ── message form ──────────────────────────────────────────────
class _MessageForm extends StatefulWidget {
  const _MessageForm();

  @override
  State<_MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends State<_MessageForm> {
  final _nameController    = TextEditingController();
  final _emailController   = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(fontSize: 13, color: Colors.white38),
      prefixIcon: Icon(icon, color: _gold, size: 20),
      filled: true,
      fillColor: _navyLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _gold.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _gold.withOpacity(0.6)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            style: GoogleFonts.inter(fontSize: 13, color: _white),
            decoration: _fieldDecoration('Your name', Icons.person_outline),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.inter(fontSize: 13, color: _white),
            decoration: _fieldDecoration('Email address', Icons.email_outlined),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _messageController,
            maxLines: 4,
            style: GoogleFonts.inter(fontSize: 13, color: _white),
            decoration: InputDecoration(
              hintText: 'Your message…',
              hintStyle: GoogleFonts.inter(fontSize: 13, color: Colors.white38),
              filled: true,
              fillColor: _navyLight,
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _gold.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _gold.withOpacity(0.6)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Message sent! We\'ll get back to you shortly.',
                      style: GoogleFonts.inter(fontSize: 13),
                    ),
                    backgroundColor: _gold,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.send_outlined, size: 18),
              label: Text(
                'Send Message',
                style: GoogleFonts.inter(
                  fontSize: 14, fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _navy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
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