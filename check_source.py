from pathlib import Path
import plistlib

root = Path(__file__).resolve().parent
src = (root / 'Tweak.xm').read_text()
npg = (root / 'NPGGlassPlatterView.m').read_text()
header = (root / 'NPGGlassPlatterView.h').read_text()
prefs_controller = (root / 'Prefs/NPGRootListController.m').read_text()
prefs_header = (root / 'Prefs/PreferencesHeaders.h').read_text()
package_verifier = (root / 'tools/verify_deb.py').read_text()
control = (root / 'control').read_text()
makefile = (root / 'Makefile').read_text()
filter_data = plistlib.loads((root / 'NotificationPlatterGlass.plist').read_bytes())

# Two adjustable plugin blur controls: strength and opacity; plus one style chooser.
for value in ('UIVisualEffectView', 'UIBlurEffect', 'UIBlurEffectStyleSystemChromeMaterialLight',
              'NPGBlurStyleForIndex', 'NPGReadBlurStyle', 'npg_updateBlurStyle',
              'CFNotificationCenterAddObserver', 'plusL', 'kShadowSigma = 2.8',
              'kShadowOffset = 8.03', 'kShadowOpacity = 0.015', 'kEdgeRimIntensity = 2.00',
              'overlapOcclusionView.hidden = fixed', 'BlurIntensityPercent', 'BlurOpacityPercent',
              'lightScale * 1.15', 'NPGCoverage',
              'NPGReadEdgeValue', 'npg_updateEdges', 'EdgeBrightnessPercent',
              'EdgeThicknessPercent', 'gl * vertical * inside'):
    assert value in npg, value
