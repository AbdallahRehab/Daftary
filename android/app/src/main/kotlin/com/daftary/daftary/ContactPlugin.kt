package com.daftary.daftary

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.ContactsContract.CommonDataKinds.Phone
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * 024: picks one phone number from the system contact list.
 *
 * `ACTION_PICK` on the phone table opens the contacts app and grants read
 * access to the picked row only, so the app declares no `READ_CONTACTS`.
 */
class ContactPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {

    private var channel: MethodChannel? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var pending: MethodChannel.Result? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "pick") {
            result.notImplemented()
            return
        }
        val activity = activityBinding?.activity
        if (activity == null || pending != null) {
            result.error("unavailable", null, null)
            return
        }
        pending = result
        try {
            activity.startActivityForResult(
                Intent(Intent.ACTION_PICK, Phone.CONTENT_URI),
                REQUEST_CODE,
            )
        } catch (e: ActivityNotFoundException) {
            pending = null
            result.error("unavailable", null, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        val uri = data?.data
        val resolver = activityBinding?.activity?.contentResolver
        if (resultCode != Activity.RESULT_OK || uri == null || resolver == null) {
            result.success(null)
            return true
        }
        try {
            val columns = arrayOf(Phone.DISPLAY_NAME, Phone.NUMBER)
            val contact = resolver.query(uri, columns, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    mapOf(
                        "name" to (cursor.getString(0) ?: ""),
                        "phone" to (cursor.getString(1) ?: ""),
                    )
                } else {
                    null
                }
            }
            result.success(contact)
        } catch (e: SecurityException) {
            result.error("unavailable", null, null)
        }
        return true
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
    }

    companion object {
        const val CHANNEL = "com.daftary.daftary/contacts"
        private const val REQUEST_CODE = 24001
    }
}
