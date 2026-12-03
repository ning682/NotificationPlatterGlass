#import "NPGLiquidBackdropView.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>

static const CGFloat kNPGBaseBlurRadius = 15.0;
static const CGFloat kNPGBaseSaturation = 1.65;
static const CGFloat kNPGBackdropScale = 0.50;

@interface NPGLiquidBackdropView ()
@property(nonatomic, readwrite, getter=isFilterAttached) BOOL filterAttached;
@property(nonatomic, readwrite, getter=isFilterRendered) BOOL filterRendered;
@property(nonatomic, copy) void (^filterReadyHandler)(void);
@property(nonatomic, strong) UIView *tintView;
@property(nonatomic) BOOL backdropConfigured;
- (void)configureBackdrop;
- (void)updateTintAppearance;
- (void)notifyFilterStateChanged;
@end

@implementation NPGLiquidBackdropView
@synthesize filterAttached = _filterAttached;
@synthesize filterRendered = _filterRendered;
@synthesize filterEnabled = _filterEnabled;

+ (Class)layerClass {
    Class cls = NSClassFromString(@"CABackdropLayer");
    return cls ?: CALayer.class;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = UIColor.clearColor;
        self.opaque = NO;
        self.userInteractionEnabled = NO;
        self.clipsToBounds = YES;
        self.layer.cornerCurve = kCACornerCurveContinuous;

        _tintView = [[UIView alloc] initWithFrame:self.bounds];
        _tintView.userInteractionEnabled = NO;
        _tintView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:_tintView];
        [self updateTintAppearance];
    }
    return self;
}

- (void)updateTintAppearance {
    BOOL dark = self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    self.tintView.backgroundColor = dark
        ? [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:0.28]
        : [UIColor colorWithWhite:1.0 alpha:0.22];
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.isFilterEnabled && !self.isFilterAttached) [self applyLiquidFilter];
}

- (void)configureBackdrop {
    if (self.backdropConfigured) return;
    Class cls = NSClassFromString(@"CABackdropLayer");
    if (!cls || ![self.layer isKindOfClass:cls]) return;
    @try {
        [self.layer setValue:@NO forKey:@"layerUsesCoreImageFilters"];
        [self.layer setValue:@YES forKey:@"windowServerAware"];
        [self.layer setValue:@(kNPGBackdropScale) forKey:@"scale"];
        self.backdropConfigured = YES;
    } @catch (__unused NSException *exception) {}
}

- (void)notifyFilterStateChanged {
    if (self.filterReadyHandler) self.filterReadyHandler();
}

- (void)setFilterReadyHandler:(void (^)(void))handler {
    _filterReadyHandler = [handler copy];
    if (self.filterAttached && self.filterRendered) {
        __weak typeof(self) weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf notifyFilterStateChanged];
        });
    }
}

- (BOOL)isFilterAttached { return _filterAttached; }
- (BOOL)isFilterRendered { return _filterRendered; }
- (BOOL)isFilterEnabled { return _filterEnabled; }

- (void)setFilterEnabled:(BOOL)enabled {
    if (_filterEnabled == enabled) return;
    _filterEnabled = enabled;
    if (!enabled) {
        @try { self.layer.filters = nil; } @catch (__unused NSException *exception) {}
        self.filterAttached = NO;
        self.filterRendered = NO;
        [self notifyFilterStateChanged];
        return;
    }
    [self applyLiquidFilter];
}

- (void)applyLiquidFilter {
    if (!self.isFilterEnabled) return;
    Class backdropCls = NSClassFromString(@"CABackdropLayer");
    if (!backdropCls || ![self.layer isKindOfClass:backdropCls]) return;
    [self configureBackdrop];
    [self updateTintAppearance];

    if (self.filterAttached && self.filterRendered && self.layer.filters.count > 0) return;

    Class filterCls = NSClassFromString(@"CAFilter");
    SEL factory = NSSelectorFromString(@"filterWithType:");
    if (!filterCls || ![filterCls respondsToSelector:factory]) return;

    NSMutableArray *filters = [NSMutableArray arrayWithCapacity:2];
    id blurFilter = ((id (*)(Class, SEL, NSString *))objc_msgSend)(filterCls, factory, @"gaussianBlur");
    if (blurFilter) {
        @try {
            [blurFilter setValue:@(kNPGBaseBlurRadius) forKey:@"inputRadius"];
            [blurFilter setValue:@YES forKey:@"inputNormalizeEdges"];
            [filters addObject:blurFilter];
        } @catch (__unused NSException *exception) {}
    }
    id satFilter = ((id (*)(Class, SEL, NSString *))objc_msgSend)(filterCls, factory, @"colorSaturate");
    if (satFilter) {
        @try {
            [satFilter setValue:@(kNPGBaseSaturation) forKey:@"inputAmount"];
            [filters addObject:satFilter];
        } @catch (__unused NSException *exception) {}
    }
    if (filters.count == 0) return;

    @try {
        self.layer.filters = filters;
    } @catch (__unused NSException *exception) {
        return;
    }
    self.filterAttached = YES;
    self.filterRendered = YES;
    [self notifyFilterStateChanged];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!CGRectEqualToRect(self.tintView.frame, self.bounds))
        self.tintView.frame = self.bounds;
    if (self.isFilterEnabled && !self.isFilterAttached) [self applyLiquidFilter];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    [super traitCollectionDidChange:previous];
    if (previous.userInterfaceStyle != self.traitCollection.userInterfaceStyle) {
        [self updateTintAppearance];
    }
}

@end