assert 'NPGReadBlurIntensity' in npg and 'NPGReadBlurOpacity' in npg
assert 'kNPGBlurOpacityKey' in npg and 'BlurOpacityPercent' in npg
assert '_dynamicBlurView.maskView = _blurOpacityMaskView' in npg
assert 'CGFloat maskAlpha = self.blurOpacity;' in npg
assert '_dynamicBlurView.alpha = 1.0' in npg
assert 'blurOpacity * 0.50' not in npg and '50% of BlurOpacityPercent' not in (root / 'README.md').read_text()
assert '[platterHost convertRect:platterHost.bounds toView:parent]' in src
assert 'Version: 0.2.3' in control.splitlines()
assert 'valueForKey:@"_specifiers"' in prefs_controller
assert 'setValue:specifiers forKey:@"_specifiers"]' in prefs_controller
assert '_specifiers' not in prefs_header
assert '_OBJC_IVAR_$_PSListController._specifiers' not in prefs_controller
assert 'OBJC_IVAR_$_PSListController._specifiers' in package_verifier
assert 'def verify_macho(' in package_verifier and 'PreferenceBundles/NotificationPlatterGlassPrefs.bundle' in package_verifier
assert 'blurOpacity' in header and 'npg_applyBlurOpacity' in npg
assert 'NPGReadGlassOpacity' not in npg and 'GlassOpacityPercent' not in npg
assert 'glassOpacity' not in header and 'opacityMaskView' not in npg
assert 'glassOpacity' not in npg
assert 'GlassOpacityPercent' not in (root / 'Prefs/Root.plist').read_text()
assert 'return (index >= 0 && index <= 20) ? index : 9' in npg
assert 'NPGCreateFixedRegularImage' in npg and 'NPGFixedRegularImage' in npg
assert 'cloudA' in npg and 'topSheen' in npg and 'sideGlow' in npg
assert 'CGFloat base = dark ? 0.655 : 0.720' in npg
assert 'CGFloat alpha = fmin(fmax(0.84 + 0.09 * topSheen + 0.04 * sideGlow - 0.035 * lowerShade, 0.80), 0.98)' in npg
assert 'CGFloat lowerShade = pow(v, 3.0)' in npg
assert 'premultiplied * 255.0' in npg
assert 'slightly darker' in (root / 'README.md').read_text()
assert 'no live blur' in (root / 'README.md').read_text()
assert 'EdgeBrightnessPercent' in npg and 'EdgeThicknessPercent' in npg
assert 'NPGFixedEdgeImage' not in npg and 'contentsCenter' not in npg
assert 'edgeBrightness' in header and 'edgeThickness' in header
assert 'NPGMaterialRescanInterval = 1.50' in src
assert 'NPGPlatterScanScheduleInterval = 1.00' in src
assert 'NPGSchedulePlatterScans(platter)' in src
assert 'dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.12 * NSEC_PER_SEC))' in src
assert 'dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.30 * NSEC_PER_SEC))' in src
assert 'currentOverlayIndex == overlayIndex' in src
assert 'if (overlay.superview != parent || [parent.subviews indexOfObjectIdenticalTo:overlay] != overlayIndex)' in src
assert 'NPGInstallMethod(materialClass, @selector(layoutSubviews)' in src
assert 'NPGRestorePlatterCache(platter)' in src
assert 'NPGMaterialValidatedKey, nil' in src
assert 'cache.allObjects' in src
assert 'NPGCollectMaterials(root, cache)' in src
assert 'CGRectEqualToRect(overlay.frame, overlayFrame)' in src
assert 'if (!CGRectEqualToRect(_platter.frame, body)) _platter.frame = body' in npg
assert '_dynamicBlurView.maskView != _blurOpacityMaskView' in npg
assert 'overlapOcclusionView.hidden = fixed' in npg
assert 'CGFloat veilAlpha = 0.65;' in npg
assert '* self.blurOpacity' not in npg[npg.index('CGFloat veilAlpha ='):npg.index('if (fabs(_overlapOcclusionView.alpha') + 1]
assert 'colorWithWhite:0.42 alpha:0.78' in npg and 'colorWithWhite:0.72 alpha:0.78' in npg
assert 'npg_updateBlurStyle' in npg and 'UIBlurEffectStyleForIndex' not in npg
assert 'NPGCachedEdgeImages' in npg
assert 'NPGEdgeImagePair' in npg and 'npg_makeEdgeImages' in npg
assert 'NPGMakeEdgePixel' in npg and 'centerSpan' in npg
assert '60.0 * widthScale' in npg and 'zeroCoreHalfWidth' in npg
assert 'rawStart = ceil(cx - zeroCoreHalfWidth - 0.5)' in npg
assert 'NPGFillFlatEdgeSpan' in npg and 'zeroStart && x < zeroEnd' in npg
assert 'NPGWriteEdgePixel(pixel, shadeBytes, glowBytes, off)' in npg
assert 'mirrorBase - x' in npg and 'doubledCenterX == (CGFloat)w' in npg
assert '%.17g:%.17g:%.17g' in npg
assert 'NPGEdgeRenderKey edgeRenderKey' in npg
assert 'NPGEdgeRenderKeysEqual(key, self.edgeRenderKey)' in npg
assert 'self.hasEdgeRenderKey = YES;' in npg
assert 'NPGMakeColumnEdgePixel(columnSamples, x, dx, dy, qx, qy,' in npg
assert npg.count('NPGMakeColumnEdgePixel(columnSamples, x, dx, dy, qx, qy,') == 2
assert 'if (columns && qy <= 0 && qx > 0)' in npg
assert 'free(columnSamples);' in npg
assert 'self.edgeShadeLayer.contents' in npg
assert '0.50 + thickness' in npg
assert 'CGFloat nx = 0, ny = dy < 0 ? -1 : 1' in npg
assert 'NPGFixedEdgeImage' not in npg and 'CAShapeLayer' not in npg
assert 'BOOL fixed = nextStyle == 20' in npg
assert '_dynamicBlurView.hidden = fixed' in npg
assert '_fixedMaterialView.hidden = !fixed' in npg
assert 'material.hidden = YES' in src
assert '固定' in (root / 'Prefs/Root.plist').read_text()
assert 'Regular（固定）' in (root / 'README.md').read_text()
assert 'self.backgroundColor = UIColor.clearColor' in npg
assert 'NPGGlassPlatterView.m' in makefile and 'QuartzCore' in makefile
assert 'glassCornerRadius' in header
assert 'material.hidden = NO' in src  # restored only when the target hierarchy is left
assert 'material.hidden = YES' in src  # original system material stays hidden while plugin blur is active
assert 'materialIndex + 1' in src and 'overlayIndex' in src
assert 'native material stays hidden' in (root / 'README.md').read_text() or 'native material' not in (root / 'README.md').read_text()
assert 'CGRect overlayFrame = platterHost' in src
assert '[material convertRect:material.bounds toView:parent]' in src
assert 'radius = platterHost.layer.cornerRadius' in src
assert 'NCNotificationShortLookView' in src and 'NCNotificationListCell' in src
assert 'NPGIsLiveActivityPlatter' in src and 'NPGIsTargetPlatter' in src
assert 'NCNotificationListSupplementaryHostingView' in src
assert 'PLPlatterCustomContentView' in src and 'CSActivityItemContentView' in src
assert 'NPGFindLiveActivityContent' in src
assert 'NPGContainsLiveActivityContent' in src
assert 'hasCustomContent && hasActivityContent' in src
assert 'NPGIsShortLookNotificationPlatter(platter)' in src
assert 'NPGIsBannerPlatter(platter)' in src
assert 'NCDimmableView' in src and 'SBNotificationPresentableViewController' in src
assert 'NCNotificationShortLookViewController' in src
assert 'return view.superview == platter;' in src
assert 'if (!liveActivity && !banner && !shortLook) return NO;' in src
assert 'NPGIsTargetPlatter(platter)' in src
assert 'if (liveActivity || banner) return view.superview == platter;' in src
assert 'PLPlatterView' in src and 'MTMaterialLayer' in src and 'platters' in src
assert 'UIAlertController' not in src and 'NCBadgedIconView' not in src
assert filter_data['Filter']['Bundles'] == ['com.apple.springboard']
assert 'Version: 0.2.3' in control.splitlines() and 'Architecture: iphoneos-arm' in control

