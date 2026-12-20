#!/bin/bash
set -e
mkdir -p Glassen/app/src/main/java/com/glassen/app/xposed
mkdir -p Glassen/app/src/main/java/com/glassen/app/notif
mkdir -p Glassen/app/src/main/java/com/glassen/app/widget
mkdir -p Glassen/app/src/main/assets
mkdir -p Glassen/app/src/main/res/values
mkdir -p Glassen/app/src/main/res/layout
mkdir -p Glassen/app/src/main/res/xml
mkdir -p Glassen/app/src/main/res/drawable

cat > Glassen/gradle.properties << 'EOF'
android.useAndroidX=true
android.enableJetifier=true
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
EOF

cat > Glassen/settings.gradle.kts << 'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google(); mavenCentral()
        maven("https://api.xposed.info/")
    }
}
rootProject.name = "Glassen"
include(":app")
EOF

cat > Glassen/build.gradle.kts << 'EOF'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF

cat > Glassen/app/build.gradle.kts << 'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.glassen.app"
    compileSdk = 34
    defaultConfig {
        applicationId = "com.glassen.app"
        minSdk = 30
        targetSdk = 34
        versionCode = 3
        versionName = "3.0-senp"
    }
    buildTypes { release { isMinifyEnabled = false } }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    buildFeatures { compose = true; buildConfig = true }
    composeOptions { kotlinCompilerExtensionVersion = "1.5.14" }
}
dependencies {
    compileOnly("de.robv.android.xposed:api:82")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("androidx.compose.material3:material3:1.2.1")
    implementation("androidx.compose.ui:ui:1.6.7")
    implementation("androidx.activity:activity-compose:1.9.1")
}
EOF

cat > Glassen/app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <application
        android:allowBackup="false"
        android:label="@string/app_name"
        android:icon="@drawable/ic_launcher"
        android:roundIcon="@drawable/ic_launcher"
        android:theme="@style/Theme.Glassen">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <service
            android:name=".notif.GlassenNotificationListener"
            android:permission="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE"
            android:exported="true">
            <intent-filter>
                <action android:name="android.service.notification.NotificationListenerService" />
            </intent-filter>
        </service>
        <receiver android:name=".widget.GlassWidgetProvider" android:exported="true">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data android:name="android.appwidget.provider"
                android:resource="@xml/glass_widget_info" />
        </receiver>
        <meta-data android:name="xposedmodule" android:value="true" />
        <meta-data android:name="xposeddescription"
            android:value="Glassen Liquid Glass XOS/HiOS/AOSP by senp" />
        <meta-data android:name="xposedminversion" android:value="93" />
        <meta-data android:name="xposedscope" android:resource="@array/xposed_scope" />
    </application>
</manifest>
EOF

printf 'com.glassen.app.xposed.GlassenEntry' > Glassen/app/src/main/assets/xposed_init

cat > Glassen/app/src/main/res/values/all.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Glassen by senp</string>
    <style name="Theme.Glassen" parent="Theme.Material3.DayNight.NoActionBar" />
    <string-array name="xposed_scope">
        <item>com.android.systemui</item>
        <item>com.transsion.XOSLauncher</item>
        <item>com.android.launcher3</item>
    </string-array>
</resources>
EOF

cat > Glassen/app/src/main/res/layout/widget_glass.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="76dp" android:layout_height="76dp"
    android:background="@drawable/glass_bg" android:padding="10dp">
    <ImageView android:id="@+id/widgetIcon"
        android:layout_width="match_parent" android:layout_height="match_parent"
        android:layout_gravity="center" android:contentDescription="Glassen" />
</FrameLayout>
EOF

cat > Glassen/app/src/main/res/xml/glass_widget_info.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="60dp" android:minHeight="60dp"
    android:targetCellWidth="1" android:targetCellHeight="1"
    android:resizeMode="none" android:widgetCategory="home_screen"
    android:initialLayout="@layout/widget_glass" />
EOF

cat > Glassen/app/src/main/res/drawable/glass_bg.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#33FFFFFF" />
    <corners android:radius="22dp" />
    <stroke android:width="1dp" android:color="#66FFFFFF" />
</shape>
EOF

cat > Glassen/app/src/main/res/drawable/ic_launcher.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#6688CCFF"
        android:pathData="M54,54m-38,0a38,38 0,1 1,76 0a38,38 0,1 1,-76 0"/>
    <path android:fillColor="#FFFFFFFF" android:fillAlpha="0.55"
        android:pathData="M54,54m-24,0a24,24 0,1 1,48 0a24,24 0,1 1,-48 0"/>
