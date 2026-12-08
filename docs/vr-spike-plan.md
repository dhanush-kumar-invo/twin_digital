# VR spike plan

- CONFIRMED: Godot routes XR through XRServer and XRInterface. XROrigin3D provides the tracking origin, XRCamera3D follows headset tracking, and XRController3D exposes controller input. The 4.7 guide recommends the Mobile renderer for desktop VR. [Godot 4.7 Setting up XR](https://docs.godotengine.org/en/4.7/tutorials/xr/setting_up_xr.html)
- UNKNOWN: The installed Windows OpenXR runtime, Quest 2 Link compatibility and setup on the target PC, renderer compatibility for the current viewer, and controller bindings have not been verified.
- Proposed one-day spike: verify Link and runtime initialization with a civilian fixture, route a controller ray to the current selection interface, check a readable world-space panel, and keep desktop orbit separate from headset tracking. Exit when headset tracking, one component selection, one readable panel and desktop fallback are demonstrated. Record hardware, renderer and failure messages.