# Button integration is separate from the existing card-material route.
actions = (root / 'NPGActionGlass.m').read_text()
assert 'BOOL maskMatches = material.layer.mask == state.transparentMask;' in actions
assert '!state.material.hidden' not in actions
assert 'state.material.superview == control && material.hidden' not in actions
assert 'UIViewPropertyAnimator *animator = _blurAnimator;' in npg
assert '[animator stopAnimation:YES];' in npg and 'animator.state != UIViewAnimatingStateStopped' in npg
assert 'state.fastPathValid = YES' in actions and 'state.cachedCornerRadius = radius' in actions
assert 'NPGUpdateActionGlassFast(control, state)' in actions
assert 'state.fastPathValid = NO; // Revalidate notification ancestry after reuse/reparenting.' in actions
assert 'NPGActionGlass.m' in makefile and 'NPGInstallActionGlassHooks();' in src
for target in ('PLPlatterActionButton', 'PLPlatterActionButtonsView', 'PLActionButtonsPresentingView',
               'NCToggleControl', 'NCToggleControlPair', 'NCNotificationListCoalescingControlsView',
               'NCNotificationListSectionHeaderView', 'clearButton', 'collapseButton',
               '_clearButton', '_collapseButton', 'NCClickInteractionPresentedControl', 'clear-all-button'):
    assert f'"{target}"' in actions, target
assert 'NPGActionReadIvarView(section, "_clearButton")' in actions
assert 'NPGActionReadIvarView(section, "_collapseButton")' in actions
assert 'object_getIvar(view, ivar)' in actions and "encoding[0] != '@'" in actions
assert 'NPGActionDirectMaterialView(control)' in actions
assert 'if (NPGActionContainsForegroundGraphic(material)) return nil;' in actions
assert 'else if (foreground == nil && glyph == nil && material.subviews.count != 0)' in actions
assert 'material.superview != control' in actions and 'foreground isDescendantOfView:material' in actions
assert '[child isKindOfClass:UILabel.class]' in actions and '[child isKindOfClass:UIImageView.class]' in actions
assert '[child isKindOfClass:UIButton.class]' in actions
assert '[[NPGGlassPlatterView alloc]' in actions and 'belowSubview:material' in actions
assert 'glass.userInteractionEnabled = NO' in actions and 'glass.accessibilityElementsHidden = YES' in actions
assert 'layer.mask == state.transparentMask' in actions and 'layer.mask = state.originalMask' in actions
assert 'if (*original) return;' in actions and 'method_getNumberOfArguments(method) != 2' in actions
workflow = (root / '.github/workflows/build.yml').read_text()
assert 'notification-platter-glass-0.2.3-' in workflow
assert "options:\n          - both\n          - arm64e\n          - arm64" in workflow
assert "inputs.architecture == 'arm64e'" in workflow and "'arm64e'" in workflow
assert 'runs-on: macos-15-intel' in workflow
assert '\n  workflow_dispatch:' in workflow and '\n  push:' not in workflow

