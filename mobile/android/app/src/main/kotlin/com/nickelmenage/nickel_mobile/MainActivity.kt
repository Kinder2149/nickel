package com.nickelmenage.nickel_mobile

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Bloc « Mes notifications » de Paramètres : lire la limite de batterie et
// ouvrir les écrans de réglage Android. Aucune permission n'est demandée.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nickel/reglages")
            .setMethodCallHandler { appel, reponse ->
                val fiche = Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", packageName, null)
                )
                when (appel.method) {
                    "batterieSansLimite" -> reponse.success(
                        (getSystemService(POWER_SERVICE) as PowerManager)
                            .isIgnoringBatteryOptimizations(packageName)
                    )
                    "ouvrirNotifications" -> {
                        startActivity(
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                            } else {
                                fiche
                            }
                        )
                        reponse.success(null)
                    }
                    // Fiche de l'application : sa partie « Batterie » est
                    // directement celle de Nickel.
                    "ouvrirBatterie" -> {
                        startActivity(fiche)
                        reponse.success(null)
                    }
                    else -> reponse.notImplemented()
                }
            }
    }
}
