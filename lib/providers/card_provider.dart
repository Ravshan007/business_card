import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business_card.dart';

class CardProvider extends ChangeNotifier {
  BusinessCard? _myCard;
  List<BusinessCard> _savedCards = [];
  bool _isLoading = false;

  BusinessCard? get myCard => _myCard;
  List<BusinessCard> get savedCards => _savedCards;
  bool get isLoading => _isLoading;
  bool get hasMyCard => _myCard != null;

  static const _myCardKey = 'my_business_card';
  static const _savedCardsKey = 'saved_business_cards';

  CardProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    final myCardJson = prefs.getString(_myCardKey);
    if (myCardJson != null) {
      _myCard = BusinessCard.fromJson(myCardJson);
    }

    final savedCardsJson = prefs.getStringList(_savedCardsKey) ?? [];
    _savedCards = savedCardsJson
        .map((json) => BusinessCard.fromJson(json))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveMyCard(BusinessCard card) async {
    final prefs = await SharedPreferences.getInstance();
    _myCard = card;
    await prefs.setString(_myCardKey, card.toJson());
    notifyListeners();
  }

  Future<void> addSavedCard(BusinessCard card) async {
    // Check duplicate
    final exists = _savedCards.any((c) => c.id == card.id || 
        (c.phone == card.phone && c.email == card.email));
    if (exists) return;

    _savedCards.insert(0, card);
    await _persistSavedCards();
    notifyListeners();
  }

  Future<void> deleteSavedCard(String id) async {
    _savedCards.removeWhere((c) => c.id == id);
    await _persistSavedCards();
    notifyListeners();
  }

  Future<void> _persistSavedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _savedCards.map((c) => c.toJson()).toList();
    await prefs.setStringList(_savedCardsKey, jsonList);
  }

  List<BusinessCard> searchCards(String query) {
    if (query.isEmpty) return _savedCards;
    final q = query.toLowerCase();
    return _savedCards.where((c) =>
        c.name.toLowerCase().contains(q) ||
        c.company.toLowerCase().contains(q) ||
        c.jobTitle.toLowerCase().contains(q) ||
        c.email.toLowerCase().contains(q)).toList();
  }
}
