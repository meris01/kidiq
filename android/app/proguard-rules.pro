# flutter_local_notifications stores scheduled notifications as Gson JSON
# and deserializes them via reflection when the alarm fires. R8 obfuscation
# breaks that ("Missing type parameter" crash in ScheduledNotificationReceiver)
# unless these types keep their signatures.
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses
-keep class * extends com.google.gson.reflect.TypeToken
-keep public class * implements java.lang.reflect.Type
-dontwarn com.google.gson.**