</vector>
EOF

cat > Glassen/app/src/main/java/com/glassen/app/Prefs.kt << 'EOF'
package com.glassen.app
object Prefs {
    const val FILE = "glassen_prefs"
    const val KEY_BLUR = "glass_blur"
    const val KEY_ALPHA = "glass_alpha"
    const val KEY_RADIUS = "glass_radius"
    const val KEY_SYSUI_ON = "sysui_enabled"
    const val KEY_LAUNCHER_ON = "launcher_enabled"
    const val KEY_QS_TILES = "qs_tiles_enabled"
    const val KEY_LOCKSCREEN = "lockscreen_enabled"
    const val KEY_RIPPLE = "glass_ripple"
    const val KEY_REFRACTION = "glass_refraction"
    const val KEY_CHROMATIC = "glass_chromatic"
    const val KEY_HIGHLIGHT = "glass_highlight"
    const val KEY_STATIC_BACKDROP = "static_backdrop"
    const val KEY_RECENTS = "recents_enabled"
    const val KEY_VOLUME = "volume_enabled"
    const val KEY_POWER = "power_enabled"
    const val KEY_DYNAMIC_BACKDROP = "dynamic_backdrop"
    const val KEY_PARALLAX = "recents_parallax"
    const val DEF_BLUR = 6
    const val DEF_ALPHA = 130
    const val DEF_RADIUS = 22
    const val DEF_REFRACTION = 0.18f
    const val DEF_CHROMATIC = 0.06f
    const val DEF_HIGHLIGHT = 0.20f
    const val DEF_PARALLAX = 0.04f
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/GlassenEntry.kt << 'EOF'
package com.glassen.app.xposed
import com.glassen.app.BuildConfig
import com.glassen.app.Prefs
import de.robv.android.xposed.*
import de.robv.android.xposed.callbacks.XC_LoadPackage
import java.io.File
class GlassenEntry : IXposedHookZygoteInit, IXposedHookLoadPackage {
    companion object {
        lateinit var prefs: XSharedPreferences
        fun log(msg: String) = XposedBridge.log("[Glassen] $msg")
        fun safeMode(): Boolean = File("/data/local/tmp/glassen_safe").exists()
    }
    override fun initZygote(startupParam: IXposedHookZygoteInit.StartupParam) {
        prefs = XSharedPreferences(BuildConfig.APPLICATION_ID, Prefs.FILE)
        prefs.makeWorldReadable(); prefs.reload(); log("Zygote init")
    }
    override fun handleLoadPackage(lpparam: XC_LoadPackage.LoadPackageParam) {
        prefs.reload()
        val pkg = lpparam.packageName
        log("Load: $pkg")
        if (safeMode()) { log("Safe mode active"); return }
        when (pkg) {
            "com.android.systemui" -> {
                if (!prefs.getBoolean(Prefs.KEY_SYSUI_ON, true)) return
                run { SystemUIHook.apply(lpparam) }
                run { TranssionHook.apply(lpparam) }
                if (prefs.getBoolean(Prefs.KEY_QS_TILES, false)) run { QSHook.apply(lpparam) }
                if (prefs.getBoolean(Prefs.KEY_LOCKSCREEN, true)) run { LockScreenHook.apply(lpparam) }
                if (prefs.getBoolean(Prefs.KEY_RECENTS, true)) run { RecentsHook.apply(lpparam) }
                if (prefs.getBoolean(Prefs.KEY_VOLUME, true)) run { VolumeHook.apply(lpparam) }
                if (prefs.getBoolean(Prefs.KEY_POWER, true)) run { PowerMenuHook.apply(lpparam) }
            }
            "com.transsion.XOSLauncher",
            "com.android.launcher3" -> {
                if (!prefs.getBoolean(Prefs.KEY_LAUNCHER_ON, true)) return
                run { LauncherHook.apply(lpparam) }
                run { TranssionHook.apply(lpparam) }
            }
        }
    }
    private inline fun run(block: () -> Unit) {
        try { block() } catch (t: Throwable) { log("Err: ${t.message}") }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/GlassRenderer.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.RenderEffect
import android.graphics.Shader
import android.graphics.drawable.ColorDrawable
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.view.View
import com.glassen.app.Prefs
object GlassRenderer {
    fun apply(view: View?) {
        if (view == null) return
        try {
            val r = view.resources.displayMetrics.density
            val blur = GlassenEntry.prefs.getInt(Prefs.KEY_BLUR, Prefs.DEF_BLUR).coerceIn(0, 25)
            val alpha = GlassenEntry.prefs.getInt(Prefs.KEY_ALPHA, Prefs.DEF_ALPHA).coerceIn(0, 255)
            val radius = GlassenEntry.prefs.getInt(Prefs.KEY_RADIUS, Prefs.DEF_RADIUS).coerceIn(0, 64)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && blur > 0) {
                view.setRenderEffect(RenderEffect.createBlurEffect(blur * r, blur * r, Shader.TileMode.CLAMP))
            }
            view.background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = radius * r
                setColor(Color.argb(alpha, 255, 255, 255))
                setStroke((1f * r).toInt(), Color.argb(90, 255, 255, 255))
            }
            view.clipToOutline = true
            view.elevation = 0f
        } catch (t: Throwable) { GlassenEntry.log("apply fail: ${t.message}") }
    }
    fun reset(view: View?) {
        try {
            view?.background = ColorDrawable(Color.TRANSPARENT)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) view?.setRenderEffect(null)
        } catch (_: Throwable) {}
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/LiquidGlassShader.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.BitmapShader
import android.graphics.RenderEffect
import android.graphics.RuntimeShader
import android.graphics.Shader
import android.os.Build
import android.view.View
import com.glassen.app.Prefs
object LiquidGlassShader {
    private const val SHADER = """
        uniform shader input;
        uniform shader backdrop;
        uniform float2 resolution;
        uniform float refraction;
        uniform float chromatic;
        uniform float highlight;
        uniform float backdropMix;
        half4 main(float2 coord) {
            float2 center = resolution * 0.5;
            float2 p = coord - center;
            float radius = min(resolution.x, resolution.y) * 0.42;
            float d = length(max(abs(p) - resolution * 0.5 + radius, 0.0)) - radius;
            float2 grad = normalize(p);
            float2 offset = grad * refraction * smoothstep(0.0, 1.0, -d / radius);
            half4 base;
            base.r = input.eval(coord + offset * (1.0 + chromatic)).r;
            base.g = input.eval(coord + offset).g;
            base.b = input.eval(coord + offset * (1.0 - chromatic)).b;
            base.a = input.eval(coord).a;
            half4 back = backdrop.eval(coord + offset);
            base.rgb = mix(base.rgb, back.rgb, backdropMix);
            float h = smoothstep(0.75, 1.0, -d / radius) * highlight;
            base.rgb += h;
            return base;
        }
    """
    fun apply(view: View) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) { GlassRenderer.apply(view); return }
        try {
            val r = view.resources.displayMetrics.density
            val blur = GlassenEntry.prefs.getInt(Prefs.KEY_BLUR, Prefs.DEF_BLUR).coerceIn(0, 25)
            val refraction = GlassenEntry.prefs.getFloat(Prefs.KEY_REFRACTION, Prefs.DEF_REFRACTION).coerceIn(0f, 1.5f)
            val chromatic = GlassenEntry.prefs.getFloat(Prefs.KEY_CHROMATIC, Prefs.DEF_CHROMATIC).coerceIn(0f, 0.5f)
            val highlight = GlassenEntry.prefs.getFloat(Prefs.KEY_HIGHLIGHT, Prefs.DEF_HIGHLIGHT).coerceIn(0f, 0.6f)
            val backdropBmp = DynamicBackdrop.get(view.context, view)
            val shader = RuntimeShader(SHADER).apply {
                setFloatUniform("resolution", view.width.toFloat().coerceAtLeast(1f), view.height.toFloat().coerceAtLeast(1f))
                setFloatUniform("refraction", refraction)
                setFloatUniform("chromatic", chromatic)
                setFloatUniform("highlight", highlight)
                setFloatUniform("backdropMix", if (backdropBmp != null) 0.25f else 0f)
                if (backdropBmp != null) setInputShader("backdrop",
                    BitmapShader(backdropBmp, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP))
            }
            val blurEffect = RenderEffect.createBlurEffect(blur * r, blur * r, Shader.TileMode.CLAMP)
            val shaderEffect = RenderEffect.createRuntimeShaderEffect(shader, "input")
            view.setRenderEffect(RenderEffect.createChainEffect(shaderEffect, blurEffect))
        } catch (t: Throwable) {
            GlassenEntry.log("LiquidGlassShader fail: ${t.message}")
            GlassRenderer.apply(view)
        }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/StaticBackdrop.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Bitmap
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.PixelCopy
import android.view.View
import android.view.ViewRootImpl
import com.glassen.app.Prefs
import java.lang.reflect.Field
object StaticBackdrop {
    private const val TAG = "glassen_backdrop"
    fun captureIfNeeded(view: View) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        if (!GlassenEntry.prefs.getBoolean(Prefs.KEY_STATIC_BACKDROP, false)) return
        if (view.getTag(TAG) != null) return
        try {
            val root = view.rootView
            val loc = IntArray(2); view.getLocationInWindow(loc)
            val bmp = Bitmap.createBitmap(root.width, root.height, Bitmap.Config.ARGB_8888)
            val window = getWindow(root) ?: return
            PixelCopy.request(window, bmp, { result ->
                if (result == PixelCopy.SUCCESS) {
                    val w = view.width.coerceAtMost(bmp.width - loc[0])
                    val h = view.height.coerceAtMost(bmp.height - loc[1])
                    if (w > 0 && h > 0) view.setTag(TAG, Bitmap.createBitmap(bmp, loc[0], loc[1], w, h))
                }
            }, Handler(Looper.getMainLooper()))
        } catch (t: Throwable) { GlassenEntry.log("StaticBackdrop fail: ${t.message}") }
    }
    fun get(view: View): Bitmap? = view.getTag(TAG) as? Bitmap
    private fun getWindow(view: View): android.view.Window? {
        try {
            val f: Field = ViewRootImpl::class.java.getDeclaredField("mWindow")
            f.isAccessible = true
            val impl = getViewRootImpl(view) ?: return null
            return f.get(impl) as? android.view.Window
        } catch (_: Throwable) { return null }
    }
    private fun getViewRootImpl(view: View): ViewRootImpl? {
        try {
            val f = View::class.java.getDeclaredField("mAttachInfo")
            f.isAccessible = true
            val info = f.get(view) ?: return null
            val f2 = info.javaClass.getDeclaredField("mViewRootImpl")
            f2.isAccessible = true
            return f2.get(info) as? ViewRootImpl
        } catch (_: Throwable) { return null }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/DynamicBackdrop.kt << 'EOF'
package com.glassen.app.xposed
import android.app.WallpaperManager
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import com.glassen.app.Prefs
object DynamicBackdrop {
    private var cached: Bitmap? = null
    fun get(context: Context, view: View): Bitmap? {
        if (!GlassenEntry.prefs.getBoolean(Prefs.KEY_DYNAMIC_BACKDROP, true)) {
            return StaticBackdrop.get(view)
        }
        if (cached != null) return cached
        return try {
            val wm = WallpaperManager.getInstance(context)
            val d = wm.drawable ?: return StaticBackdrop.get(view)
            val bmp = Bitmap.createBitmap(d.intrinsicWidth.coerceAtMost(1080), d.intrinsicHeight.coerceAtMost(2340), Bitmap.Config.ARGB_8888)
            val c = Canvas(bmp)
            d.setBounds(0, 0, bmp.width, bmp.height); d.draw(c)
            cached = bmp; bmp
        } catch (t: Throwable) {
            GlassenEntry.log("DynamicBackdrop fail: ${t.message}")
            StaticBackdrop.get(view)
        }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/SystemUIHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object SystemUIHook {
    private val panelClasses = listOf(
        "com.android.systemui.shade.NotificationPanelView",
        "com.android.systemui.statusbar.phone.NotificationPanelView",
        "com.android.systemui.statusbar.phone.NotificationPanelViewController",
        "com.android.systemui.shade.NotificationShadeWindowView")
    private val rowClasses = listOf(
        "com.android.systemui.statusbar.notification.row.ExpandableNotificationRow",
        "com.android.systemui.statusbar.ExpandableNotificationRow")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        panelClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Panel: $name")
            val cb = object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    (p.thisObject as? View)?.let { LiquidGlassShader.apply(it) }
                }
            }
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", cb)
            XposedBridge.hookAllMethods(c, "onFinishInflate", cb)
        }
        rowClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Row: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    val v = p.thisObject as? View ?: return
                    try {
                        val r = v.resources.displayMetrics.density
                        val alpha = GlassenEntry.prefs.getInt(com.glassen.app.Prefs.KEY_ALPHA, com.glassen.app.Prefs.DEF_ALPHA).coerceIn(0, 255)
                        v.background = GradientDrawable().apply {
                            cornerRadius = 18f * r
                            setColor(Color.argb(alpha, 255, 255, 255))
                            setStroke((1f * r).toInt(), Color.argb(70, 255, 255, 255))
                        }
                        v.clipToOutline = true
                    } catch (_: Throwable) {}
                }
            })
        }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/LauncherHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object LauncherHook {
    private val iconClasses = listOf(
        "com.android.launcher3.BubbleTextView",
        "com.transsion.XOSLauncher.BubbleTextView")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        iconClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Icon: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    val v = p.thisObject as? View ?: return
                    try {
                        val r = v.resources.displayMetrics.density
                        v.background = GradientDrawable().apply {
                            shape = GradientDrawable.OVAL
                            setColor(Color.argb(70, 255, 255, 255))
                            setStroke((1f * r).toInt(), Color.argb(110, 255, 255, 255))
                        }
                        v.clipToOutline = true
                    } catch (_: Throwable) {}
                }
            })
        }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/QSHook.kt << 'EOF'
