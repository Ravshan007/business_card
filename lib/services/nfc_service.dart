import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import '../models/business_card.dart';

class NfcService {
  static final NfcService _instance = NfcService._internal();
  factory NfcService() => _instance;
  NfcService._internal();

  Future<bool> isNfcAvailable() async {
    try {
      return await NfcManager.instance.isAvailable();
    } catch (e) {
      debugPrint('NFC check error: $e');
      return false;
    }
  }

  Future<void> writeCard({
    required BusinessCard card,
    required VoidCallback onSuccess,
    required Function(String) onError,
  }) async {
    try {
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final ndef = Ndef.from(tag);
            if (ndef == null || !ndef.isWritable) {
              onError('NFC tegi yozishni qo\'llab-quvvatlamaydi');
              await NfcManager.instance.stopSession();
              return;
            }

            final record = NdefRecord.createMime(
              'text/vcard',
              Uint8List.fromList(utf8.encode(card.toNfcPayload())),
            );

            await ndef.write(NdefMessage([record]));
            await NfcManager.instance.stopSession();
            onSuccess();
          } catch (e) {
            await NfcManager.instance.stopSession(errorMessage: e.toString());
            onError('Yozishda xato: $e');
          }
        },
      );
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('permission')) {
        onError('NFC ruxsati yo\'q. Sozlamalar > Ilovalar > VizitKa > Ruxsatlar.');
      } else if (msg.contains('disabled') || msg.contains('not enabled')) {
        onError('NFC o\'chirilgan. Sozlamalardan NFC ni yoqing.');
      } else {
        onError('NFC sessiyasini boshlashda xato: $msg');
      }
    }
  }

  Future<void> readCard({
    required Function(BusinessCard) onCardReceived,
    required Function(String) onError,
    required VoidCallback onWaiting,
  }) async {
    try {
      onWaiting();
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final ndef = Ndef.from(tag);
            if (ndef == null) {
              onError('NFC ma\'lumotlarini o\'qib bo\'lmadi');
              await NfcManager.instance.stopSession();
              return;
            }

            final message = await ndef.read();
            for (final record in message.records) {
              if (record.typeNameFormat == NdefTypeNameFormat.media) {
                String payload;
                try {
                  payload = utf8.decode(record.payload);
                } catch (_) {
                  payload = utf8.decode(record.payload.skip(1).toList());
                }
                try {
                  final card = BusinessCard.fromJson(payload);
                  await NfcManager.instance.stopSession();
                  onCardReceived(card);
                  return;
                } catch (_) {}
              }
            }
            onError('Business card ma\'lumotlari topilmadi');
            await NfcManager.instance.stopSession();
          } catch (e) {
            await NfcManager.instance.stopSession(errorMessage: e.toString());
            onError('O\'qishda xato: $e');
          }
        },
      );
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('permission')) {
        onError('NFC ruxsati yo\'q. Sozlamalar > Ilovalar > VizitKa > Ruxsatlar.');
      } else {
        onError('NFC sessiyasini boshlashda xato: $msg');
      }
    }
  }

  Future<void> stopSession() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {}
  }
}

enum NfcCheckResult { available, disabled, notSupported, permissionDenied }