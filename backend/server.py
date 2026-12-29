import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from typing import Optional

from fastapi import FastAPI, File, Form, HTTPException, Query, Request, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
import httpx
from pydantic import BaseModel
from starlette.background import BackgroundTask
import yt_dlp

app = FastAPI(title="Mavora Media Backend", version="1.1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class AnalyzeRequest(BaseModel):
    url: str


@app.get("/health")
def health():
    return {
        "status": "ok",
        "aiConfigured": bool(os.getenv("OPENAI_API_KEY", "").strip()),
    }


@app.post("/analyze")
def analyze(req: AnalyzeRequest):
    ydl_opts = {
        "quiet": True,
        "no_warnings": True,
        "skip_download": True,
        "noplaylist": True,
    }
    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(req.url, download=False)
    except Exception as exc:
        raise HTTPException(status_code=400, detail=str(exc))

    duration_sec = int(info.get("duration") or 0)
    mins, secs = divmod(duration_sec, 60)
    hrs, mins = divmod(mins, 60)
    duration_str = f"{hrs:02d}:{mins:02d}:{secs:02d}" if hrs else f"{mins:02d}:{secs:02d}"

    formats = info.get("formats") or []
    video_qualities = []
    audio_qualities = []
    seen_v = set()
    seen_a = set()

    for f in reversed(formats):
        url = f.get("url")
        if not url:
            continue
        vcodec = f.get("vcodec", "none")
        acodec = f.get("acodec", "none")
        filesize = f.get("filesize") or f.get("filesize_approx") or 0
        size_mb = round(max(0.5, filesize / (1024 * 1024)), 1) if filesize else 15.0

        if vcodec != "none" and acodec != "none":
            h = f.get("height") or 720
            label = f"{h}p {'Full HD' if h >= 1080 else 'HD' if h >= 720 else ''}".strip()
            if label not in seen_v:
                seen_v.add(label)
                video_qualities.append({
                    "label": label,
                    "sizeMb": size_mb,
                    "tag": "HD" if h >= 720 else "SD",
                    "streamUrl": url,
                })
        elif vcodec == "none" and acodec != "none":
            abr = int(f.get("abr") or 128)
            label = f"MP3 {abr} kbps"
            if label not in seen_a:
                seen_a.add(label)
                audio_qualities.append({
                    "label": label,
                    "sizeMb": size_mb,
                    "streamUrl": url,
                })

    return {
        "title": info.get("title") or "Media",
        "englishTitle": info.get("title"),
        "description": (info.get("description") or "")[:140],
        "source": info.get("extractor_key") or "Web",
        "duration": duration_str,
        "thumbnailUrl": info.get("thumbnail"),
        "streamUrl": video_qualities[0]["streamUrl"] if video_qualities else info.get("url"),
        "audioStreamUrl": audio_qualities[0]["streamUrl"] if audio_qualities else None,
        "videoQualities": video_qualities[:4],
        "audioQualities": audio_qualities[:3],
    }


@app.post("/convert")
async def convert(
    request: Request,
    format: str = Query("mp4"),
    quality: str = Query("high"),
):
    tmp = Path(tempfile.mkdtemp(prefix="mavora_cv_"))
    filename = os.path.basename(request.headers.get("x-filename", "input.mp4"))
    in_path = tmp / filename
    out_path = tmp / f"output.{format.lower()}"

    with open(in_path, "wb") as f:
        async for chunk in request.stream():
            f.write(chunk)

    crf = {"high": "18", "medium": "23", "low": "28", "economy": "32"}.get(quality, "23")
    cmd = ["ffmpeg", "-y", "-i", str(in_path)]
    if format.lower() in {"mp3", "wav", "flac", "m4a", "aac"}:
        cmd.extend(["-vn", str(out_path)])
    else:
        cmd.extend(["-c:v", "libx264", "-crf", crf, "-c:a", "aac", str(out_path)])

    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0 or not out_path.exists():
        shutil.rmtree(tmp, ignore_errors=True)
        raise HTTPException(status_code=500, detail=proc.stderr[-500:])

    return FileResponse(
        str(out_path),
        filename=out_path.name,
        background=BackgroundTask(shutil.rmtree, tmp, True),
    )


@app.post("/ai/subtitles")
async def ai_subtitles(
    file: UploadFile = File(...),
    source_lang: Optional[str] = Form(None),
    target_lang: str = Form("English"),
):
    api_key = os.getenv("OPENAI_API_KEY", "").strip()
    if not api_key:
        raise HTTPException(status_code=503, detail="OPENAI_API_KEY is not configured on server")

    base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
    raw = await file.read()

    async with httpx.AsyncClient(timeout=120) as client:
        data = {"model": "whisper-1", "response_format": "verbose_json"}
        if source_lang:
            data["language"] = source_lang

        whisper_res = await client.post(
            f"{base_url}/audio/transcriptions",
            headers={"Authorization": f"Bearer {api_key}"},
            data=data,
            files={"file": (file.filename or "audio.m4a", raw, "application/octet-stream")},
        )
        if whisper_res.status_code >= 300:
            raise HTTPException(status_code=whisper_res.status_code, detail=whisper_res.text)

        w_json = whisper_res.json()
        raw_segs = w_json.get("segments") or []
        if not raw_segs and w_json.get("text"):
            raw_segs = [{"start": 0, "end": 5, "text": w_json["text"]}]

        originals = [(s.get("text") or "").strip() for s in raw_segs]
        translated = list(originals)

        if originals:
            chat_res = await client.post(
                f"{base_url}/chat/completions",
                headers={"Authorization": f"Bearer {api_key}"},
                json={
                    "model": "gpt-4o-mini",
                    "temperature": 0.2,
                    "messages": [
                        {
                            "role": "system",
                            "content": (
                                f"Translate each subtitle line into {target_lang}. "
                                "Return ONLY a JSON array of strings with exact same length."
                            ),
                        },
                        {"role": "user", "content": json.dumps(originals)},
                    ],
                },
            )
            if chat_res.status_code < 300:
                content = chat_res.json()["choices"][0]["message"]["content"].strip()
                content = content.strip("`").removeprefix("json").strip()
                try:
                    parsed = json.loads(content)
                    if isinstance(parsed, list):
                        translated = [str(x) for x in parsed]
                except Exception:
                    pass

        segments = []
        for idx, s in enumerate(raw_segs):
            start = round(float(s.get("start") or 0))
            end = max(start + 1, round(float(s.get("end") or start + 4)))
            orig = originals[idx]
            trans = translated[idx] if idx < len(translated) else orig
            segments.append({
                "start": start,
                "end": end,
                "original": orig,
                "translated": trans,
            })

        return {"segments": segments}



_ASS_COLOURS = {
    "white": "&HFFFFFF&",
    "yellow": "&H00FFFF&",
    "cyan": "&HFFFF00&",
    "green": "&H00FF00&",
    "red": "&H0000FF&",
    "black": "&H000000&",
}
_ASS_SIZES = {"small": 18, "medium": 24, "large": 32, "xlarge": 40}

@app.post("/burn-subtitles")
async def burn_subtitles(
    video: UploadFile = File(...),
    srt: str = Form(...),
    font: str = Form("default"),
    size: str = Form("medium"),
    color: str = Form("white"),
):
    tmp = Path(tempfile.mkdtemp(prefix="mavora_bs_"))
    in_path = tmp / "input.mp4"
    srt_path = tmp / "captions.srt"
    out_path = tmp / "output.mp4"

    try:
        with open(in_path, "wb") as f:
            while True:
                chunk = await video.read(1024 * 1024)
                if not chunk:
                    break
                f.write(chunk)
        if in_path.stat().st_size == 0:
            raise HTTPException(status_code=400, detail="empty video upload")
        srt_path.write_text(srt, encoding="utf-8")

        style = [
            f"FontSize={_ASS_SIZES.get((size or 'medium').lower(), 24)}",
            f"PrimaryColour={_ASS_COLOURS.get((color or 'white').lower(), '&HFFFFFF&')}",
            "OutlineColour=&H000000&",
            "BorderStyle=1",
            "Outline=1",
            "Shadow=0",
        ]
        if font and font.lower() != "default":
            style.insert(0, f"FontName={font}")

        safe = str(srt_path).replace("\\", "\\\\").replace(":", "\\:").replace("'", "\\'")
        vf = "subtitles=filename='{}':force_style='{}'".format(safe, ",".join(style))

        cmd = [
            "ffmpeg", "-y", "-threads", "2", "-i", str(in_path),
            "-vf", vf,
            "-c:v", "libx264", "-preset", "ultrafast", "-crf", "23",
            "-c:a", "aac", "-b:a", "128k",
            "-movflags", "+faststart",
            str(out_path),
        ]
        proc = subprocess.run(cmd, capture_output=True, text=True)
        if proc.returncode != 0 or not out_path.exists():
            raise HTTPException(status_code=500, detail=(proc.stderr or "")[-500:])

        return FileResponse(
            str(out_path),
            filename="subtitled.mp4",
            media_type="video/mp4",
            background=BackgroundTask(shutil.rmtree, tmp, True),
        )
    except HTTPException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    except Exception as exc:
        shutil.rmtree(tmp, ignore_errors=True)
        raise HTTPException(status_code=500, detail=str(exc)[-300:])
