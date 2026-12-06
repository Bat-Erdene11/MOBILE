# Онооны самбар

Сагсан болон гар бөмбөгийн тоглолтын оноог хөтлөх Flutter апп.

## Web хувилбар

- GitHub repo: https://github.com/Bat-Erdene11/mobile
- GitHub Pages хаяг: https://bat-erdene11.github.io/mobile/

Утсаар нээх QR код:

![Онооны самбарын QR код](mobile-app-qr.png)

`main` branch-д push хийхэд GitHub Actions Flutter web хувилбарыг build хийгээд Pages-д нийтэлнэ. Шинэ repo дээр эхний удаа **Settings → Pages → Build and deployment → Source → GitHub Actions** гэж тохируулна.

## Локал ажиллуулах

```sh
flutter pub get
flutter run
```

Web build хийх:

```sh
flutter build web --release --base-href /mobile/
```
