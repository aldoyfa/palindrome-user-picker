# Palindrome User Picker

Flutter prototype for checking palindrome sentences and selecting users from Reqres.

## Features

- First screen: enter a name and sentence, then check whether the sentence is a palindrome.
- Second screen: shows the entered name and the selected user.
- Third screen: loads Reqres users with avatars, pull to refresh, pagination, and empty/error handling.
- State management uses Provider.

## Requirements

- Flutter 3.32 or newer.
- Android min SDK 21 and target SDK 34.
- Reqres API key from `https://app.reqres.in/api-keys`.

## Environment Setup

Create `.env` before running or building the app:

```powershell
Copy-Item .env.example .env
```

Then edit `.env`:

```env
REQRES_API_KEY=your_real_reqres_api_key
```

Do not commit `.env`. It is ignored by Git.

## Run

```powershell
flutter pub get
flutter run --dart-define-from-file=.env
```

## Build APK

```powershell
flutter build apk --dart-define-from-file=.env
```

The APK output is created at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

If Gradle fails because it is using an unsupported Java version, use Android Studio's bundled JDK for the current terminal:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
flutter build apk --dart-define-from-file=.env
```

## Validation

```powershell
flutter analyze
flutter test
```

## Troubleshooting

If the third screen shows `Missing Reqres API key`, `.env` was not passed with `--dart-define-from-file=.env` or `REQRES_API_KEY` is empty.

If it shows `No internet connection`, verify emulator/device connectivity.

If it shows `Unable to load users`, verify the Reqres key is active.