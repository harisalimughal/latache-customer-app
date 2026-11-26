package com.latache.customer

import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity, not FlutterActivity: the Stripe SDK presents its
// payment sheet through the support fragment manager.
class MainActivity : FlutterFragmentActivity()