# Rear-card handling is isolated from the original single-card and button paths.
assert 'notificationStackDepth' not in actions
assert 'NPGStackCoversRear(visibleRects[front], visibleRects[rear])' in src
assert 'NPGStackCellDrawsAbove(frontCell, visibleCells[rear], list)' in src
assert 'objc_getAssociatedObject(material, NPGOverlayKey) != overlay' in src
assert 'NPGStackListForCell(cell) != list' in src
assert 'NPGIsShortLookNotificationPlatter(platter) &&' in src
assert '!NPGIsPotentialLiveActivityPlatter(platter)' in src
assert 'NPGUntrackStackOverlay(overlay);' in src
assert 'overlay.notificationStackDepth = 0;' in src
assert 'kMaxVisibleStackCards = 32' in src
assert 'if (!stackListLayoutInstalled)' in src
assert 'BOOL darkRearCard = self.notificationStackDepth > 0 &&' in npg
assert 'float glowOpacity = darkRearCard ? (firstRearCard ? 0.56f : 0.40f) : 1.0f;' in npg
assert '[_edgeGlowLayer setCompositingFilter:darkRearCard ? nil : @"plusL"];' in npg
assert 'if (_notificationStackDepth) [self npg_updateStackAppearance];' in npg
assert not any(old_backend in makefile for old_backend in ('Metal', 'NPGBackboardd', 'NPGLiquidBackdropView'))

assert 'preferenceloader' in control
root_plist = plistlib.loads((root / 'Prefs/Root.plist').read_bytes())
entry = plistlib.loads((root / 'Prefs/NotificationPlatterGlass.plist').read_bytes())
blur = next(x for x in root_plist['items'] if x.get('key') == 'BlurStyleIndex')
assert blur['cell'] == 'PSLinkListCell' and blur['default'] == 9
assert len(blur['validValues']) == len(blur['validTitles']) == 21
assert blur['validValues'] == list(range(21))
blur_slider = next(x for x in root_plist['items'] if x.get('key') == 'BlurIntensityPercent')
assert blur_slider['cell'] == 'PSSliderCell' and blur_slider['default'] == 100
assert float(blur_slider['min']) == 0.0 and float(blur_slider['max']) == 100.0
blur_opacity_slider = next(x for x in root_plist['items'] if x.get('key') == 'BlurOpacityPercent')
assert blur_opacity_slider['cell'] == 'PSSliderCell' and blur_opacity_slider['default'] == 100
assert float(blur_opacity_slider['min']) == 0.0 and float(blur_opacity_slider['max']) == 100.0
edge_brightness = next(x for x in root_plist['items'] if x.get('key') == 'EdgeBrightnessPercent')
edge_thickness = next(x for x in root_plist['items'] if x.get('key') == 'EdgeThicknessPercent')
assert edge_brightness['cell'] == 'PSSliderCell' and edge_brightness['default'] == 100
assert edge_thickness['cell'] == 'PSSliderCell' and edge_thickness['default'] == 50
for slider in (blur_slider, blur_opacity_slider, edge_brightness, edge_thickness):
    assert slider['PostNotification'] == entry['entry']['defaults'] + '.preferences-changed'
