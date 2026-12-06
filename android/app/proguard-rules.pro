# ML Kit text recognition references the Chinese, Devanagari, Japanese and
# Korean models, which the app doesn't ship (only Latin digits are read).
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit (and the Firebase component runtime it is built on) creates its
# component registrars by reflection, through their default constructors.
# R8 sees no caller, strips the constructors, and the registrars then fail
# to load without a word: MlKitContext has no components, and every
# recognizer call fails with a NullPointerException in a release build
# (debug builds don't shrink, so they work).
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    <init>();
}
