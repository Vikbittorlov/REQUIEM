# LARP V11 Camera Fix

Performance profile for low-end NVIDIA GPUs.

## Original source
https://github.com/larpcity/larp

## Base commit
e3a23e582b8484c827f284545ebf9a8d4e4c3bb0

## Target hardware
- RTX 3050 Laptop 6GB
- Intel Core i5-13420H
- 16GB RAM

## Performance configuration
LARP_RESOLUTION=1280x720
LARP_UPSCALER=dlss
LARP_UPSCALER_SCALE=quality
LARP_DLSS_PRESET=M
LARP_SHARPENING=0.2
LARP_TEXTURE_DETAIL=full
LARP_FRAME_RATE=30
LARP_PRELOAD_THREADS=6
LARP_FRAME_GENERATION=off
LARP_FIRST_PERSON=off
LARP_MOTION_BLUR=off
LARP_REFLEX=off
LARP_DISPLAY_MODE=borderless
LARP_CONTROLS=pad
LARP_PROMPTS=playstation
LARP_D3D12_DRED=1

Streaming budget: 2200 MB
Console profile: Series S

## Build
cargo build --release --locked -p larp -j 4

## Credits
Original LarpCity developers and contributors.
Original license and commit history preserved.

No game assets, personal saves or pipeline caches included.
