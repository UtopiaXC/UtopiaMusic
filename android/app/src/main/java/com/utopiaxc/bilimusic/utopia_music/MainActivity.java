package com.utopiaxc.utopia.music;

import android.os.Build;
import androidx.annotation.NonNull;
import androidx.core.content.ContextCompat;
import com.ryanheise.audioservice.AudioServiceFragmentActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugins.GeneratedPluginRegistrant;
import java.util.HashMap;
import java.util.Map;

public class MainActivity extends AudioServiceFragmentActivity {
    private static final String DYNAMIC_COLOR_CHANNEL = "com.utopiaxc.utopia_music/dynamic_color";

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), DYNAMIC_COLOR_CHANNEL)
            .setMethodCallHandler((call, result) -> {
                if ("getSystemDynamicColors".equals(call.method)) {
                    result.success(getSystemDynamicColors());
                } else {
                    result.notImplemented();
                }
            });
    }

    private Map<String, Integer> getSystemDynamicColors() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return null;
        }
        try {
            Map<String, Integer> colors = new HashMap<>();
            // Primary (accent1)
            colors.put("accent1_0", ContextCompat.getColor(this, android.R.color.system_accent1_0));
            colors.put("accent1_10", ContextCompat.getColor(this, android.R.color.system_accent1_10));
            colors.put("accent1_50", ContextCompat.getColor(this, android.R.color.system_accent1_50));
            colors.put("accent1_100", ContextCompat.getColor(this, android.R.color.system_accent1_100));
            colors.put("accent1_200", ContextCompat.getColor(this, android.R.color.system_accent1_200));
            colors.put("accent1_500", ContextCompat.getColor(this, android.R.color.system_accent1_500));
            colors.put("accent1_600", ContextCompat.getColor(this, android.R.color.system_accent1_600));
            colors.put("accent1_700", ContextCompat.getColor(this, android.R.color.system_accent1_700));
            colors.put("accent1_800", ContextCompat.getColor(this, android.R.color.system_accent1_800));
            colors.put("accent1_900", ContextCompat.getColor(this, android.R.color.system_accent1_900));

            // Secondary (accent2)
            colors.put("accent2_0", ContextCompat.getColor(this, android.R.color.system_accent2_0));
            colors.put("accent2_100", ContextCompat.getColor(this, android.R.color.system_accent2_100));
            colors.put("accent2_200", ContextCompat.getColor(this, android.R.color.system_accent2_200));
            colors.put("accent2_500", ContextCompat.getColor(this, android.R.color.system_accent2_500));
            colors.put("accent2_600", ContextCompat.getColor(this, android.R.color.system_accent2_600));
            colors.put("accent2_700", ContextCompat.getColor(this, android.R.color.system_accent2_700));
            colors.put("accent2_800", ContextCompat.getColor(this, android.R.color.system_accent2_800));
            colors.put("accent2_900", ContextCompat.getColor(this, android.R.color.system_accent2_900));

            // Tertiary (accent3)
            colors.put("accent3_0", ContextCompat.getColor(this, android.R.color.system_accent3_0));
            colors.put("accent3_100", ContextCompat.getColor(this, android.R.color.system_accent3_100));
            colors.put("accent3_200", ContextCompat.getColor(this, android.R.color.system_accent3_200));
            colors.put("accent3_500", ContextCompat.getColor(this, android.R.color.system_accent3_500));
            colors.put("accent3_600", ContextCompat.getColor(this, android.R.color.system_accent3_600));
            colors.put("accent3_700", ContextCompat.getColor(this, android.R.color.system_accent3_700));
            colors.put("accent3_800", ContextCompat.getColor(this, android.R.color.system_accent3_800));
            colors.put("accent3_900", ContextCompat.getColor(this, android.R.color.system_accent3_900));

            // Neutral 1 (surfaces)
            colors.put("neutral1_0", ContextCompat.getColor(this, android.R.color.system_neutral1_0));
            colors.put("neutral1_10", ContextCompat.getColor(this, android.R.color.system_neutral1_10));
            colors.put("neutral1_50", ContextCompat.getColor(this, android.R.color.system_neutral1_50));
            colors.put("neutral1_100", ContextCompat.getColor(this, android.R.color.system_neutral1_100));
            colors.put("neutral1_200", ContextCompat.getColor(this, android.R.color.system_neutral1_200));
            colors.put("neutral1_700", ContextCompat.getColor(this, android.R.color.system_neutral1_700));
            colors.put("neutral1_800", ContextCompat.getColor(this, android.R.color.system_neutral1_800));
            colors.put("neutral1_900", ContextCompat.getColor(this, android.R.color.system_neutral1_900));
            colors.put("neutral1_1000", ContextCompat.getColor(this, android.R.color.system_neutral1_1000));

            // Neutral 2 (surface variants / outlines)
            colors.put("neutral2_100", ContextCompat.getColor(this, android.R.color.system_neutral2_100));
            colors.put("neutral2_200", ContextCompat.getColor(this, android.R.color.system_neutral2_200));
            colors.put("neutral2_400", ContextCompat.getColor(this, android.R.color.system_neutral2_400));
            colors.put("neutral2_500", ContextCompat.getColor(this, android.R.color.system_neutral2_500));
            colors.put("neutral2_700", ContextCompat.getColor(this, android.R.color.system_neutral2_700));
            colors.put("neutral2_800", ContextCompat.getColor(this, android.R.color.system_neutral2_800));
            return colors;
        } catch (Exception e) {
            return null;
        }
    }
}
