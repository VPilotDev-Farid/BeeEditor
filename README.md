# 🐝 BeeEditor (Dart + JS)

Editor lagu bergaya desktop (mirip FL Studio) untuk Android `arm64-v8a`.
- **UI & Mesin Audio (JS):** `web/index.html` + Web Audio API + `lamejs` (tampilan & seluruh fitur 100% dipertahankan).
- **Host Native & Tooling (Dart):** Flutter (`lib/main.dart`) + skrip patch Android (`scripts/patch_android.dart`), di-build otomatis lewat GitHub Actions.

## Cara build dari Termux
```bash
cd BeeEditor-Flutter
git init && git add . && git commit -m "BeeEditor Dart+JS"
git branch -M main
git remote add origin https://github.com/DoctorRIDX/BeeEditor.git
git push -u origin main --force
```
Lalu buka tab **Actions** di GitHub. Setelah selesai, unduh APK dari **Artifacts** atau **Releases**.

## Uji cepat di browser
Buka `web/index.html` langsung di Chrome desktop.
