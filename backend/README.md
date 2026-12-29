# Mavora Media Backend (`yt-dlp` + `FFmpeg` + AI Proxy)

FastAPI server providing:
- `GET /health` — Health check & AI configuration status
- `POST /analyze` — Extracts direct video/audio streams from YouTube, Vimeo, TikTok, etc. via `yt-dlp`
- `POST /convert` — Cloud FFmpeg transcoding
- `POST /ai/subtitles` — Securely runs Whisper speech-to-text + GPT translation using `OPENAI_API_KEY` on the server

> On-device FFmpeg conversion and subtitle burn-in also run directly inside Android/iOS via `ffmpeg_kit_flutter_new`.

## Option 1: Deploy to Render (1-click Docker)
1. Push the repository (including `backend/`) to GitHub.
2. In Render, choose **New + -> Blueprint** (or **Web Service**) and point to `backend/` (`render.yaml` + `Dockerfile` are already included).
3. Add environment variable `OPENAI_API_KEY` (optional, for AI subtitles).
4. Copy the live `https://...onrender.com` URL into **الإعدادات ← الخدمات والاتصال** inside Mavora (or set it as default in `lib/core/service_config.dart`).

## Option 2: Run locally
```bash
pip install -r requirements.txt
set OPENAI_API_KEY=sk-...
uvicorn server:app --host 0.0.0.0 --port 8080
```
