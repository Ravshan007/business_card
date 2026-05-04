import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/business_card.dart';
import '../services/nfc_service.dart';

enum ShareMode { nfc, qr }

class ShareScreen extends StatefulWidget {
  final BusinessCard card;
  final ShareMode mode;

  const ShareScreen({super.key, required this.card, required this.mode});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final _nfcService = NfcService();

  String _nfcStatus = 'Telefoningizni yaqinlashtiring';
  bool _nfcSuccess = false;
  bool _nfcError = false;
  bool _isNfcAvailable = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    if (widget.mode == ShareMode.nfc) {
      _initNfc();
    }
  }

  Future<void> _initNfc() async {
    final available = await _nfcService.isNfcAvailable();
    setState(() => _isNfcAvailable = available);

    if (available) {
      _startNfcWrite();
    } else {
      setState(() {
        _nfcError = true;
        _nfcStatus = 'Bu qurilmada NFC mavjud emas';
      });
    }
  }

  Future<void> _startNfcWrite() async {
    setState(() {
      _nfcStatus = 'Boshqa telefonga tegizing...';
      _nfcSuccess = false;
      _nfcError = false;
    });

    await _nfcService.writeCard(
      card: widget.card,
      onSuccess: () {
        if (!mounted) return;
        setState(() {
          _nfcSuccess = true;
          _nfcStatus = 'Karta muvaffaqiyatli ulashildi!';
        });
        HapticFeedback.heavyImpact();
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _nfcError = true;
          _nfcStatus = 'Xato: $err';
        });
      },
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    if (widget.mode == ShareMode.nfc) {
      _nfcService.stopSession();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          widget.mode == ShareMode.nfc ? 'NFC orqali ulashish' : 'QR Kod',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
        ),
      ),
      body: widget.mode == ShareMode.nfc ? _buildNfcView() : _buildQrView(),
    );
  }

  Widget _buildNfcView() {
    final color = _nfcSuccess
        ? const Color(0xFF00D4AA)
        : _nfcError
            ? const Color(0xFFFF6584)
            : const Color(0xFF6C63FF);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pulsing NFC animation
            AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) {
                final scale = _nfcSuccess || _nfcError
                    ? 1.0
                    : 1.0 + (_pulseController.value * 0.08);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulse rings
                    if (!_nfcSuccess && !_nfcError) ...[
                      Transform.scale(
                        scale: 1.4 + (_pulseController.value * 0.3),
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color.withOpacity(
                                  0.15 * (1 - _pulseController.value)),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: 1.2 + (_pulseController.value * 0.2),
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color.withOpacity(
                                  0.25 * (1 - _pulseController.value)),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                    // Main circle
                    Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withOpacity(0.1),
                          border: Border.all(color: color.withOpacity(0.4), width: 2),
                        ),
                        child: Icon(
                          _nfcSuccess
                              ? Icons.check_circle_rounded
                              : _nfcError
                                  ? Icons.error_rounded
                                  : Icons.nfc_rounded,
                          size: 80,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 48),

            Text(
              _nfcStatus,
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 12),

            if (!_nfcSuccess && !_nfcError)
              Text(
                'Boshqa qurilma NFC funksiyasi yoniq bo\'lishi kerak',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.4)),
              ),

            const SizedBox(height: 40),

            if (_nfcError || _nfcSuccess)
              ElevatedButton(
                onPressed: _startNfcWrite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Qayta urinish'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrView() {
    final qrData = widget.card.toQrData();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'QR kodni skanerlating',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ).animate().fadeIn(),
            const SizedBox(height: 8),
            Text(
              '${widget.card.name}ning vizit kartasini olish uchun skanerlang',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.5)),
            ).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 40),

            // QR Code
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.3),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 260,
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0A0A0F),
                errorCorrectionLevel: QrErrorCorrectLevel.H,
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.easeOut),

            const SizedBox(height: 40),

            // Card info under QR
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF12121A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(
                children: [
                  _buildMiniAvatar(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.card.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${widget.card.jobTitle} · ${widget.card.company}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 24),

            // Share button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Share.share(
                  '${widget.card.name}ning vizit kartasi:\n${widget.card.phone}\n${widget.card.email}',
                  subject: 'Vizit karta - ${widget.card.name}',
                ),
                icon: const Icon(Icons.ios_share_rounded),
                label: const Text('Boshqacha ulashish'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withOpacity(0.2)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniAvatar() {
    if (widget.card.photoPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(widget.card.photoPath!),
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _initials(),
        ),
      );
    }
    return _initials();
  }

  Widget _initials() {
    final initials = widget.card.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0] : '')
        .join('');
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF6C63FF).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          initials.toUpperCase(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6C63FF),
          ),
        ),
      ),
    );
  }
}
