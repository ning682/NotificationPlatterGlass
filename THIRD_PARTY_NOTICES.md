# Third-party notices

Liquid Dock integration reference

- Upstream project: LiquidAss by winaviation-tweaks
- Repository: https://github.com/winaviation-tweaks/liquidass
- Pinned source commit: `9b7c5eb813dabf7ea3afb940767930e128fca775`
- License: CC BY-NC 4.0, https://creativecommons.org/licenses/by-nc/4.0/
- Scope here: NotificationPlatterGlass contains a separately authored runtime adapter that looks up the installed Liquid Dock `LGLiveBackdropView` and requests its existing `Notification` filter profile. No Liquid Dock backend source or binary is included in this package.
- Changes: the adapter is intended for notification-card surfaces; NPG continues to own card targeting, layout, rim/shadow and action handling. Runtime behavior is experimental and has not been verified on device.

Liquid Dock itself reports a fixed optical preset: IOR 1.9, refraction scale 2.8, blur 0, specular 0.25, saturation 6. This notice does not claim endorsement by the upstream author.
