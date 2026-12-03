#import <UIKit/UIKit.h>

@interface NPGGlassPlatterView : UIView
@property(nonatomic) CGFloat glassCornerRadius;
@property(nonatomic) NSInteger blurStyleIndex;
@property(nonatomic) CGFloat blurIntensity;
@property(nonatomic) CGFloat blurOpacity;
@property(nonatomic) CGFloat edgeBrightness;
@property(nonatomic) CGFloat edgeThickness;
@property(nonatomic, readonly, getter=isLiquidGlassReady) BOOL liquidGlassReady;
@property(nonatomic) BOOL standaloneLiquidGlass;
@property(nonatomic, readonly, getter=isLiquidGlassRendered) BOOL liquidGlassRendered;
@property(nonatomic, copy) void (^liquidGlassReadyHandler)(void);
@end
