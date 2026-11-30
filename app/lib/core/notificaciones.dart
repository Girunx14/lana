import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/recordatorios.dart';

abstract class Notificador {
  Future<void> programar(List<Recordatorio> recordatorios);
}

class NotificadorLocal implements Notificador {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;
  Future<void> _cola = Future<void>.value();

  @override
  Future<void> programar(List<Recordatorio> recordatorios) {
    _cola = _cola.then((_) => _ejecutar(recordatorios));
    return _cola;
  }

  Future<void> _ejecutar(List<Recordatorio> recordatorios) async {
    try {
      if (!_inicializado) {
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(),
          ),
        );
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
        _inicializado = true;
      }

      await _plugin.cancelAll();

      const detalles = NotificationDetails(
        android: AndroidNotificationDetails(
          'recordatorios',
          'Recordatorios',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      for (final r in recordatorios) {
        await _plugin.zonedSchedule(
          id: r.id,
          title: r.titulo,
          body: r.cuerpo,
          scheduledDate: tz.TZDateTime.from(r.cuando, tz.UTC),
          notificationDetails: detalles,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e, st) {
      debugPrint('Error programando recordatorios: $e\n$st');
    }
  }
}
