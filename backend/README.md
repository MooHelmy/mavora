# Mavora Media Backend (`yt-dlp` + `FFmpeg`)

Optional FastAPI server that enables:
- Extracting direct download URLs from YouTube, Vimeo, TikTok, etc. (`/analyze`)
- Server-side FFmpeg transcoding (`/convert`)

> Note: On-device FFmpeg conversion and subtitle burn-in already work directly inside the Android/iOS app via `ffmpeg_kit_flutter_new`.

## Run locally
```bash
pip install -r requirements.txt
uvicorn server:app --host 0.0.0.0 --port 8080
```

Then open **الإعدادات ← الخدمات والاتصال** in Mavora and enter your server URL (e.g. `http://10.0.2.2:8080` on Android emulator or your deployed HTTPS URL).
