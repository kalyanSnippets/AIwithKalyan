import subprocess, sys, os
A="media/raw/garima/IMG_4297.MOV"; B="media/raw/garima/IMG_4298.MOV"
segs=[(A,1.2,4.8),(B,2.0,6.6),(B,19.0,24.4),(B,27.0,30.8),(B,36.0,39.2),
      (B,42.6,48.2),(B,52.6,57.8),(B,66.0,70.0),(B,71.2,76.6),(B,84.4,93.6)]
tmp="/tmp/claude-0/s/541330814621/scratchpad/segs50"; os.makedirs(tmp,exist_ok=True)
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