package com.glassen.app.xposed
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object QSHook {
    private val tileClasses = listOf(
        "com.android.systemui.qs.tileimpl.QSTileViewImpl",
        "com.android.systemui.qs.tileimpl.QSTileView",
        "com.android.systemui.qs.QSTileView")
    private val containerClasses = listOf(
        "com.android.systemui.qs.QSContainerImplView",
        "com.android.systemui.qs.QSContainerImpl",
        "com.android.systemui.qs.QSPanel")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        tileClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("QS tile: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    (p.thisObject as? View)?.let { applyTile(it) }
                }
            })
        }
        containerClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("QS container: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    (p.thisObject as? View)?.let { LiquidGlassShader.apply(it) }
                }
            })
        }
    }
    private fun applyTile(view: View) {
        try {
            val r = view.resources.displayMetrics.density
            val bg = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 28f * r
                setColor(Color.argb(120, 255, 255, 255))
                setStroke((1f * r).toInt(), Color.argb(100, 255, 255, 255))
            }
            view.background = RippleDrawable(ColorStateList.valueOf(Color.argb(80, 255, 255, 255)), bg, null)
            view.clipToOutline = true; view.elevation = 0f
        } catch (t: Throwable) { GlassenEntry.log("tile fail: ${t.message}") }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/LockScreenHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object LockScreenHook {
    private val clockClasses = listOf(
        "com.android.systemui.keyguard.KeyguardClockSwitch",
        "com.android.systemui.keyguard.KeyguardStatusView",
        "com.android.systemui.keyguard.KeyguardSliceView")
    private val mediaClasses = listOf("com.android.systemui.media.MediaControlPanel")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        clockClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Lock clock: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    (p.thisObject as? View)?.let { applyCard(it, 24, 90) }
                }
            })
        }
        mediaClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Lock media: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    (p.thisObject as? View)?.let { applyCard(it, 22, 130) }
                }
            })
        }
    }
    private fun applyCard(view: View, radiusDp: Int, alpha: Int) {
        try {
            val r = view.resources.displayMetrics.density
            view.background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = radiusDp * r
                setColor(Color.argb(alpha, 255, 255, 255))
                setStroke((1f * r).toInt(), Color.argb(90, 255, 255, 255))
            }
            view.clipToOutline = true
            LiquidGlassShader.apply(view)
        } catch (t: Throwable) { GlassenEntry.log("card fail: ${t.message}") }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/TranssionHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object TranssionHook {
    private val panelClasses = listOf(
        "com.android.systemui.shade.NotificationPanelView",
        "com.android.systemui.statusbar.phone.NotificationPanelView",
        "com.transsion.systemui.statusbar.phone.NotificationPanelView",
        "com.transsion.systemui.shade.NotificationPanelView")
    private val qsTileClasses = listOf(
        "com.android.systemui.qs.tileimpl.QSTileViewImpl",
        "com.android.systemui.qs.tileimpl.QSTileView",
        "com.transsion.systemui.qs.tileimpl.QSTileView")
    private val lockClasses = listOf(
        "com.android.systemui.keyguard.KeyguardClockSwitch",
        "com.transsion.systemui.keyguard.KeyguardClockView")
    private val launcherIconClasses = listOf(
        "com.android.launcher3.BubbleTextView",
        "com.transsion.XOSLauncher.BubbleTextView")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        when (lpparam.packageName) {
            "com.android.systemui" -> hookSystemUI(cl)
            "com.transsion.XOSLauncher", "com.android.launcher3" -> hookLauncher(cl)
        }
    }
    private fun hookSystemUI(cl: ClassLoader) {
        panelClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Transsion panel: $name"); hookLiquid(c)
        }
        qsTileClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Transsion QS: $name"); hookLiquid(c)
        }
        lockClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Transsion lock: $name"); hookLiquid(c)
        }
    }
    private fun hookLauncher(cl: ClassLoader) {
        launcherIconClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Transsion icon: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    val v = p.thisObject as? View ?: return
                    try {
                        val r = v.resources.displayMetrics.density
                        v.background = GradientDrawable().apply {
                            shape = GradientDrawable.OVAL
                            setColor(Color.argb(70, 255, 255, 255))
                            setStroke((1f * r).toInt(), Color.argb(120, 255, 255, 255))
                        }
                        v.clipToOutline = true
                    } catch (_: Throwable) {}
                }
            })
        }
    }
    private fun hookLiquid(clazz: Class<*>) {
        val cb = object : XC_MethodHook() {
            override fun afterHookedMethod(p: MethodHookParam) {
                val v = p.thisObject as? View ?: return
                StaticBackdrop.captureIfNeeded(v)
                LiquidGlassShader.apply(v)
            }
        }
        XposedBridge.hookAllMethods(clazz, "onAttachedToWindow", cb)
        XposedBridge.hookAllMethods(clazz, "onFinishInflate", cb)
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/RecentsHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object RecentsHook {
    private val taskCardClasses = listOf(
        "com.android.systemui.recents.views.TaskView",
        "com.android.systemui.recents.TaskView",
        "com.transsion.systemui.recents.TaskView")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        taskCardClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Recents card: $name")
            XposedBridge.hookAllMethods(c, "onAttachedToWindow", object : XC_MethodHook() {
                override fun afterHookedMethod(p: MethodHookParam) {
                    (p.thisObject as? View)?.let { applyCard(it) }
                }
            })
        }
    }
    private fun applyCard(view: View) {
        try {
            val r = view.resources.displayMetrics.density
            val radius = GlassenEntry.prefs.getInt(com.glassen.app.Prefs.KEY_RADIUS, com.glassen.app.Prefs.DEF_RADIUS).coerceIn(0, 64) * r
            view.background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = radius
                setColor(Color.argb(100, 255, 255, 255))
                setStroke((1f * r).toInt(), Color.argb(120, 255, 255, 255))
            }
            view.clipToOutline = true; view.elevation = 6f * r
            LiquidGlassShader.apply(view)
        } catch (t: Throwable) { GlassenEntry.log("recents fail: ${t.message}") }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/VolumeHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object VolumeHook {
    private val volumeClasses = listOf(
        "com.android.systemui.volume.VolumeDialogImpl",
        "com.android.systemui.volume.VolumeDialog",
        "com.android.systemui.volume.VolumeDialogImplView",
        "com.transsion.systemui.volume.VolumeDialogImpl")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        volumeClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Volume: $name")
            listOf("onAttachedToWindow", "onStart", "show", "onShow").forEach { m ->
                XposedBridge.hookAllMethods(c, m, object : XC_MethodHook() {
                    override fun afterHookedMethod(p: MethodHookParam) {
                        (p.thisObject as? View)?.let { glass(it) }
                    }
                })
            }
        }
    }
    private fun glass(view: View) {
        try {
            val r = view.resources.displayMetrics.density
            view.background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 24f * r
                setColor(Color.argb(140, 255, 255, 255))
                setStroke((1f * r).toInt(), Color.argb(110, 255, 255, 255))
            }
            view.clipToOutline = true; view.elevation = 8f * r
            LiquidGlassShader.apply(view)
        } catch (t: Throwable) { GlassenEntry.log("vol fail: ${t.message}") }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/xposed/PowerMenuHook.kt << 'EOF'
