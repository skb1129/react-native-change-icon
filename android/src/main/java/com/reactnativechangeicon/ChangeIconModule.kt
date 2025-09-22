package com.reactnativechangeicon

import android.app.Activity
import android.app.Application
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.util.Log
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReactContextBaseJavaModule
import com.facebook.react.bridge.ReactMethod
import com.facebook.react.module.annotations.ReactModule

@ReactModule(name = ChangeIconModule.NAME)
class ChangeIconModule(
    reactContext: ReactApplicationContext,
    private val packageName: String
) : ReactContextBaseJavaModule(reactContext), Application.ActivityLifecycleCallbacks {

    private val classesToKill = mutableSetOf<String>()
    private var iconChanged = false
    private var currentLaunchClassName = ""

    override fun getName(): String = NAME

    private fun getLaunchClassName(): String {
        if (currentLaunchClassName.isEmpty()) {
            val activity = currentActivity
            val packageManager = activity?.packageManager
            try {
                val intent = packageManager?.getLaunchIntentForPackage(packageName)
                currentLaunchClassName = intent?.resolveActivity(packageManager)?.className ?: ""
                if (currentLaunchClassName.endsWith("Activity")) {
                    currentLaunchClassName = currentLaunchClassName.substring(0, currentLaunchClassName.length - 8)
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error getting launch class name", e)
            }
        }
        return currentLaunchClassName
    }

    @ReactMethod
    fun getIcon(promise: Promise) {
        try {
            val launchClassName = getLaunchClassName().split(".").last()
            promise.resolve(launchClassName)
        } catch (e: Exception) {
            promise.reject("GET_ICON_ERROR", e)
        }
    }

    @ReactMethod
    fun changeIcon(className: String?, promise: Promise) {
        try {
            val activity = currentActivity ?: throw Exception("Activity is null")
            val packageManager = activity.packageManager
            val launchClassName = getLaunchClassName()
            
            if (className == launchClassName) {
                promise.reject("ICON_ALREADY_USED", "This icon is already in use")
                return
            }

            val componentName = ComponentName(
                packageName,
                if (className == "Default" || className == null) "$packageName.MainActivity"
                else "$packageName.$className"
            )

            packageManager.setComponentEnabledSetting(
                componentName,
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                PackageManager.DONT_KILL_APP
            )

            classesToKill.add(activity.javaClass.name)
            iconChanged = true
            promise.resolve(className ?: "Default")

        } catch (e: Exception) {
            promise.reject("CHANGE_ICON_ERROR", e)
        }
    }

    @ReactMethod
    fun resetIcon(promise: Promise) {
        changeIcon("Default", promise)
    }

    // Activity Lifecycle Methods
    override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {
        if (iconChanged && classesToKill.contains(activity.javaClass.name)) {
            iconChanged = false
            classesToKill.clear()
            activity.runOnUiThread {
                activity.recreate()
            }
        }
    }

    override fun onActivityStarted(activity: Activity) {}
    override fun onActivityResumed(activity: Activity) {}
    override fun onActivityPaused(activity: Activity) {}
    override fun onActivityStopped(activity: Activity) {}
    override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
    override fun onActivityDestroyed(activity: Activity) {}

    companion object {
        const val NAME = "ChangeIcon"
        private const val TAG = "ReactNativeChangeIcon"
    }
}