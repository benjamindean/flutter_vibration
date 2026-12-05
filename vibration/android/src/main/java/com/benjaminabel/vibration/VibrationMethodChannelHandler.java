package com.benjaminabel.vibration;

import android.os.Build;
import androidx.annotation.NonNull;

import java.util.List;

import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

class VibrationMethodChannelHandler implements MethodChannel.MethodCallHandler {
    private final Vibration vibration;

    VibrationMethodChannelHandler(Vibration vibrationPlugin) {
        assert (vibrationPlugin != null);
        this.vibration = vibrationPlugin;
    }

    private static boolean isEmulator() {
        // Android emulator images can expose a virtual vibrator service.
        // Keep the device_info_plus build checks documented in LICENSE.
        return Build.HARDWARE.contains("goldfish")
                || Build.HARDWARE.contains("ranchu")
                || Build.MANUFACTURER.contains("Genymotion")
                || Build.MODEL.contains("google_sdk")
                || Build.MODEL.contains("Android SDK built for x86")
                || Build.MODEL.contains("Emulator")
                || Build.PRODUCT.contains("sdk")
                || Build.PRODUCT.contains("vbox86p")
                || Build.PRODUCT.contains("emulator")
                || Build.PRODUCT.contains("simulator")
                || Build.FINGERPRINT.startsWith("generic")
                || Build.FINGERPRINT.startsWith("unknown")
                || (Build.BRAND.startsWith("generic") && Build.DEVICE.startsWith("generic"));
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        switch (call.method) {
            case "hasVibrator":
                result.success(!isEmulator() && vibration.hasVibrator());
                break;
            case "hasAmplitudeControl":
                result.success(!isEmulator() && vibration.hasAmplitudeControl());
                break;
            case "hasCustomVibrationsSupport":
                result.success(true);

                break;
            case "vibrate":
                Integer duration = call.argument("duration");
                List<Integer> pattern = call.argument("pattern");
                Integer repeat = call.argument("repeat");
                List<Integer> intensities = call.argument("intensities");
                Integer amplitude = call.argument("amplitude");

                if (!pattern.isEmpty() && !intensities.isEmpty()) {
                    vibration.vibrate(pattern, repeat, intensities);
                } else if (pattern.size() > 0) {
                    vibration.vibrate(pattern, repeat);
                } else {
                    vibration.vibrate(duration, amplitude);
                }

                result.success(null);

                break;
            case "cancel":
                vibration.cancel();

                result.success(null);

                break;
            default:
                result.notImplemented();
        }
    }
}
