import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/business_card.dart';

class BusinessCardWidget extends StatelessWidget {
  final BusinessCard card;
  final bool isCompact;

  const BusinessCardWidget({
    super.key,
    required this.card,
    this.isCompact = false,
  });

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF1a1a2e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = _parseColor(card.cardColor);
    final isDark = cardColor.computeLuminance() < 0.5;
    final textColor = isDark ? Colors.white : Colors.black;

    return AspectRatio(
      aspectRatio: 1.75,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              cardColor,
              HSLColor.fromColor(cardColor)
                  .withLightness((HSLColor.fromColor(cardColor).lightness + 0.12).clamp(0.0, 1.0))
                  .toColor(),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: cardColor.withOpacity(0.5),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Background decorative circles
              Positioned(
                right: -40,
                top: -40,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                left: -20,
                bottom: -40,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.04),
                  ),
                ),
              ),

              // Glassmorphism overlay
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
                  child: Container(color: Colors.transparent),
                ),
              ),

              // Card Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Photo
                        _buildAvatar(textColor),
                        const SizedBox(width: 16),
                        // Name & title
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.name,
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: isCompact ? 16 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                card.jobTitle,
                                style: TextStyle(
                                  fontSize: isCompact ? 11 : 13,
                                  color: textColor.withOpacity(0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Divider
                    Container(
                      height: 1,
                      color: textColor.withOpacity(0.15),
                      margin: const EdgeInsets.only(bottom: 12),
                    ),
                    // Bottom info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.company,
                              style: TextStyle(
                                fontSize: isCompact ? 11 : 13,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              card.phone,
                              style: TextStyle(
                                fontSize: isCompact ? 10 : 12,
                                color: textColor.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                        // NFC chip icon
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: textColor.withOpacity(0.1),
                          ),
                          child: Icon(
                            Icons.nfc_rounded,
                            size: 20,
                            color: textColor.withOpacity(0.6),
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
      ),
    );
  }

  Widget _buildAvatar(Color textColor) {
    final size = isCompact ? 44.0 : 52.0;

    if (card.photoPath != null && card.photoPath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(
          File(card.photoPath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildInitialsAvatar(size, textColor),
        ),
      );
    }

    return _buildInitialsAvatar(size, textColor);
  }

  Widget _buildInitialsAvatar(double size, Color textColor) {
    final initials = card.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join('');

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: textColor.withOpacity(0.15),
        border: Border.all(color: textColor.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: size * 0.35,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
