#import <UIKit/UIKit.h>

@interface NPGGlassPlatterView : UIView
@property(nonatomic) CGFloat glassCornerRadius;
@property(nonatomic) NSInteger blurStyleIndex;
@property(nonatomic) CGFloat blurIntensity;
@property(nonatomic) CGFloat blurOpacity;
@property(nonatomic) CGFloat edgeBrightness;
@property(nonatomic) CGFloat edgeThickness;
// Notification cards use a tint-only surface; the default initializer keeps the button material.
- (instancetype)initWithFrame:(CGRect)frame notificationCard:(BOOL)notificationCard;
@end