package com.glassen.app.xposed
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.view.View
import de.robv.android.xposed.XC_MethodHook
import de.robv.android.xposed.XposedBridge
import de.robv.android.xposed.XposedHelpers
import de.robv.android.xposed.callbacks.XC_LoadPackage
object PowerMenuHook {
    private val powerClasses = listOf(
        "com.android.systemui.globalactions.GlobalActionsDialogLite",
        "com.android.systemui.globalactions.GlobalActionsDialog",
        "com.android.systemui.globalactions.GlobalActionsImpl",
        "com.transsion.systemui.globalactions.GlobalActionsDialog")
    fun apply(lpparam: XC_LoadPackage.LoadPackageParam) {
        val cl = lpparam.classLoader
        powerClasses.forEach { name ->
            val c = XposedHelpers.findClassIfExists(name, cl) ?: return@forEach
            GlassenEntry.log("Power: $name")
            listOf("onAttachedToWindow", "show", "onStart").forEach { m ->
                XposedBridge.hookAllMethods(c, m, object : XC_MethodHook() {
                    override fun afterHookedMethod(p: MethodHookParam) {
                        (p.thisObject as? View)?.let { glass(it) }
                    }
                })
            }
        }
    }
    private fun glass(view: View) {
        try {
            val r = view.resources.displayMetrics.density
            view.background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 28f * r
                setColor(Color.argb(150, 255, 255, 255))
                setStroke((1f * r).toInt(), Color.argb(120, 255, 255, 255))
            }
            view.clipToOutline = true
            LiquidGlassShader.apply(view)
        } catch (t: Throwable) { GlassenEntry.log("power fail: ${t.message}") }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/notif/GlassenNotificationListener.kt << 'EOF'
package com.glassen.app.notif
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
class GlassenNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/widget/GlassWidgetProvider.kt << 'EOF'
package com.glassen.app.widget
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import com.glassen.app.R
class GlassWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        ids.forEach { id ->
            val v = RemoteViews(context.packageName, R.layout.widget_glass)
            v.setImageViewResource(R.id.widgetIcon, R.drawable.ic_launcher)
            mgr.updateAppWidget(id, v)
        }
    }
}
EOF

