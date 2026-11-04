# Cairo Font Setup

## 1. Download Cairo font

Go to https://fonts.google.com/specimen/Cairo and download the font family.
Extract and copy these files to `assets/fonts/` in your project:

  assets/fonts/Cairo-Regular.ttf
  assets/fonts/Cairo-Medium.ttf
  assets/fonts/Cairo-SemiBold.ttf
  assets/fonts/Cairo-Bold.ttf

(Rename files if needed to match exactly.)

## 2. Register in pubspec.yaml

Under the `flutter:` section, add:

```yaml
flutter:
  uses-material-design: true
  assets:
    - .env

  fonts:
    - family: Cairo
      fonts:
        - asset: assets/fonts/Cairo-Regular.ttf
          weight: 400
        - asset: assets/fonts/Cairo-Medium.ttf
          weight: 500
        - asset: assets/fonts/Cairo-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Cairo-Bold.ttf
          weight: 700
```

## 3. Create the assets/fonts folder

```powershell
mkdir assets\fonts
```

## 4. Run flutter pub get
```powershell
flutter pub get
```

If Cairo is not available, you can use Noto Sans Arabic as a free alternative.
