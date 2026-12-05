import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibration/vibration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('vibration');
  final List<MethodCall> log = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);

      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    log.clear();
  });

  for (final (method, check) in [
    ('hasVibrator', Vibration.hasVibrator),
    ('hasAmplitudeControl', Vibration.hasAmplitudeControl),
  ]) {
    group(method, () {
      for (final supported in [true, false]) {
        test('returns $supported from the native handler', () async {
          messenger.setMockMethodCallHandler(channel, (call) async {
            log.add(call);
            return supported;
          });

          expect(await check(), supported);
          expect(log, [isMethodCall(method, arguments: null)]);
        });
      }

      test('returns false for a null response', () async {
        expect(await check(), isFalse);
      });

      test('returns false when the native handler is missing', () async {
        messenger.setMockMethodCallHandler(channel, null);
        expect(await check(), isFalse);
      });

      test('returns false for a platform error', () async {
        messenger.setMockMethodCallHandler(channel, (_) async {
          throw PlatformException(code: 'error');
        });
        expect(await check(), isFalse);
      });
    });
  }

  test(
    'vibrate with duration',
    () async {
      await Vibration.vibrate(duration: 100);

      expect(
        log,
        <Matcher>[
          isMethodCall('vibrate', arguments: <String, Object>{
            'duration': 100,
            'pattern': [],
            'repeat': -1,
            'amplitude': -1,
            'intensities': [],
            'sharpness': 0.5,
          })
        ],
      );
    },
  );

  test(
    'vibrate with pattern',
    () async {
      await Vibration.vibrate(pattern: [100, 200, 400], repeat: 1);

      expect(
        log,
        <Matcher>[
          isMethodCall('vibrate', arguments: <String, Object>{
            'duration': 500,
            'pattern': [100, 200, 400],
            'repeat': 1,
            'amplitude': -1,
            'intensities': [],
            'sharpness': 0.5,
          })
        ],
      );
    },
  );

  test(
    'cancel vibration',
    () async {
      await Vibration.cancel();

      expect(
        log,
        <Matcher>[isMethodCall('cancel', arguments: null)],
      );
    },
  );
}
