import subprocess, sys, os
A="media/raw/garima/IMG_4297.MOV"; B="media/raw/garima/IMG_4298.MOV"
segs=[(A,0.6,5.95),(B,1.0,7.2),(B,8.2,11.2),(B,13.8,15.8),(B,16.8,24.6),(B,26.0,32.8),(B,35.6,40.2),
      (B,41.5,49.0),(B,50.0,58.5),(B,65.8,70.2),(B,71.0,78.3),(B,82.8,91.5),(B,91.5,93.8)]
tmp="/tmp/claude-0/s/541330814621/scratchpad/segs"; os.makedirs(tmp,exist_ok=True)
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
