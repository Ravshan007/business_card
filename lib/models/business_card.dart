import 'dart:convert';

class BusinessCard {
  final String id;
  final String name;
  final String jobTitle;
  final String company;
  final String email;
  final String phone;
  final String? secondPhone;
  final String? website;
  final String? linkedin;
  final String? twitter;
  final String? address;
  final String? photoPath;
  final String cardColor;
  final DateTime createdAt;
  final bool isMyCard;

  BusinessCard({
    required this.id,
    required this.name,
    required this.jobTitle,
    required this.company,
    required this.email,
    required this.phone,
    this.secondPhone,
    this.website,
    this.linkedin,
    this.twitter,
    this.address,
    this.photoPath,
    this.cardColor = '#1a1a2e',
    required this.createdAt,
    this.isMyCard = false,
  });

  String toVCard() {
    final buf = StringBuffer();
    buf.writeln('BEGIN:VCARD');
    buf.writeln('VERSION:3.0');

    final nameParts = name.trim().split(' ');
    final firstName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    final lastName = nameParts.isNotEmpty ? nameParts[0] : name;
    buf.writeln('N:$lastName;$firstName;;;');
    buf.writeln('FN:$name');
    buf.writeln('TITLE:$jobTitle');
    buf.writeln('ORG:$company');
    buf.writeln('TEL;TYPE=CELL:$phone');
    if (secondPhone != null && secondPhone!.isNotEmpty) {
      buf.writeln('TEL;TYPE=WORK:$secondPhone');
    }
    buf.writeln('EMAIL:$email');
    if (website != null && website!.isNotEmpty) {
      buf.writeln('URL:$website');
    }
    if (linkedin != null && linkedin!.isNotEmpty) {
      buf.writeln('URL;TYPE=LinkedIn:$linkedin');
    }
    if (address != null && address!.isNotEmpty) {
      buf.writeln('ADR;TYPE=WORK:;;${address!.replaceAll('\n', ' ')};;;;');
      buf.writeln('LABEL;TYPE=WORK:${address!.replaceAll('\n', ' ')}');
    }
    buf.writeln('NOTE:VizitKa orqali ulashildi');
    buf.writeln('END:VCARD');
    return buf.toString();
  }

  // Bu ikki metod share_screen.dart va nfc_service.dart uchun kerak
  String toQrData() => toVCard();
  String toNfcPayload() => toVCard();

  factory BusinessCard.fromVCard(String vcardText) {
    String field(String key) {
      final pattern = RegExp('$key[^:]*:(.+)', caseSensitive: false);
      return pattern.firstMatch(vcardText)?.group(1)?.trim() ?? '';
    }

    final phones = RegExp(r'TEL[^:]*:(.+)', caseSensitive: false)
        .allMatches(vcardText)
        .map((m) => m.group(1)?.trim() ?? '')
        .where((p) => p.isNotEmpty)
        .toList();

    final urls = RegExp(r'URL[^:]*:(.+)', caseSensitive: false)
        .allMatches(vcardText)
        .map((m) => m.group(1)?.trim() ?? '')
        .where((u) => u.isNotEmpty)
        .toList();

    final linkedinUrl = urls.firstWhere((u) => u.contains('linkedin'), orElse: () => '');
    final websiteUrl = urls.firstWhere((u) => !u.contains('linkedin'), orElse: () => '');

    return BusinessCard(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: field('FN'),
      jobTitle: field('TITLE'),
      company: field('ORG'),
      email: field('EMAIL'),
      phone: phones.isNotEmpty ? phones[0] : '',
      secondPhone: phones.length > 1 ? phones[1] : null,
      website: websiteUrl.isNotEmpty ? websiteUrl : null,
      linkedin: linkedinUrl.isNotEmpty ? linkedinUrl : null,
      address: field('LABEL').isNotEmpty ? field('LABEL') : null,
      cardColor: '#1a1a2e',
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'jobTitle': jobTitle,
    'company': company,
    'email': email,
    'phone': phone,
    'secondPhone': secondPhone,
    'website': website,
    'linkedin': linkedin,
    'twitter': twitter,
    'address': address,
    'photoPath': photoPath,
    'cardColor': cardColor,
    'createdAt': createdAt.toIso8601String(),
    'isMyCard': isMyCard,
  };

  factory BusinessCard.fromMap(Map<String, dynamic> map) => BusinessCard(
    id: map['id'],
    name: map['name'],
    jobTitle: map['jobTitle'],
    company: map['company'],
    email: map['email'],
    phone: map['phone'],
    secondPhone: map['secondPhone'],
    website: map['website'],
    linkedin: map['linkedin'],
    twitter: map['twitter'],
    address: map['address'],
    photoPath: map['photoPath'],
    cardColor: map['cardColor'] ?? '#1a1a2e',
    createdAt: DateTime.parse(map['createdAt']),
    isMyCard: map['isMyCard'] ?? false,
  );

  String toJson() => jsonEncode(toMap());

  factory BusinessCard.fromJson(String source) {
    if (source.trimLeft().startsWith('BEGIN:VCARD')) {
      return BusinessCard.fromVCard(source);
    }
    return BusinessCard.fromMap(jsonDecode(source));
  }

  BusinessCard copyWith({
    String? id,
    String? name,
    String? jobTitle,
    String? company,
    String? email,
    String? phone,
    String? secondPhone,
    String? website,
    String? linkedin,
    String? twitter,
    String? address,
    String? photoPath,
    String? cardColor,
    DateTime? createdAt,
    bool? isMyCard,
  }) =>
      BusinessCard(
        id: id ?? this.id,
        name: name ?? this.name,
        jobTitle: jobTitle ?? this.jobTitle,
        company: company ?? this.company,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        secondPhone: secondPhone ?? this.secondPhone,
        website: website ?? this.website,
        linkedin: linkedin ?? this.linkedin,
        twitter: twitter ?? this.twitter,
        address: address ?? this.address,
        photoPath: photoPath ?? this.photoPath,
        cardColor: cardColor ?? this.cardColor,
        createdAt: createdAt ?? this.createdAt,
        isMyCard: isMyCard ?? this.isMyCard,
      );
}