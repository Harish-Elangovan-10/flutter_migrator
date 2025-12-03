# flutter_migrator

🛠️ A dry-run migration analyzer for Flutter projects.

Open-source tool that generates a detailed migration report for Flutter apps. 
Identifies pubspec constraints, platform build settings, legacy plugin APIs, 
outdated dependencies, and upcoming breaking changes before you upgrade Flutter.

🔒 Dry-run only — safe for all projects.

## Features (MVP)
- Pubspec environment analysis
- Android compileSdkVersion check
- iOS Podfile platform check
- Legacy plugin embedding detection
- Dart fix suggestions
- Outdated dependencies report

## Roadmap
- --apply mode for automatic safe migrations
- Version-aware rules for specific Flutter releases

## License
MIT
