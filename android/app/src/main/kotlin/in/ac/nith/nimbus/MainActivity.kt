package `in`.ac.nith.nimbus

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.WindowInsets
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nimbus/settings")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    val uri = Uri.fromParts("package", packageName, null)
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri))
                    result.success(null)
                } else if (call.method == "buttonsInset") {
                    result.success(buttonsInset())
                } else {
                    result.notImplemented()
                }
            }
    }

    /// Height in pixels of the on-screen navigation buttons, 0 when the phone
    /// uses gestures or hides them, and -1 when this Android version cannot say.
    private fun buttonsInset(): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return -1
        val insets = window.decorView.rootWindowInsets ?: return -1
        return insets.getInsets(WindowInsets.Type.tappableElement()).bottom
    }
}
