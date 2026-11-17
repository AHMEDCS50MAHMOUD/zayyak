# zayyak

## Setup

Create an `env` file in the project root (next to `pubspec.yaml`) using
`.env.example` as a template, then set the Supabase project URL and publishable
key:

```text
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-supabase-publishable-key
```

The `env` file is loaded as a Flutter asset and is intentionally excluded from
version control. (Android does not package hidden asset files such as `.env`.)
After creating or changing it, stop and rerun the app:

```sh
flutter pub get
flutter run
```

## Getting Started

For help getting started with Flutter, see the
[online documentation](https://docs.flutter.dev/).

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
