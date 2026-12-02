# Example

Demonstrates generating and controlling native iOS and Android splash screens with `flutter_custom_native_splash`.

## Setup

1. Generate native splash files inside `example/`:

```sh
cd example
dart run flutter_custom_native_splash:generate \
  --channel-name=com.example.example/splash \
  --bg=#FFFFFF \
  --fill=#2563EB
```

2. Run the app on iOS or Android:

```sh
flutter run
```
