# Garima — Firmoo sunglasses unboxing reel (rough cut v1)

Source: Drive folder `1w9bdc5uvv0tAdhwC_fTstHIrXQmTXA0m` → `media/raw/garima/`
- `IMG_4297.MOV` — 5.97 s, 2160×3840 HEVC 60 fps (intro: shows the Firmoo case to camera)
- `IMG_4298.MOV` — 96.04 s, 2160×3840 HEVC 60 fps (the unboxing + try-on)

Audio: no speech. ElevenLabs Scribe returned 0 words on both clips (only `[background noise]`),
so the cut is picture-led. Output carries a silent stereo track; Garima's voiceover goes on later.

Output: `renders/garima-firmoo-roughcut-9x16.mp4` — 1080×1920, 60 fps, H.264 CRF 18, **74.5 s**.
Cut script: `scripts/shorts/garima-firmoo-cut.py` (renders each segment, then concat).

## Storyboard (record time → beat; suggested VO idea in italics)

| # | Out time | Source | In–Out (s) | Beat | VO idea |
|---|---|---|---|---|---|
| 1 | 0:00 | 4297 | 0.60–5.95 | Holds the Firmoo case up to camera, smiles | *Hook: "Look what just arrived…"* |
| 2 | 0:05 | 4298 | 1.00–7.20 | Shows the case side, slides it open, reveals what's inside | *What's in the box* |
| 3 | 0:11 | 4298 | 8.20–11.20 | Starts unwrapping the cloth packet | |
| 4 | 0:14 | 4298 | 13.80–15.80 | Looks up at camera mid-unwrap (pout) | *Personality beat* |
| 5 | 0:16 | 4298 | 16.80–24.60 | Pulls out the "17th anniversary" dog-print cloth, holds it up, heart hands | *The cute freebie* |
| 6 | 0:24 | 4298 | 26.00–32.80 | 50% OFF card, then the Firmoo gift card | *Discount / offer mention* |
| 7 | 0:31 | 4298 | 35.60–40.20 | Teal microfibre cleaning cloth, shown full to camera | *Cleaning cloth* |
| 8 | 0:36 | 4298 | 41.50–49.00 | Teal pouch held up to camera, excited reaction, blows a kiss | *The pouch* |
| 9 | 0:43 | 4298 | 50.00–58.50 | Opens pouch → sunglasses come out → holds them up to camera | *The reveal* |
| 10 | 0:52 | 4298 | 65.80–70.20 | Puts the sunglasses on | *Try-on* |
| 11 | 0:56 | 4298 | 71.00–78.30 | Hand-held close-up selfie poses with the glasses (kiss) | *How they look / fit* |
| 12 | 1:03 | 4298 | 82.80–91.50 | Back on tripod: hair flip, poses, waves | *Styling / verdict* |
| 13 | 1:12 | 4298 | 91.50–93.80 | Lowers the glasses, smiles, takes them off | *CTA / outro line* |

## Removed
- 4298 0.0–1.0 and 7.2–8.2: looking down, hands out of frame.
- 11.2–13.8 and 15.8–16.8: repetitive fumbling with the plastic wrapper.
- 24.6–26.0 and 32.8–35.6: hands in lap / reaching off-frame between items.
- 40.2–41.5, 49.0–50.0: fiddling with pouch drawstring.
- 58.5–65.8: repeat take of "hold sunglasses up to camera" (kept the first) + unfolding.
- 70.2–71.0: motion blur while picking up the phone.
- 78.3–82.8: putting the phone back + finger over the lens (82 s).
- 93.8–96.0: glasses going down, looking away — dead tail.

## v2 — 60 s cut (`renders/garima-firmoo-60s-9x16.mp4`, 60.0 s)

Script: `scripts/shorts/garima-firmoo-cut-60.py`. Same order as v1, tighter heads/tails.

