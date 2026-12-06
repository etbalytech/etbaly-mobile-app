package com.etba3lydm.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.etba3lydm.app/whatsapp")
            .setMethodCallHandler { call, result ->
                if (call.method != "openChat") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val phone = call.argument<String>("phone").orEmpty()
                if (!phone.matches(Regex("[1-9][0-9]{6,14}"))) {
                    result.error("invalid_phone", "Expected an international phone number", null)
                    return@setMethodCallHandler
                }
                result.success(openChat(phone, call.argument<String>("title")))
            }
    }

    private fun openChat(phone: String, title: String?): Boolean {
        val links = listOf(Uri.parse("whatsapp://send?phone=$phone"), Uri.parse("https://wa.me/$phone"))
        val clients = listOf("com.whatsapp", "com.whatsapp.w4b").mapNotNull { client ->
            links.map { Intent(Intent.ACTION_VIEW, it).setPackage(client) }
                .firstOrNull { it.resolveActivity(packageManager) != null }
        }
        if (clients.isEmpty()) return false
        val intent = if (clients.size == 1) clients.first() else {
            Intent.createChooser(clients.first(), title)
                .putExtra(Intent.EXTRA_INITIAL_INTENTS, clients.drop(1).toTypedArray())
        }
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }
}
