# 🐝 BeeEditor (Dart + JS)

Editor lagu bergaya desktop (mirip FL Studio) untuk Android `arm64-v8a`.
- **UI & Mesin Audio (JS):** `web/index.html` + Web Audio API + `lamejs` (ikon SVG, tata letak lega, tombol `+` terpisah, buat proyek baru, serta pengaturan panjang & jumlah track).
- **Host Native & Tooling (Dart):** Flutter (`lib/main.dart`) + skrip patch Android (`scripts/patch_android.dart`), di-build otomatis lewat GitHub Actions.

## Cara build dari Termux
```bash
cd BeeEditor-Flutter
git init && git add . && git commit -m "BeeEditor Dart+JS"
git branch -M main
git remote add origin https://github.com/VPilotDev-Farid/BeeEditor.git
git push -u origin main --force
```
Lalu buka tab **Actions** di GitHub. Setelah selesai, unduh APK dari **Artifacts** atau **Releases**.
