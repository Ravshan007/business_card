import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/business_card.dart';
import '../providers/card_provider.dart';
import '../widgets/business_card_widget.dart';

class CardDetailScreen extends StatefulWidget {
  final BusinessCard card;
  final bool isNewCard;

  const CardDetailScreen({
    super.key,
    required this.card,
    this.isNewCard = false,
  });

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  bool _isSaved = false;

  Future<void> _saveCard() async {
    await context.read<CardProvider>().addSavedCard(widget.card);
    setState(() => _isSaved = true);
    HapticFeedback.mediumImpact();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Karta saqlandi!'),
          backgroundColor: const Color(0xFF00D4AA),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url.startsWith('http') ? url : 'https://$url');
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _makeCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            expandedHeight: 0,
            pinned: true,
            actions: [
              if (!_isSaved && widget.isNewCard)
                TextButton.icon(
                  onPressed: _saveCard,
                  icon: const Icon(Icons.save_rounded, color: Color(0xFF00D4AA)),
                  label: const Text(
                    'Saqlash',
                    style: TextStyle(
                      color: Color(0xFF00D4AA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else if (_isSaved)
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D4AA).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_rounded, size: 16, color: Color(0xFF00D4AA)),
                      SizedBox(width: 6),
                      Text(
                        'Saqlandi',
                        style: TextStyle(
                          color: Color(0xFF00D4AA),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.isNewCard)
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_rounded,
                            size: 18,
                            color: Color(0xFF6C63FF),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Yangi karta qabul qilindi!',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ).animate().slideX(begin: -0.2).fadeIn(),

                  // Business Card
                  BusinessCardWidget(card: widget.card)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1),

                  const SizedBox(height: 32),

                  // Quick actions
                  Text(
                    'TEZKOR HARAKATLAR',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.35),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.phone_rounded,
                          label: 'Qo\'ng\'iroq',
                          color: const Color(0xFF00D4AA),
                          onTap: () => _makeCall(widget.card.phone),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          color: const Color(0xFF6C63FF),
                          onTap: () => _sendEmail(widget.card.email),
                        ),
                      ),
                      if (widget.card.website != null) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.language_rounded,
                            label: 'Sayt',
                            color: const Color(0xFFFF6584),
                            onTap: () => _launchUrl(widget.card.website!),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Contact info
                  Text(
                    'ALOQA MA\'LUMOTLARI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.35),
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _ContactRow(
                    icon: Icons.person_rounded,
                    label: 'Ism',
                    value: widget.card.name,
                  ),
                  _ContactRow(
                    icon: Icons.work_rounded,
                    label: 'Lavozim',
                    value: '${widget.card.jobTitle} · ${widget.card.company}',
                  ),
                  _ContactRow(
                    icon: Icons.phone_rounded,
                    label: 'Telefon',
                    value: widget.card.phone,
                    onTap: () => _makeCall(widget.card.phone),
                  ),
                  if (widget.card.secondPhone != null)
                    _ContactRow(
                      icon: Icons.phone_rounded,
                      label: 'Qo\'shimcha',
                      value: widget.card.secondPhone!,
                      onTap: () => _makeCall(widget.card.secondPhone!),
                    ),
                  _ContactRow(
                    icon: Icons.email_rounded,
                    label: 'Email',
                    value: widget.card.email,
                    onTap: () => _sendEmail(widget.card.email),
                  ),
                  if (widget.card.website != null)
                    _ContactRow(
                      icon: Icons.language_rounded,
                      label: 'Vebsayt',
                      value: widget.card.website!,
                      onTap: () => _launchUrl(widget.card.website!),
                    ),
                  if (widget.card.linkedin != null)
                    _ContactRow(
                      icon: Icons.link_rounded,
                      label: 'LinkedIn',
                      value: widget.card.linkedin!,
                      onTap: () => _launchUrl(widget.card.linkedin!),
                    ),
                  if (widget.card.address != null)
                    _ContactRow(
                      icon: Icons.location_on_rounded,
                      label: 'Manzil',
                      value: widget.card.address!,
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.isNewCard && !_isSaved
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0F),
                border: Border(
                  top: BorderSide(color: Colors.white.withOpacity(0.05)),
                ),
              ),
              child: SafeArea(
                child: ElevatedButton(
                  onPressed: _saveCard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Kontaktlar ro\'yxatiga saqlash',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF12121A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF6C63FF)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.white.withOpacity(0.3),
              ),
          ],
        ),
      ),
    );
  }
}