| # | Out time | Source | In–Out (s) | Beat |
|---|---|---|---|---|
| 1 | 0:00.0 | 4297 | 1.0–5.6 | Case held up to camera |
| 2 | 0:04.6 | 4298 | 1.4–7.0 | Opens case, reveals contents |
| 3 | 0:10.2 | 4298 | 14.0–15.6 | Look to camera mid-unwrap |
| 4 | 0:11.8 | 4298 | 18.4–24.6 | Dog-print anniversary cloth + heart hands |
| 5 | 0:18.0 | 4298 | 26.8–31.8 | 50% off card → gift card |
| 6 | 0:23.0 | 4298 | 35.8–39.7 | Teal cleaning cloth |
| 7 | 0:26.9 | 4298 | 42.3–48.8 | Pouch to camera, kiss |
| 8 | 0:33.4 | 4298 | 52.0–58.3 | Sunglasses come out, held to camera |
| 9 | 0:39.7 | 4298 | 65.8–70.2 | Puts them on |
| 10 | 0:44.1 | 4298 | 71.2–77.3 | Selfie close-ups |
| 11 | 0:50.2 | 4298 | 84.0–93.8 | Hair/poses → wave → glasses off, smile (end) |

Dropped vs v1: the first wrapper-unwrapping beat (8.2–11.2), plus trims at every head and tail.

## v3 — 50 s cut (`renders/garima-firmoo-50s-9x16.mp4`, 50.0 s)

Script: `scripts/shorts/garima-firmoo-cut-50.py`. Same order as v2, minus the mid-unwrap look to camera, every beat trimmed.

| # | Out time | Source | In–Out (s) | Beat |
|---|---|---|---|---|
| 1 | 0:00.0 | 4297 | 1.2–4.8 | Case held up to camera |
| 2 | 0:03.6 | 4298 | 2.0–6.6 | Opens case, reveals contents |
| 3 | 0:08.2 | 4298 | 19.0–24.4 | Dog-print anniversary cloth + heart hands |
| 4 | 0:13.6 | 4298 | 27.0–30.8 | 50% off card → gift card |
| 5 | 0:17.4 | 4298 | 36.0–39.2 | Teal cleaning cloth |
| 6 | 0:20.6 | 4298 | 42.6–48.2 | Pouch to camera, kiss |
| 7 | 0:26.2 | 4298 | 52.6–57.8 | Sunglasses come out, held to camera |
| 8 | 0:31.4 | 4298 | 66.0–70.0 | Puts them on |
| 9 | 0:35.4 | 4298 | 71.2–76.6 | Selfie close-ups |
| 10 | 0:40.8 | 4298 | 84.4–93.6 | Hair/poses → wave → glasses off, smile (end) |

## v4: 50 s with English voiceover (`renders/garima-firmoo-50s-9x16-vo.mp4`)

Voice: ElevenLabs shared library voice **Tara – Conversational and Expressive** (`P7vsEyTOpZ6YUTulin8m`),
Indian-English female, `eleven_multilingual_v2` (stability 0.4, style 0.35). Stock voice, not a clone of Garima.
No Nepali-accented English voice exists in the library. Script: `edits/garima-firmoo-vo-script.json`,
lines generated with `scripts/shorts/vo-lines.py`, silence-trimmed, placed at each line's start, mixed to −14 LUFS.
Verified with Scribe (`transcripts/garima-firmoo-50s-vo/`): every line is word-perfect and on its beat.

| Time | Beat | Line |
|---|---|---|
| 0:00 | Case to camera | Guess what just arrived from Firmoo! |
| 0:04 | Opens case | Look at this cute case... and it's packed with goodies. |
| 0:08 | Puppy cloth + heart | A lens cloth with the cutest puppies on it, I'm obsessed! |
| 0:14 | Cards | Plus a fifty percent off card, and a gift card. |
| 0:18 | Teal cloth | A proper cleaning cloth... |
| 0:21 | Pouch | and this soft little pouch, so they go everywhere with me. |
| 0:26 | Sunglasses reveal | And here they are! That retro oval shape? Yes, please. |
| 0:32 | Puts them on | Okay, let's try them on. |
| 0:36 | Selfies | Honestly, so comfy, and they go with literally everything. |
| 0:41 | Poses → wave | Summer look... sorted. Would you wear these? Tell me in the comments! |
