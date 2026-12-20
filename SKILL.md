---
name: openxr-simulator
description: Run OpenXR applications without a headset.
compatibility: Windows x64.
---

# OpenXR Simulator

Use this skill directory as the working directory.

## Setup

```powershell
mise trust mise.toml
```

## Launch environment

```powershell
mise exec http:openxr-simulator -- pwsh -NoProfile -File scripts/New-OpenXREnvironment.ps1
```

Pass the returned JSON properties as environment variables to the OpenXR process at launch.
Each invocation creates a private `SIMXR_DATA_DIR`.
Remove it after the process exits.

The default is PS VR2 at 3400 × 3468 per eye, 90 Hz and 64 mm IPD.
Specify `-RenderWidth` and `-RenderHeight` together to override the resolution.
Use `-RefreshRate` and `-IpdMm` to change the refresh rate and IPD independently.
`-Preview` enables stereo preview and manual input.

## Runtime files

In `SIMXR_DATA_DIR`, check that `frame_count` advances in `runtime_status.json`.
The dimensions in that file describe the desktop preview.
In 1.7.1, `target_fps` and `frame_time_ms` are fixed at 90 and 11.1 regardless of the refresh rate.

For swapchain dimensions, check `xrCreateSwapchain` in `openxr_simulator.<pid>.log`.
An application can render at a lower resolution before upscaling.

## Head pose

Write the pose to a temporary file in `SIMXR_DATA_DIR`, then rename it to `head_pose_command.json`.
Positions are in metres and angles in radians.

```json
{"x":0,"y":1.7,"z":0,"yaw":0,"pitch":0.5236,"roll":0}
```

Wait for a new `command_ack.json` with `command=head_pose` and `success=true` before sending another pose.
