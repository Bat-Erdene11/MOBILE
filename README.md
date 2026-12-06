# Онооны самбар

Сагсан болон гар бөмбөгийн тоглолтын оноог хөтлөх Flutter апп.

## Web хувилбар

GitHub Actions `main` эсвэл `master` branch-д код push хийхэд Flutter web хувилбарыг автоматаар GitHub Pages дээр нийтэлнэ.

- Апп: https://bat-erdene11.github.io/MOBILE/
- Репозитор: https://github.com/Bat-Erdene11/MOBILE

Эхний нийтлэл амжилттай болсны дараа Pages холбоосыг утасны browser-оор нээж, холбоосын QR кодоор аппыг шууд үзүүлж болно.

Render дээр байрлуулах бол шинэ Blueprint нээхдээ `render.yaml` файлыг сонгоно. Энэ тохиргоо Flutter web-ийг build хийгээд static site болгон нийтэлнэ.

## Локал ажиллуулах

```sh
flutter pub get
flutter run
```

Web build хийх:

```sh
flutter build web --release --base-href /MOBILE/
```
