# Quran App

A Flutter app for reading and listening to the Quran. It runs on phones, tablets and the web.

Live demo: https://ahmedmoustafaapps.github.io/quran-app/

<p align="center">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/desktop-light.jpg?v=2" width="48%" alt="Desktop, light theme">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/desktop-dark.jpg?v=2" width="48%" alt="Desktop, dark theme">
</p>
<p align="center">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/mobile-list.jpg?v=2" width="28%" alt="Mobile, surah list">
  <img src="https://ahmedmoustafaapps.github.io/quran-app/screenshots/mobile-reader.jpg?v=2" width="28%" alt="Mobile, reader">
</p>

## Features

- All 114 surahs, searchable by name or number
- Uthmani text with adjustable font size
- Optional English translation (Sahih International)
- Audio for a full surah or a single ayah, recited by Mishary Alafasy
- Bookmarks and a resume card that returns you to where you stopped
- Dark mode
- Surahs are cached locally after the first load

On screens narrower than 900 px the app shows the surah list and opens the reader as a separate page. On wider screens both sit side by side.

## Project structure

State is managed with Cubit from `flutter_bloc`.

```
lib/
  core/       constants, theme, Arabic digit helper
  data/       models and the repository that talks to the API and cache
  cubits/     settings, surahs, reader, audio, selection
  ui/         pages and widgets
test/         cubit tests and a widget test
```

## Running it

The repo contains only the Dart sources. Generate the platform folders once, then run:

```
flutter create --project-name quran_app --platforms android,ios,web .
flutter pub get
flutter run
```

Run the tests with `flutter test`.

On Android release builds, make sure the manifest declares the internet permission.

## Data sources

- Text and translation: [AlQuran Cloud API](https://alquran.cloud/api)
- Audio: [Islamic Network CDN](https://islamic.network)