cat > Glassen/app/src/main/java/com/glassen/app/MainActivity.kt << 'EOF'
package com.glassen.app
import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val sp = getSharedPreferences(Prefs.FILE, Context.MODE_PRIVATE)
        setContent {
            MaterialTheme {
                Surface {
                    Column(Modifier.padding(16.dp).verticalScroll(rememberScrollState())) {
                        Text("Glassen v3.0 — by senp", style = MaterialTheme.typography.headlineSmall)
                        Text("Liquid Glass untuk Infinix Hot 60i / XOS 15", style = MaterialTheme.typography.bodySmall)
                        Spacer(Modifier.height(12.dp))

                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Button(onClick = {
                                sp.edit()
                                    .putInt(Prefs.KEY_BLUR, 8).putInt(Prefs.KEY_ALPHA, 145)
                                    .putInt(Prefs.KEY_RADIUS, 26).putFloat(Prefs.KEY_REFRACTION, 0.22f)
                                    .putFloat(Prefs.KEY_CHROMATIC, 0.08f).putFloat(Prefs.KEY_HIGHLIGHT, 0.25f)
                                    .putBoolean(Prefs.KEY_QS_TILES, true).commit()
                            }) { Text("HyperOS") }
                            Button(onClick = {
                                sp.edit()
                                    .putInt(Prefs.KEY_BLUR, 10).putInt(Prefs.KEY_ALPHA, 160)
                                    .putInt(Prefs.KEY_RADIUS, 30).putFloat(Prefs.KEY_REFRACTION, 0.30f)
                                    .putFloat(Prefs.KEY_CHROMATIC, 0.12f).putFloat(Prefs.KEY_HIGHLIGHT, 0.35f)
                                    .putBoolean(Prefs.KEY_QS_TILES, false).commit()
                            }) { Text("iOS 27") }
                            Button(onClick = {
                                sp.edit()
                                    .putInt(Prefs.KEY_BLUR, 5).putInt(Prefs.KEY_ALPHA, 120)
                                    .putInt(Prefs.KEY_RADIUS, 20).putFloat(Prefs.KEY_REFRACTION, 0.14f)
                                    .putFloat(Prefs.KEY_CHROMATIC, 0.05f).putFloat(Prefs.KEY_HIGHLIGHT, 0.15f)
                                    .putBoolean(Prefs.KEY_QS_TILES, false).commit()
                            }) { Text("Hot 60i Safe") }
                        }

                        var blur by remember { mutableIntStateOf(sp.getInt(Prefs.KEY_BLUR, Prefs.DEF_BLUR)) }
                        var alpha by remember { mutableIntStateOf(sp.getInt(Prefs.KEY_ALPHA, Prefs.DEF_ALPHA)) }
                        var radius by remember { mutableIntStateOf(sp.getInt(Prefs.KEY_RADIUS, Prefs.DEF_RADIUS)) }
                        var refr by remember { mutableFloatStateOf(sp.getFloat(Prefs.KEY_REFRACTION, Prefs.DEF_REFRACTION)) }
                        var chrom by remember { mutableFloatStateOf(sp.getFloat(Prefs.KEY_CHROMATIC, Prefs.DEF_CHROMATIC)) }
                        var high by remember { mutableFloatStateOf(sp.getFloat(Prefs.KEY_HIGHLIGHT, Prefs.DEF_HIGHLIGHT)) }

                        ISlider("Blur", blur, 0..25) { blur = it; sp.edit().putInt(Prefs.KEY_BLUR, it).commit() }
                        ISlider("Alpha", alpha, 0..255) { alpha = it; sp.edit().putInt(Prefs.KEY_ALPHA, it).commit() }
                        ISlider("Radius", radius, 0..64) { radius = it; sp.edit().putInt(Prefs.KEY_RADIUS, it).commit() }
                        FSlider("Refraction", refr, 0f..1.5f) { refr = it; sp.edit().putFloat(Prefs.KEY_REFRACTION, it).commit() }
                        FSlider("Chromatic", chrom, 0f..0.5f) { chrom = it; sp.edit().putFloat(Prefs.KEY_CHROMATIC, it).commit() }
                        FSlider("Highlight", high, 0f..0.6f) { high = it; sp.edit().putFloat(Prefs.KEY_HIGHLIGHT, it).commit() }

                        Toggle("Aktif di SystemUI", sp.getBoolean(Prefs.KEY_SYSUI_ON, true)) {
                            sp.edit().putBoolean(Prefs.KEY_SYSUI_ON, it).commit()
                        }
                        Toggle("Aktif di XOS Launcher", sp.getBoolean(Prefs.KEY_LAUNCHER_ON, true)) {
                            sp.edit().putBoolean(Prefs.KEY_LAUNCHER_ON, it).commit()
                        }
                        Toggle("Glass QS Tiles", sp.getBoolean(Prefs.KEY_QS_TILES, false)) {
                            sp.edit().putBoolean(Prefs.KEY_QS_TILES, it).commit()
                        }
                        Toggle("Glass Lock Screen", sp.getBoolean(Prefs.KEY_LOCKSCREEN, true)) {
                            sp.edit().putBoolean(Prefs.KEY_LOCKSCREEN, it).commit()
                        }
                        Toggle("Glass Recents", sp.getBoolean(Prefs.KEY_RECENTS, true)) {
                            sp.edit().putBoolean(Prefs.KEY_RECENTS, it).commit()
                        }
                        Toggle("Glass Volume", sp.getBoolean(Prefs.KEY_VOLUME, true)) {
                            sp.edit().putBoolean(Prefs.KEY_VOLUME, it).commit()
                        }
                        Toggle("Glass Power Menu", sp.getBoolean(Prefs.KEY_POWER, true)) {
                            sp.edit().putBoolean(Prefs.KEY_POWER, it).commit()
                        }
                        Toggle("Dynamic Wallpaper Backdrop", sp.getBoolean(Prefs.KEY_DYNAMIC_BACKDROP, true)) {
                            sp.edit().putBoolean(Prefs.KEY_DYNAMIC_BACKDROP, it).commit()
                        }

                        Spacer(Modifier.height(12.dp))
                        Button(onClick = {
                            try { Runtime.getRuntime().exec(arrayOf("su", "-c", "killall com.android.systemui")) } catch (_: Throwable) {}
                        }, modifier = Modifier.fillMaxWidth()) { Text("Restart SystemUI (Root)") }
                        Spacer(Modifier.height(8.dp))
                        Text("Catatan: aktifkan modul di Vector, scope com.android.systemui & com.transsion.XOSLauncher, lalu soft reboot.", style = MaterialTheme.typography.bodySmall)
                    }
                }
            }
        }
    }
    @Composable fun ISlider(l: String, v: Int, r: IntRange, c: (Int) -> Unit) {
        Column(Modifier.padding(vertical = 4.dp)) {
            Text("$l: $v")
            Slider(value = v.toFloat(), onValueChange = { c(it.toInt()) }, valueRange = r.first.toFloat()..r.last.toFloat())
        }
    }
    @Composable fun FSlider(l: String, v: Float, r: ClosedFloatingPointRange<Float>, c: (Float) -> Unit) {
        Column(Modifier.padding(vertical = 4.dp)) {
            Text("$l: ${"%.2f".format(v)}")
            Slider(value = v, onValueChange = c, valueRange = r)
        }
    }
    @Composable fun Toggle(l: String, init: Boolean, c: (Boolean) -> Unit) {
        var chk by remember { mutableStateOf(init) }
        Row(Modifier.fillMaxWidth().padding(vertical = 4.dp), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(l, modifier = Modifier.weight(1f))
            Switch(checked = chk, onCheckedChange = { chk = it; c(it) })
        }
    }
}
EOF
echo "=== Glassen generated OK ==="
