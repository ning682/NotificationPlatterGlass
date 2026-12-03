#import <UIKit/UIKit.h>

/// NPG-owned CA backdrop surface. The matching Metal filter is installed by
/// NPGBackboardd; readiness is reported only after its first completed render.
@interface NPGLiquidBackdropView : UIView
@property(nonatomic, readonly, getter=isFilterAttached) BOOL filterAttached;
@property(nonatomic, readonly, getter=isFilterRendered) BOOL filterRendered;
@property(nonatomic, getter=isFilterEnabled) BOOL filterEnabled;
- (void)setFilterReadyHandler:(void (^)(void))filterReadyHandler;
- (void)applyLiquidFilter;
@end
