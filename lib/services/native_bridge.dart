import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/models.dart';

class NativeBridge {
  NativeBridge._();

  static const _methods = MethodChannel('lustre/native');
  static const _sensors = EventChannel('lustre/sensors');

  static Future<BatteryInfo> battery() async {
    try {
      final data = await _methods.invokeMapMethod<String, dynamic>('getBattery');
      return BatteryInfo(
        percent: data?['percent'] as int? ?? 0,
        charging: data?['charging'] as bool? ?? false,
        statusLabel: data?['status'] as String? ?? 'Unknown',
      );
    } catch (_) {
      return const BatteryInfo(percent: 0, charging: false, statusLabel: 'Unavailable');
    }
  }

  static Future<List<CalendarEvent>> calendarEvents() async {
    try {
      final raw = await _methods.invokeListMethod<dynamic>('getCalendarEvents') ?? [];
      return raw.map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        return CalendarEvent(
          title: map['title'] as String? ?? 'Event',
          whenLabel: map['when'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<List<InstalledApp>> installedApps() async {
    try {
      final raw = await _methods.invokeListMethod<dynamic>('getInstalledApps') ?? [];
      return raw.map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        return InstalledApp(
          packageName: map['package'] as String? ?? '',
          label: map['label'] as String? ?? '',
          iconBytes: (map['icon'] as List?)?.cast<int>(),
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> pinWidget(String widgetId, Map<String, dynamic> config) async {
    try {
      final ok = await _methods.invokeMethod<bool>('pinWidget', {
        'widgetId': widgetId,
        'configJson': jsonEncode(config),
      });
      return ok ?? false;
    } on PlatformException catch (e) {
      if (e.code == 'unsupported') return false;
      rethrow;
    }
  }

  static Future<bool> setWallpaper(Uint8List png) async {
    try {
      final ok = await _methods.invokeMethod<bool>('setWallpaper', png);
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> saveWallpaper(Uint8List png, String name) async {
    try {
      final ok = await _methods.invokeMethod<bool>('saveWallpaper', {
        'bytes': png,
        'name': name,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> mediaCommand(String command) {
    return _methods.invokeMethod('mediaCommand', command);
  }

  static Future<String> nowPlaying() async {
    try {
      return await _methods.invokeMethod<String>('nowPlaying') ?? 'Not playing';
    } catch (_) {
      return 'Not playing';
    }
  }

  static Future<bool> requestCalendar() async {
    try {
      return await _methods.invokeMethod<bool>('requestCalendar') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Stream<double>? _headingStream;

  static Stream<double> heading() {
    // One platform subscription only — multiple receiveBroadcastStream()
    // calls race cancel/listen and throw "No active stream to cancel".
    return _headingStream ??= _sensors
        .receiveBroadcastStream()
        .map((event) => event is num ? event.toDouble() : 0.0)
        .handleError((Object error) {});
  }
}
