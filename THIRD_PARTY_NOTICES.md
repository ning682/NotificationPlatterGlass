# Third-party notices

## Historical: LiquidAss Backboardd CA/Metal Renderer & Symbol Resolver

The current package uses the system Gaussian filter and does not ship this renderer or symbol resolver. This notice documents the earlier releases that included them.

- Upstream project: LiquidAss by winaviation-tweaks
- Repository: https://github.com/winaviation-tweaks/liquidass
- Pinned source commit: `9b7c5eb813dabf7ea3afb940767930e128fca775`
- License: CC BY-NC 4.0, https://creativecommons.org/licenses/by-nc/4.0/
- Adapted files: `NPGBackboardd/Tweak.mm`, `NPGBackboardd/NPGSymbolResolver.h`, `NPGBackboardd/NPGSymbolResolver.mm`, `Shared/LGHostRegistry.h`, `Shared/LGCoverSheetState.h`, `Shared/LGLensRectState.h`.
- Modifications made by Ning for NotificationPlatterGlass:
  - Isolated all CA filter atoms, group names, preferences, log/safe-mode/cache paths, and Darwin notification names into the `com.ning.notificationplatterglass.*` namespace so it does not collide with LiquidAss or Liquid Dock.
  - Removed shared Accessibility directory sweeping (`lgClearAccessibilityFiles`) to avoid deleting other tweaks' state files.
  - Trimmed the host registry to NPG's root and notification hosts and fixed host-array bounds in logging.
  - Added stateful once-per-variant `MTLCommandBufferStatusCompleted` render completion signaling via `notify_set_state` / `notify_post` so SpringBoard switches surfaces only after a completed Metal pass.

This notice does not claim endorsement by the upstream author.
