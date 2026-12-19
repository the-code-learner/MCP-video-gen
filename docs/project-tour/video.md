# A five-second test for a local video pipeline

A user asks an AI client to inspect a video. The client can reach the media server, but the renderer is offline. Should the user lose access to the duration of their clip?

That question explains a design choice in [MCP Video Gen](https://github.com/the-code-learner/MCP-video-gen). Local media tools and external renderers have different dependencies. ComfyUI and Blender are optional. A backend-dependent tool can report `available=false` while the server continues to handle other work.

## Start with an answer you already know

For a repeatable check I generated a five-second test pattern at 24 frames per second with a 440 Hz tone. The clip is synthetic, so a failed run can be shared without exposing anyone's footage.

```sh
ffmpeg -f lavfi -i testsrc2=size=640x360:rate=24:duration=5 \
  -f lavfi -i sine=frequency=440:duration=5 \
  -c:v libx264 -pix_fmt yuv420p -c:a aac reference.mp4
ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,nb_frames,duration -of json reference.mp4
```

The local probe returned 640 × 360, 120 frames and 5.000000 seconds. That gives the next experiment an independent reference.

## Test one boundary at a time

Attach the clip through the client. Ask for the same four fields without requesting a render. If the file cannot be found, first check whether the client and the server are referring to the same uploaded object. A local path on a laptop may have no meaning inside a container.

If the duration is correct but the frame count is missing, preserve the missing value. Multiplying nominal frame rate by duration happens to work for this fixture. Treating that shortcut as a general measurement breaks down for variable frame rate material.

Finally, on a test deployment with a renderer disabled, check its availability and repeat the inspection. The expected behavior is a visible unavailable backend and an unchanged local probe. This last step is an integration test for your deployment. The numbers above came from the local command.

I like this fixture because a bug report can include the exact input recipe, the probe result and the point where the client diverged. That saves a maintainer from guessing what was inside a private video.
