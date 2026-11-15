# Suppress warnings for missing GMS SMS Retriever classes
# (referenced by pin_code_fields / flutter_sslcommerz but not used directly)
-dontwarn com.google.android.gms.auth.api.phone.SmsRetriever
-dontwarn com.google.android.gms.auth.api.phone.SmsRetrieverClient

# Keep flutter_sslcommerz plugin classes so R8 can resolve them at build time
-keep class com.sslwireless.sslcommerz.** { *; }
-keep class com.sslwireless.sslcommerzlibrary.** { *; }
# NOTE: no -dontwarn for com.sslwireless.** - missing SDK classes must fail the
# build instead of crashing plugin registration at runtime (white screen).
