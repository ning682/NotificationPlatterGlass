#import <UIKit/UIKit.h>

/// SpringBoard-side adapter for Liquid Dock 1.1's existing CA/Metal backend.
/// The backend is looked up at runtime; NPG keeps its old surface as fallback.
@interface NPGLiquidBackdropView : UIView
@property(nonatomic, readonly, getter=isFilterAttached) BOOL filterAttached;
- (void)setFilterReadyHandler:(void (^)(void))filterReadyHandler;
- (void)applyLiquidFilter;
@end
