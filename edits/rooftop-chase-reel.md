# Reel: "Build a 3D action scene with Claude → make it real with AI" (AI with Kalyan)

Format: 9:16 reel, ~45–60 s. Original take on the "code a 3D scene, then AI-realise it" format
(inspired by a reference reel Kalyan shared; nothing copied from it: own scene, own script, own visuals).

## Assets (all made in this repo)
| Asset | File | How it was made |
|---|---|---|
| 3D scene source | `compositions/rooftop-chase-3d/index.html` | Claude-written Three.js: two rooftops, neon edges, night city, articulated runner, searchlight drone, 4 scripted camera shots |
| Frame renderer | `compositions/rooftop-chase-3d/render.mjs` | Headless Chromium seeks each frame (`window.seek(t)`) → PNG |
| Blockout video | `renders/rooftop-chase-3d-blockout.mp4` | FFmpeg: `ffmpeg -framerate 30 -i f%04d.png -c:v libx264 -crf 16 -pix_fmt yuv420p out.mp4` |
| Realistic version | `renders/rooftop-chase-magi2.mp4` | Higgsfield MAGI-2, blockout as `video_references`, 8 s, 9:16, 1080p (20 credits) |

## The 8-second scene (4 shots)
1. 0.0–2.4 s: side tracking shot, runner sprints across the roof, drone searchlight chasing.
2. 2.4–4.4 s: slow-motion orbit as he leaps the gap between buildings.
3. 4.4–5.8 s: low front angle, he lands and rolls toward the lens.
4. 5.8–8.0 s: hero push-in, he stands, glances back as the drone drops in behind him.

## Reel script / storyboard (Kalyan VO; English, can be voiced in Telugu)
| # | Time | Visual | VO |
|---|---|---|---|
| 1 | 0–3 s | Final MAGI-2 shot (leap, slow-mo), big text "NO BLENDER" | "This action scene? No Blender. No camera. Just code and AI." |
| 2 | 3–7 s | Split: blocky Three.js leap (top) vs realistic (bottom), wipe | "It started as this: a blocky 3D scene Claude wrote in HTML." |
| 3 | 7–15 s | Typed prompt window: "Build a Three.js rooftop chase… runner, drone, 4 camera shots" with key phrases highlighted | "Step 1: ask Claude for a Three.js scene: characters, lights, and the camera moves you want." |
| 4 | 15–22 s | Code scrolling → browser preview of the scene | "You control every move: where he runs, when he jumps, where the camera goes." |
| 5 | 22–29 s | Animated terminal: render.mjs frame counter ticking, then the ffmpeg command | "Step 2: render every frame and stitch them into a video with FFmpeg." |
| 6 | 29–37 s | Higgsfield MAGI-2 UI card: blockout as video reference + prompt | "Step 3: give that video to Higgsfield MAGI-2 as a motion reference with a prompt." |
| 7 | 37–47 s | Full-screen realistic result, all 4 shots | "And this is what comes back. Same motion, same camera, real-looking footage." |
| 8 | 47–55 s | Comment-keyword card | "Comment 'ACTION' and I'll send you the prompts and the full setup." |

## Status (2026-12-11)
- Blockout rendered: `renders/rooftop-chase-3d-blockout.mp4` (8 s, 1080x1920, 30 fps).
- MAGI-2 done: `renders/rooftop-chase-magi2.mp4` (8.08 s, 1080x1920, 25 fps, with generated audio).
  Higgsfield job `32288a6f-fd01-49dc-a6ba-9f8736584982`, 20 credits. All 4 shots follow the blockout's motion and camera.
- Before/after split for beat 2: `renders/rooftop-chase-before-after.mp4` (labels "CLAUDE + THREE.JS" / "HIGGSFIELD MAGI-2").
- Next: Kalyan records the VO (or ElevenLabs voice clone), screen-record the Claude prompt + code, then assemble the reel.

MAGI-2 prompt used:
> Photorealistic cinematic night action scene: a young man in a dark hoodie with a coral stripe sprints across a wet city rooftop, a police surveillance drone with a searchlight chasing him, he leaps the gap between two skyscrapers in slow motion, lands and rolls, then stands and glances back as the drone descends. Neon edge lights, dense city skyline, light rain, anamorphic film look. Match the reference video's motion and camera moves exactly.
