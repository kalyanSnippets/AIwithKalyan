import subprocess, sys, os
A="media/raw/garima/IMG_4297.MOV"; B="media/raw/garima/IMG_4298.MOV"
segs=[(A,1.0,5.6),(B,1.4,7.0),(B,14.0,15.6),(B,18.4,24.6),(B,26.8,31.8),(B,35.8,39.7),
      (B,42.3,48.8),(B,52.0,58.3),(B,65.8,70.2),(B,71.2,77.3),(B,84.0,93.8)]
tmp="/tmp/claude-0/s/541330814621/scratchpad/segs60"; os.makedirs(tmp,exist_ok=True)
lst=open(f"{tmp}/list.txt","w")
for i,(src,s,e) in enumerate(segs):
    o=f"{tmp}/s{i:02d}.mp4"
    subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-threads","4","-ss",str(max(0,s-2)),"-i",src,
      "-f","lavfi","-i","anullsrc=r=48000:cl=stereo",
      "-ss",str(s-max(0,s-2)),"-t",str(round(e-s,3)),
      "-map","0:v","-map","1:a","-vf","scale=1080:1920:flags=lanczos,fps=60,format=yuv420p",
      "-c:v","libx264","-profile:v","high","-preset","medium","-crf","18","-threads","4",
      "-color_primaries","bt709","-color_trc","bt709","-colorspace","bt709",
      "-c:a","aac","-b:a","128k","-shortest",o],check=True)
    lst.write(f"file '{o}'\n")
lst.close()
subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-f","concat","-safe","0","-i",f"{tmp}/list.txt",
  "-c","copy","-movflags","+faststart",sys.argv[1]],check=True)