assert entry['entry']['bundle'] == 'NotificationPlatterGlassPrefs'
assert entry['entry']['defaults'] == 'com.ning.notificationplatterglass'
assert entry['entry']['detail'] == 'NPGRootListController' and entry['entry']['isController'] is True
layout_entry = plistlib.loads((root / 'layout/Library/PreferenceLoader/Preferences/NotificationPlatterGlass.plist').read_bytes())
assert layout_entry == entry
info = plistlib.loads((root / 'Prefs/Info.plist').read_bytes())
assert info['CFBundleExecutable'] == 'NotificationPlatterGlassPrefs'
assert info['CFBundleShortVersionString'] == info['CFBundleVersion'] == '0.2.3'
assert 'ARCHS ?= arm64e' in makefile and 'roothide' in (root / '.github/workflows/build.yml').read_text()
assert 'Author: Ning' in control and 'Maintainer: Ning' in control
# The new hosts reuse the unchanged renderer without broadening nested materials.
for token in ('CSQuickActionsButton', 'CSQuickActionsView', 'camera-orb-button',
              'flashlight-orb-button', 'NPGActionQuickBackground', 'NPGActionQuickAction'):
    assert token in actions, token
kind_selector = actions[actions.index('static NPGActionKind NPGActionKindForControl('):
                        actions.index('static UIView *NPGActionBackground(')]
assert '.selected' not in kind_selector and '.highlighted' not in kind_selector
assert 'return namedButton && NPGActionAncestor(control, "CSQuickActionsView")' in kind_selector
# Existing callbacks still run the original setter before refreshing the glass.
for name, original in (('NPGQuickSetSelected', 'NPGQuickOriginalSelected'),
                       ('NPGQuickSetHighlighted', 'NPGQuickOriginalHighlighted')):
    start = actions.index('static void ' + name + '(')
    callback = actions[start:actions.index('\n}', start)]
    assert callback.index('))' + original + ')') < callback.index('NPGUpdateActionGlass(self);')
assert 'NPGQuickInstallStateMethod(cls, @selector(setSelected:)' in actions
assert 'NPGQuickInstallStateMethod(cls, @selector(setHighlighted:)' in actions
assert 'method_getNumberOfArguments(method) != 3' in actions
assert 'strcmp(value, @encode(BOOL))' in actions
assert 'NSArray<UIView *> *siblings = parent.subviews' in actions
assert '[parent insertSubview:glass belowSubview:material]' in actions
assert 'kind == NPGActionQuickAction ? shortSide * 0.5' in actions
assert 'if (NPGActionContainsForegroundGraphic(candidate)) return nil' in actions
assert 'else if (NPGActionIsClass(child, "UIView")) candidates = child.subviews' in actions
assert 'NCNotificationSummaryPlatterContainingView' in src
assert 'NCNotificationSummaryPlatterView' in src
assert 'return platter.window && NPGIsSummaryPlatter(platter) && view.superview == platter;' in src
assert 'NPGMaterialPlatterHost(material)' in src
assert 'static IMP NPGOrigSummaryLayout;' in src
assert 'static IMP NPGOrigSummaryDidMove;' in src
assert 'static dispatch_once_t summaryOnce;' in src
assert 'if (*original) return YES;' in src
assert 'if (summary.window && NPGIsSummaryPlatter(summary)) [summary setNeedsLayout]' in src
assert '!NPGIsSummaryPlatter(platter)' in src
assert (root / 'tests/hierarchy_scope.py').is_file()
assert (root / 'tests/hierarchy_standins.m').is_file()
assert (root / 'tests/performance_equivalence.py').is_file()
assert (root / 'tests/performance_pixels.py').is_file()
assert (root / 'tests/fixtures/edge_022_reference.txt').is_file()
assert 'FIXTURE_SHA = \'8f3ed93c56ead6fb0dee33845c491b3e898d25db6bdc28c0e10abe9cab53fc03\'' in (root / 'tests/performance_pixels.py').read_text()
assert 'NPGMakeColumnEdgePixel' in npg and 'free(columnSamples);' in npg
assert 'python3 tests/performance_pixels.py --require-columns' in workflow
assert 'python3 tests/performance_equivalence.py' in workflow
print('blur selector, RootHide package, and scoped host source checks passed')
