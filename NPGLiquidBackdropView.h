#import <UIKit/UIKit.h>

/// Native CABackdropLayer frosted glass surface for notification cards.
/// Uses QuartzCore's built-in gaussianBlur + colorSaturate with zero custom
/// backboardd hooks and zero refraction distortion.
@interface NPGLiquidBackdropView : UIView
@property(nonatomic, readonly, getter=isFilterAttached) BOOL filterAttached;
@property(nonatomic, readonly, getter=isFilterRendered) BOOL filterRendered;
@property(nonatomic, getter=isFilterEnabled) BOOL filterEnabled;
- (void)setFilterReadyHandler:(void (^)(void))filterReadyHandler;
- (void)applyLiquidFilter;
@end
