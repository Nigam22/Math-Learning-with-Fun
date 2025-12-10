# Google AdMob & In-App Purchase Setup Guide

## Quick Setup Steps

### 1. Get Your AdMob App ID & Ad Unit IDs

1. Go to [Google AdMob Console](https://admob.google.com)
2. Sign in with your Google account
3. Create an AdMob account or sign into existing account
4. Click "Apps" → "Add app"
5. Select your platform (Android/iOS)
6. Get your **App ID** - you'll need this for both platforms

### 2. Create Ad Units

In AdMob Console:
- Click "Ad units" → "Create ad unit"
- Create the following:
  - **Banner Ad**: Select "Banner" format
  - **Interstitial Ad**: Select "Interstitial" format
  - **Rewarded Ad**: Select "Rewarded" format
- Copy each Ad Unit ID

### 3. Update Ad Unit IDs in Code

**File:** `lib/services/ads_service.dart`

```dart
// Replace these with your production Ad Unit IDs
static const String bannerAdUnitId = 'ca-app-pub-3897206764213087/3309366255';
static const String interstitialAdUnitId = 'ca-app-pub-3897206764213087/9491631224';
static const String rewardedAdUnitId = 'ca-app-pub-3897206764213087/2012311040';
```

### 4. Android Configuration

**File:** `android/app/src/main/AndroidManifest.xml`

Add this inside `<manifest>` tag:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-3897206764213087~8900604288"/>
```

Replace `ca-app-pub-3897206764213087~8900604288` with your AdMob App ID

### 5. iOS Configuration

**File:** `ios/Runner/Info.plist`

Add this inside the root `<dict>` tag:

```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-3897206764213087~8900604288</string>
```

Replace with your AdMob App ID

### 6. Create In-App Purchase Products

#### For Android (Google Play Console):
1. Go to [Google Play Console](https://play.google.com/console)
2. Select your app
3. Go to "Products" → "In-app products"
4. Click "Create in-app product"
5. Product ID: `remove_ads`
6. Title: "Remove Ads"
7. Description: "Remove all ads from the app"
8. Set price: ₹99 (or your preferred price)
9. Activate the product

#### For iOS (App Store Connect):
1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Select your app
3. Go to "Features" → "In-App Purchases"
4. Click "+"
5. Type: "Non-Consumable"
6. Reference Name: "Remove Ads"
7. Product ID: `remove_ads`
8. Set price: ₹99
9. Save

### 7. Testing

**Using Test Ad Unit IDs (Recommended for Testing):**

The code already includes Google's test Ad Unit IDs, which are perfect for development:
- Banner: `ca-app-pub-3897206764213087/3309366255`
- Interstitial: `ca-app-pub-3897206764213087/9491631224`
- Rewarded: `ca-app-pub-3897206764213087/2012311040`

**Test on Real Devices Only** - Emulators don't show ads properly

### 8. Verify Implementation

The implementation includes:

✅ **Kids Mode**
- Non-personalized banner ads only (COPPA compliant)
- No interstitial or rewarded ads
- Child-safe content

✅ **Normal Mode**
- Banner ads on quiz screen
- Interstitial ads after every 3 completed quizzes
- Rewarded ad button for +2 coins

✅ **Settings**
- "Remove Ads" purchase button (₹99)
- "Restore Purchases" button for reinstalls
- Ad removal status indicator

### 9. Privacy & Compliance

**Update Privacy Policy:**
- Mention that ads are used
- Disclose ad personalization
- Include link to Google's privacy policy

**COPPA Compliance (Kids Mode):**
- Non-personalized ads are used ✓
- No user tracking ✓
- Automatically compliant

**GDPR Compliance:**
- User can opt-out via Remove Ads ✓
- Personalized ads only for Normal Mode ✓

### 10. Common Issues

**Issue: Ads not showing**
- Solution: Make sure you're using test Ad Unit IDs or production IDs are correct
- Test on real device, not emulator
- Check ads are properly initialized in main.dart

**Issue: Purchase not working**
- Solution: Verify product ID matches exactly in code and store
- Test with Google Play test account (Android)
- Test with App Store sandbox account (iOS)

**Issue: "Ad Unit not registered"**
- Solution: Wait 24 hours after creating new Ad Unit ID
- Use existing test Ad Unit IDs during development

## Revenue Estimates

- **Kids Mode User:** $0.10 - $0.50/month (banner ads only)
- **Normal Mode User:** $0.50 - $2.00/month
- **Remove Ads Purchase:** ₹99 per user (you get 70% after app store fees)

## Next Steps

1. ✅ Update Ad Unit IDs
2. ✅ Configure Android and iOS
3. ✅ Create in-app products
4. ✅ Test thoroughly
5. ✅ Update Privacy Policy
6. ✅ Submit to app stores
7. ✅ Monitor ads in AdMob dashboard

## Resources

- [Google Mobile Ads SDK](https://developers.google.com/admob/flutter/quick-start)
- [In-App Purchase Docs](https://pub.dev/packages/in_app_purchase)
- [AdMob Best Practices](https://support.google.com/admob/answer/6001959)
- [Google Play Policies](https://play.google.com/about/developer-content-policy/)
