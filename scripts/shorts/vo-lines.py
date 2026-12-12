#!/usr/bin/env python3
"""Generate one ElevenLabs TTS clip per script line: vo-lines.py <script.json> <outdir> <voice_id>"""
import json, sys, subprocess, os
script, out, voice = sys.argv[1], sys.argv[2], sys.argv[3]
key = os.environ.get("ELEVENLABS_API_KEY", "dummy")
os.makedirs(out, exist_ok=True)
lines = json.load(open(script))
only = os.environ.get("ONLY")
for i, l in enumerate(lines):
    if only and str(i) not in only.split(","): continue
    body = json.dumps({"text": l["text"], "model_id": "eleven_multilingual_v2",
        "voice_settings": {"stability": 0.4, "similarity_boost": 0.8, "style": 0.35, "use_speaker_boost": True}})
    prev = lines[i-1]["text"] if i else None; nxt = lines[i+1]["text"] if i+1 < len(lines) else None
    b = json.loads(body); 
    if prev: b["previous_text"] = prev
    if nxt: b["next_text"] = nxt
    f = f"{out}/line{i:02d}.mp3"
    r = subprocess.run(["curl","-s","-w","%{http_code}","-o",f,"-X","POST",
        f"https://api.elevenlabs.io/v1/text-to-speech/{voice}?output_format=mp3_44100_192",
        "-H",f"xi-api-key: {key}","-H","Content-Type: application/json","-d",json.dumps(b)],capture_output=True,text=True)
    d = subprocess.run(["ffprobe","-v","error","-show_entries","format=duration","-of","csv=p=0",f],capture_output=True,text=True).stdout.strip()
    print(i, r.stdout, d, "slot", round(l["end"]-l["start"],2), l["text"])
