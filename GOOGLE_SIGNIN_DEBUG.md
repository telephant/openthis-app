# Google Sign-In Debug Guide

## Issue Fixed
The app was crashing when clicking "Continue with Google" due to missing Google OAuth configuration files.

## What Was Fixed

### 1. Android Configuration ✅
- **Added**: `android/app/google-services.json` (placeholder configuration)
- **Updated**: `android/app/src/main/AndroidManifest.xml` with Google Services meta-data
- **Updated**: `android/settings.gradle.kts` with Google Services plugin
- **Updated**: `android/app/build.gradle.kts` with Google Services plugin

### 2. iOS Configuration ✅
- **Added**: `ios/Runner/GoogleService-Info.plist` (placeholder configuration)  
- **Updated**: `ios/Runner/Info.plist` with URL schemes for Google Sign-In

### 3. Flutter App Updates ✅
- **Enhanced**: Google Sign-In error handling in `auth_service.dart`
- **Added**: Platform-specific checks for Google Play Services
- **Improved**: Error messages and debugging output

## Testing Steps

### 1. Check Configuration
```bash
# Verify files exist
ls -la android/app/google-services.json
ls -la ios/Runner/GoogleService-Info.plist
```

### 2. Run the App
```bash
# Clean and rebuild
flutter clean
flutter pub get

# Run with verbose logging
flutter run --debug --verbose
```

### 3. Test Google Sign-In
1. Tap "Continue with Google" button
2. The app should no longer crash
3. You may see an error about invalid client configuration (expected with placeholder config)

## Expected Behavior
- **Before Fix**: App crashes immediately when tapping Google Sign-In button
- **After Fix**: App shows Google Sign-In flow or proper error message (not crash)

## Production Setup Required
The current configuration uses placeholder values. For production:

1. **Create Real Google OAuth Credentials**:
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create OAuth 2.0 client IDs for Android and iOS
   - Download the real configuration files

2. **Replace Placeholder Files**:
   - Replace `android/app/google-services.json` with real file
   - Replace `ios/Runner/GoogleService-Info.plist` with real file
   - Update URL schemes in iOS Info.plist with real values

3. **Update Backend Environment Variables**:
   ```env
   GOOGLE_CLIENT_ID=your-real-web-client-id
   GOOGLE_CLIENT_SECRET=your-real-client-secret
   ```

## Debug Commands

### Check Flutter Doctor
```bash
flutter doctor -v
```

### Check Dependencies
```bash
flutter pub deps
```

### Run with Debug Logging
```bash
flutter run --debug --verbose
```

### Check Android Gradle Issues
```bash
cd android && ./gradlew build --stacktrace
```

## Common Issues After Fix

1. **"Invalid Client ID" Error**: Expected with placeholder config - replace with real Google OAuth credentials
2. **"Network Error"**: Backend might not be running - start with `npm run dev` in backend directory  
3. **"Sign-in was cancelled"**: User cancelled sign-in flow - normal behavior

The app should no longer crash and will show proper error handling for OAuth configuration issues.