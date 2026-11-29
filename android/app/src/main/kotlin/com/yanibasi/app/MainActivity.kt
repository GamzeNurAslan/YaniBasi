package com.yanibasi.app

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity: health paketi izin isteğini bununla gösterir (M7.11).
class MainActivity : FlutterFragmentActivity() {
    // BT7.H3: Health Connect izin ekranındaki "gizlilik politikası" bağlantısı
    // uygulamayı aşağıdaki eylemlerle açar; o zaman gizlilik ekranı gösterilir.
    override fun getInitialRoute(): String? =
        if (isHealthConnectPrivacy(intent)) PRIVACY_ROUTE else super.getInitialRoute()

    // Uygulama zaten açıkken (singleTop) gelen istek.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (isHealthConnectPrivacy(intent)) {
            flutterEngine?.navigationChannel?.pushRouteInformation(PRIVACY_ROUTE)
        }
    }

    private fun isHealthConnectPrivacy(intent: Intent?): Boolean =
        intent?.action in PRIVACY_ACTIONS

    companion object {
        // lib/features/health_import/domain/health_connect_privacy.dart ile aynı.
        private const val PRIVACY_ROUTE = "/gizlilik/health-connect"
        private val PRIVACY_ACTIONS = setOf(
            "androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE", // Android 13 ve altı
            "android.intent.action.VIEW_PERMISSION_USAGE", // Android 14 ve üstü
        )
    }
}
