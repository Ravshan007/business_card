import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/business_card.dart';
import '../providers/card_provider.dart';

class EditCardScreen extends StatefulWidget {
  final BusinessCard? existingCard;

  const EditCardScreen({super.key, this.existingCard});

  @override
  State<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends State<EditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _phone2Ctrl;
  late final TextEditingController _websiteCtrl;
  late final TextEditingController _linkedinCtrl;
  late final TextEditingController _addressCtrl;

  String? _photoPath;
  String _selectedColor = '#1a1a2e';
  bool _isSaving = false;

  final _cardColors = [
    '#1a1a2e', '#16213e', '#0f3460', '#1B1B2F',
    '#2C3E50', '#1a472a', '#2d1b69', '#4a0e0e',
    '#1e3a5f', '#2d4a22', '#3d1a3d', '#1a2d4a',
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.existingCard;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _titleCtrl = TextEditingController(text: c?.jobTitle ?? '');
    _companyCtrl = TextEditingController(text: c?.company ?? '');
    _emailCtrl = TextEditingController(text: c?.email ?? '');
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _phone2Ctrl = TextEditingController(text: c?.secondPhone ?? '');
    _websiteCtrl = TextEditingController(text: c?.website ?? '');
    _linkedinCtrl = TextEditingController(text: c?.linkedin ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _photoPath = c?.photoPath;
    _selectedColor = c?.cardColor ?? '#1a1a2e';
  }

  @override
  void dispose() {
    for (final ctrl in [
      _nameCtrl, _titleCtrl, _companyCtrl, _emailCtrl,
      _phoneCtrl, _phone2Ctrl, _websiteCtrl, _linkedinCtrl, _addressCtrl
    ]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF12121A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF6C63FF)),
              title: const Text('Kamera', style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                final file = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 85,
                  maxWidth: 400,
                );
                if (file != null) setState(() => _photoPath = file.path);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF00D4AA)),
              title: const Text('Galereya', style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context);
                final file = await _picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 85,
                  maxWidth: 400,
                );
                if (file != null) setState(() => _photoPath = file.path);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final card = BusinessCard(
      id: widget.existingCard?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      jobTitle: _titleCtrl.text.trim(),
      company: _companyCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      secondPhone: _phone2Ctrl.text.trim().isEmpty ? null : _phone2Ctrl.text.trim(),
      website: _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
      linkedin: _linkedinCtrl.text.trim().isEmpty ? null : _linkedinCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      photoPath: _photoPath,
      cardColor: _selectedColor,
      createdAt: widget.existingCard?.createdAt ?? DateTime.now(),
      isMyCard: true,
    );

    await context.read<CardProvider>().saveMyCard(card);
    setState(() => _isSaving = false);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          widget.existingCard == null ? 'Karta yaratish' : 'Kartani tahrirlash',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Saqlash',
                    style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            // Photo picker
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1A1A28),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withOpacity(0.5),
                          width: 2,
                        ),
                        image: _photoPath != null
                            ? DecorationImage(
                                image: FileImage(File(_photoPath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _photoPath == null
                          ? const Icon(
                              Icons.person_rounded,
                              size: 48,
                              color: Color(0xFF444466),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF6C63FF),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 32),

            // Color picker
            _SectionLabel('Karta rangi'),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _cardColors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final color = _cardColors[i];
                  final isSelected = color == _selectedColor;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Color(int.parse(color.replaceFirst('#', '0xFF')))
                                      .withOpacity(0.6),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            _SectionLabel('Asosiy ma\'lumotlar'),
            const SizedBox(height: 12),
            _Field(
              controller: _nameCtrl,
              label: 'Ism Familiya',
              icon: Icons.person_rounded,
              validator: (v) => v!.isEmpty ? 'Ism kiritilishi shart' : null,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _titleCtrl,
              label: 'Lavozim',
              icon: Icons.work_rounded,
              validator: (v) => v!.isEmpty ? 'Lavozim kiritilishi shart' : null,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _companyCtrl,
              label: 'Kompaniya / Tashkilot',
              icon: Icons.business_rounded,
              validator: (v) => v!.isEmpty ? 'Kompaniya kiritilishi shart' : null,
            ),

            const SizedBox(height: 24),
            _SectionLabel('Aloqa ma\'lumotlari'),
            const SizedBox(height: 12),
            _Field(
              controller: _emailCtrl,
              label: 'Email',
              icon: Icons.email_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v!.isEmpty) return 'Email kiritilishi shart';
                if (!v.contains('@')) return 'Noto\'g\'ri email';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _phoneCtrl,
              label: 'Telefon raqam',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? 'Telefon kiritilishi shart' : null,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _phone2Ctrl,
              label: 'Qo\'shimcha telefon (ixtiyoriy)',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 24),
            _SectionLabel('Ijtimoiy tarmoqlar va boshqalar'),
            const SizedBox(height: 12),
            _Field(
              controller: _websiteCtrl,
              label: 'Vebsayt (ixtiyoriy)',
              icon: Icons.language_rounded,
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _linkedinCtrl,
              label: 'LinkedIn (ixtiyoriy)',
              icon: Icons.link_rounded,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _addressCtrl,
              label: 'Manzil (ixtiyoriy)',
              icon: Icons.location_on_rounded,
              maxLines: 2,
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white.withOpacity(0.35),
          letterSpacing: 1.5,
        ),
      );
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
      );
}
