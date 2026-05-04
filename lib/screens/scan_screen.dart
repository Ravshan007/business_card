import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/business_card.dart';
import '../providers/card_provider.dart';
import '../services/nfc_service.dart';
import 'card_detail_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  MobileScannerController? _cameraController;
  final _nfcService = NfcService();

  bool _isScanning = false;
  bool _qrScanned = false;
  String _nfcStatus = 'Karta yuborayotgan telefonga tegizing';
  bool _nfcWaiting = false;
  bool _nfcError = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.index == 0) {
      _stopNfc();
      _startCamera();
    } else {
      _stopCamera();
      _startNfcRead();
    }
  }

  void _startCamera() {
    _cameraController ??= MobileScannerController();
    _cameraController?.start();
    setState(() => _qrScanned = false);
  }

  void _stopCamera() {
    _cameraController?.stop();
  }

  Future<void> _startNfcRead() async {
    final available = await _nfcService.isNfcAvailable();
    if (!available) {
      setState(() {
        _nfcError = true;
        _nfcStatus = 'Bu qurilmada NFC mavjud emas';
      });
      return;
    }

    setState(() {
      _nfcWaiting = true;
      _nfcError = false;
      _nfcStatus = 'Karta yuborayotgan telefonga tegizing';
    });

    await _nfcService.readCard(
      onWaiting: () {},
      onCardReceived: (card) {
        if (!mounted) return;
        setState(() => _nfcWaiting = false);
        HapticFeedback.heavyImpact();
        _showReceivedCard(card);
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _nfcWaiting = false;
          _nfcError = true;
          _nfcStatus = 'Xato: $err';
        });
      },
    );
  }

  void _stopNfc() {
    _nfcService.stopSession();
    setState(() => _nfcWaiting = false);
  }

  void _onQrDetected(BarcodeCapture capture) {
    if (_qrScanned) return;

    for (final barcode in capture.barcodes) {
      if (barcode.rawValue == null) continue;

      try {
        final card = BusinessCard.fromJson(barcode.rawValue!);
        setState(() => _qrScanned = true);
        _cameraController?.stop();
        HapticFeedback.heavyImpact();
        _showReceivedCard(card);
        return;
      } catch (_) {
        // Not a business card QR
      }
    }
  }

  void _showReceivedCard(BusinessCard card) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CardDetailScreen(card: card, isNewCard: true),
      ),
    ).then((_) {
      if (_tabController.index == 0) {
        setState(() => _qrScanned = false);
        _cameraController?.start();
      } else {
        _startNfcRead();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cameraController?.dispose();
    _nfcService.stopSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Karta qabul qilish',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF12121A),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF6C63FF),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'QR Skanerlash'),
                Tab(text: 'NFC'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildQrScanner(),
          _buildNfcReader(),
        ],
      ),
    );
  }

  Widget _buildQrScanner() {
    return Stack(
      children: [
        // Camera view
        ClipRRect(
          child: MobileScanner(
            controller: _cameraController ??= MobileScannerController(),
            onDetect: _onQrDetected,
          ),
        ),

        // Overlay
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
          ),
        ),

        // Scan frame
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ScanFrame(),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'QR kodni ramkaga moslashtiring',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNfcReader() {
    final color = _nfcError
        ? const Color(0xFFFF6584)
        : const Color(0xFF6C63FF);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // NFC icon with pulse animation
            _nfcWaiting
                ? _PulsingNfcIcon(color: color)
                : Icon(
                    _nfcError ? Icons.error_rounded : Icons.nfc_rounded,
                    size: 100,
                    color: color,
                  ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),

            const SizedBox(height: 40),

            Text(
              _nfcStatus,
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),

            if (!_nfcError && _nfcWaiting) ...[
              const SizedBox(height: 12),
              Text(
                'Kartangizni ulashmoqchi bo\'lgan kishi\nNFC yoki QR ulashish ekranida bo\'lishi kerak',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  height: 1.6,
                ),
              ),
            ],

            if (_nfcError) ...[
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _startNfcRead,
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
          ],
        ),
      ),
    );
  }
}

class _ScanFrame extends StatefulWidget {
  @override
  State<_ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<_ScanFrame>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _anim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        children: [
          // Corners
          ...[ // TL
            Positioned(top: 0, left: 0,
              child: _Corner(top: true, left: true)),
            Positioned(top: 0, right: 0,
              child: _Corner(top: true, left: false)),
            Positioned(bottom: 0, left: 0,
              child: _Corner(top: false, left: true)),
            Positioned(bottom: 0, right: 0,
              child: _Corner(top: false, left: false)),
          ],
          // Scanning line
          AnimatedBuilder(
            animation: _anim,
            builder: (_, __) => Positioned(
              top: _anim.value * 240,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      const Color(0xFF6C63FF),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final bool top;
  final bool left;

  const _Corner({required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: CustomPaint(
        painter: _CornerPainter(top: top, left: left),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final bool top;
  final bool left;

  _CornerPainter({required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6C63FF)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    if (top && left) {
      path.moveTo(0, 30);
      path.lineTo(0, 0);
      path.lineTo(30, 0);
    } else if (top && !left) {
      path.moveTo(size.width - 30, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, 30);
    } else if (!top && left) {
      path.moveTo(0, size.height - 30);
      path.lineTo(0, size.height);
      path.lineTo(30, size.height);
    } else {
      path.moveTo(size.width - 30, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, size.height - 30);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _PulsingNfcIcon extends StatefulWidget {
  final Color color;
  const _PulsingNfcIcon({required this.color});

  @override
  State<_PulsingNfcIcon> createState() => _PulsingNfcIconState();
}

class _PulsingNfcIconState extends State<_PulsingNfcIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        alignment: Alignment.center,
        children: [
          Transform.scale(
            scale: 1.5 + _ctrl.value * 0.4,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withOpacity(0.05 * (1 - _ctrl.value)),
              ),
            ),
          ),
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withOpacity(0.1),
              border: Border.all(
                color: widget.color.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(Icons.nfc_rounded, size: 70, color: widget.color),
          ),
        ],
      ),
    );
  }
}
