package com.utopiaxc.utopia.music;

import android.Manifest;
import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import com.ryanheise.audioservice.AudioServiceFragmentActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugins.GeneratedPluginRegistrant;
import java.io.OutputStream;
import java.util.HashMap;
import java.util.Map;

public class MainActivity extends AudioServiceFragmentActivity {
    private static final String DYNAMIC_COLOR_CHANNEL = "com.utopiaxc.utopia_music/dynamic_color";
    private static final String FILE_EXPORT_CHANNEL = "com.utopiaxc.utopia.music/file_export";
    private static final int REQUEST_CODE_SAVE_FILE = 4101;
    private static final int REQUEST_CODE_STORAGE_PERMISSION = 4102;

    @Nullable
    private MethodChannel.Result pendingExportResult;
    @Nullable
    private byte[] pendingExportBytes;
    @Nullable
    private String pendingExportFileName;
    @Nullable
    private String pendingExportMimeType;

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
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), FILE_EXPORT_CHANNEL)
            .setMethodCallHandler((call, result) -> {
                if ("saveFile".equals(call.method)) {
                    String fileName = call.argument("fileName");
                    String mimeType = call.argument("mimeType");
                    byte[] bytes = call.argument("bytes");
                    handleSaveFile(fileName, mimeType, bytes, result);
                } else {
                    result.notImplemented();
                }
            });
    }

    private void handleSaveFile(
            @Nullable String fileName,
            @Nullable String mimeType,
            @Nullable byte[] bytes,
            @NonNull MethodChannel.Result result) {
        if (bytes == null) {
            Map<String, Object> res = new HashMap<>();
            res.put("status", "error");
            res.put("message", "Missing bytes payload");
            result.success(res);
            return;
        }
        if (pendingExportResult != null) {
            Map<String, Object> prev = new HashMap<>();
            prev.put("status", "cancelled");
            pendingExportResult.success(prev);
            pendingExportResult = null;
        }
        pendingExportResult = result;
        pendingExportBytes = bytes;
        pendingExportFileName = (fileName != null && !fileName.isEmpty()) ? fileName : "UtopiaMusic.log";
        pendingExportMimeType = (mimeType != null && !mimeType.isEmpty()) ? mimeType : "text/plain";

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
                ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE)
                        != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(
                this,
                new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE},
                REQUEST_CODE_STORAGE_PERMISSION
            );
            return;
        }
        launchCreateDocumentPicker();
    }

    private void launchCreateDocumentPicker() {
        try {
            Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
            intent.addCategory(Intent.CATEGORY_OPENABLE);
            intent.setType(pendingExportMimeType != null ? pendingExportMimeType : "text/plain");
            intent.putExtra(Intent.EXTRA_TITLE, pendingExportFileName != null ? pendingExportFileName : "UtopiaMusic.log");
            startActivityForResult(intent, REQUEST_CODE_SAVE_FILE);
        } catch (Exception e) {
            finishExportWithError(e.getMessage() != null ? e.getMessage() : "Failed to open file picker");
        }
    }

    @Override
    public void onRequestPermissionsResult(
            int requestCode,
            @NonNull String[] permissions,
            @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQUEST_CODE_STORAGE_PERMISSION) {
            if (pendingExportResult == null) return;
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                launchCreateDocumentPicker();
            } else {
                // SAF CreateDocument can still work without legacy permission on Android 4.4+,
                // but report permission_denied cleanly if user explicitly denies on API <= 28.
                Map<String, Object> res = new HashMap<>();
                res.put("status", "permission_denied");
                res.put("message", "Storage permission denied");
                MethodChannel.Result cb = pendingExportResult;
                clearPendingExport();
                cb.success(res);
            }
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, @Nullable Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != REQUEST_CODE_SAVE_FILE || pendingExportResult == null) {
            return;
        }
        if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
            Map<String, Object> res = new HashMap<>();
            res.put("status", "cancelled");
            MethodChannel.Result cb = pendingExportResult;
            clearPendingExport();
            cb.success(res);
            return;
        }
        Uri uri = data.getData();
        byte[] bytes = pendingExportBytes;
        MethodChannel.Result cb = pendingExportResult;
        clearPendingExport();
        try (OutputStream out = getContentResolver().openOutputStream(uri)) {
            if (out == null || bytes == null) {
                Map<String, Object> res = new HashMap<>();
                res.put("status", "error");
                res.put("message", "Unable to open destination stream");
                cb.success(res);
                return;
            }
            out.write(bytes);
            out.flush();
            Map<String, Object> res = new HashMap<>();
            res.put("status", "saved");
            res.put("path", uri.toString());
            cb.success(res);
        } catch (Exception e) {
            Map<String, Object> res = new HashMap<>();
            res.put("status", "error");
            res.put("message", e.getMessage() != null ? e.getMessage() : "Write failed");
            cb.success(res);
        }
    }

    private void finishExportWithError(@NonNull String message) {
        if (pendingExportResult == null) return;
        Map<String, Object> res = new HashMap<>();
        res.put("status", "error");
        res.put("message", message);
        MethodChannel.Result cb = pendingExportResult;
        clearPendingExport();
        cb.success(res);
    }

    private void clearPendingExport() {
        pendingExportResult = null;
        pendingExportBytes = null;
        pendingExportFileName = null;
        pendingExportMimeType = null;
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
