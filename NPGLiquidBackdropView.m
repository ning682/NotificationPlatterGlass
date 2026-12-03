#import "NPGLiquidBackdropView.h"
#import "Shared/NPGGlassProtocol.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>
#import <notify.h>
#import <math.h>
#import <stdatomic.h>

static NSString *const kNPGFilterBase = @NPG_GLASS_NOTIFICATION_FILTER;
static NSString *const kNPGGroupName = @NPG_GLASS_GROUP_NAME;
static NSString *const kNPGGroupNamespace = @NPG_GLASS_GROUP_NAMESPACE;
static CFStringRef const kNPGParametersReloaded = CFSTR(NPG_GLASS_PARAMETERS_RELOADED);
static const CGFloat kNPGBackdropBlurRadius = 18.0;
static const CGFloat kNPGBackdropSaturation = 1.65;
static _Atomic uint32_t sNPGBackdropInstanceCounter = 0;

@interface NPGLiquidBackdropView ()
@property(nonatomic, readwrite, getter=isFilterAttached) BOOL filterAttached;
@property(nonatomic, readwrite, getter=isFilterRendered) BOOL filterRendered;
@property(nonatomic, copy) void (^filterReadyHandler)(void);
@property(nonatomic, copy) NSString *instanceGroupName;
@property(nonatomic, copy) NSString *appliedFilterType;
@property(nonatomic) NSUInteger retryGeneration;
@property(nonatomic) NSUInteger retryCount;
@property(nonatomic) BOOL retryScheduled;
@property(nonatomic) int renderedNotifyToken;
@property(nonatomic, copy) NSString *renderedNotifyName;
- (NSString *)effectiveFilterType;
- (void)configureBackdrop;
- (void)scheduleBoundedRetry;
- (void)cancelRenderedObserver;
- (void)observeRenderedForFilterType:(NSString *)type;
- (void)handleParametersReloaded;
- (void)notifyFilterStateChanged;
@end

static NSHashTable<NPGLiquidBackdropView *> *sNPGReloadViews;
static BOOL sNPGReloadObserverInstalled;

static void NPGParametersDidReload(CFNotificationCenterRef center, void *observer,
                                   CFStringRef name, const void *object,
                                   CFDictionaryRef userInfo) {
    (void)center; (void)observer; (void)name; (void)object; (void)userInfo;
    dispatch_async(dispatch_get_main_queue(), ^{
        for (NPGLiquidBackdropView *view in sNPGReloadViews.allObjects) {
            [view handleParametersReloaded];
        }
    });
}

static void NPGRegisterReloadView(NPGLiquidBackdropView *view) {
    if (!view) return;
    if (!sNPGReloadViews) sNPGReloadViews = [NSHashTable weakObjectsHashTable];
    [sNPGReloadViews addObject:view];
    if (sNPGReloadObserverInstalled) return;
    sNPGReloadObserverInstalled = YES;
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
        NULL, NPGParametersDidReload, kNPGParametersReloaded, NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately);
}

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
        uint32_t instanceId = atomic_fetch_add(&sNPGBackdropInstanceCounter, 1) + 1;
        _instanceGroupName = [NSString stringWithFormat:@"%@.%u", kNPGGroupName, instanceId];
        _renderedNotifyToken = NOTIFY_TOKEN_INVALID;
    }
    return self;
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.isFilterEnabled) [self applyLiquidFilter];
}

- (void)configureBackdrop {
    Class cls = NSClassFromString(@"CABackdropLayer");
    if (!cls || ![self.layer isKindOfClass:cls]) return;
    @try {
        [self.layer setValue:@NO forKey:@"layerUsesCoreImageFilters"];
        [self.layer setValue:@NO forKey:@"windowServerAware"];
        [self.layer setValue:self.instanceGroupName forKey:@"groupName"];
        [self.layer setValue:kNPGGroupNamespace forKey:@"groupNamespace"];
        [self.layer setValue:@YES forKey:@"ignoresScreenClip"];
        CGFloat area = MAX(1.0, self.bounds.size.width * self.bounds.size.height);
        CGFloat scale = MIN(0.75, MAX(0.35, sqrt(12000.0 / area)));
        [self.layer setValue:@(scale) forKey:@"scale"];
    } @catch (__unused NSException *exception) {}
}

- (NSString *)effectiveFilterType {
    CGFloat shortest = MIN(CGRectGetWidth(self.bounds), CGRectGetHeight(self.bounds));
    CGFloat radius = self.layer.cornerRadius;
    CGFloat ratio = shortest > 0.0 ? fmin(fmax(radius / shortest, 0.0), 0.5) : 0.0;
    NSInteger step = (NSInteger)llround(ratio * 32.0);
    if (step < 0) step = 0;
    if (step > 16) step = 16;
    NSString *base = [kNPGFilterBase stringByAppendingFormat:@".r%ld", (long)step];
    return self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark
        ? [base stringByAppendingString:@".dark"] : base;
}

- (void)scheduleBoundedRetry {
    static const NSTimeInterval delays[] = {0.10, 0.30, 0.75, 1.50, 3.00};
    if (!self.isFilterEnabled || self.retryScheduled || self.retryCount >= 5) return;
    NSUInteger generation = self.retryGeneration;
    NSTimeInterval delay = delays[self.retryCount++];
    self.retryScheduled = YES;
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        NPGLiquidBackdropView *strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.isFilterEnabled ||
            strongSelf.retryGeneration != generation) return;
        strongSelf.retryScheduled = NO;
        [strongSelf applyLiquidFilter];
    });
}

- (void)cancelRenderedObserver {
    if (self.renderedNotifyToken != NOTIFY_TOKEN_INVALID) {
        notify_cancel(self.renderedNotifyToken);
        self.renderedNotifyToken = NOTIFY_TOKEN_INVALID;
    }
    self.renderedNotifyName = nil;
}

- (void)observeRenderedForFilterType:(NSString *)type {
    if (!type.length) return;
    NSString *notifyName = [type stringByAppendingString:@NPG_GLASS_RENDERED_SUFFIX];
    if ([self.renderedNotifyName isEqualToString:notifyName] &&
        self.renderedNotifyToken != NOTIFY_TOKEN_INVALID) {
        uint64_t state = 0;
        if (notify_get_state(self.renderedNotifyToken, &state) == NOTIFY_STATUS_OK && state != 0) {
            if (!self.filterRendered) {
                self.filterRendered = YES;
                [self notifyFilterStateChanged];
            }
        }
        return;
    }
    [self cancelRenderedObserver];
    int token = NOTIFY_TOKEN_INVALID;
    __weak typeof(self) weakSelf = self;
    NSString *expectedType = [type copy];
    uint32_t status = notify_register_dispatch(
        notifyName.UTF8String, &token, dispatch_get_main_queue(), ^(int notifyToken) {
            NPGLiquidBackdropView *strongSelf = weakSelf;
            if (!strongSelf || !strongSelf.isFilterEnabled || !strongSelf.isFilterAttached ||
                ![strongSelf.appliedFilterType isEqualToString:expectedType]) return;
            uint64_t state = 0;
            if (notify_get_state(notifyToken, &state) != NOTIFY_STATUS_OK || state == 0) return;
            if (!strongSelf.isFilterRendered) {
                strongSelf.filterRendered = YES;
                [strongSelf notifyFilterStateChanged];
            }
        });
    if (status != NOTIFY_STATUS_OK) return;
    self.renderedNotifyToken = token;
    self.renderedNotifyName = notifyName;
    uint64_t state = 0;
    if (notify_get_state(token, &state) == NOTIFY_STATUS_OK && state != 0) {
        self.filterRendered = YES;
    }
}

- (void)handleParametersReloaded {
    if (!self.isFilterEnabled) return;
    BOOL hadState = self.filterAttached || self.filterRendered;
    [self cancelRenderedObserver];
    self.filterAttached = NO;
    self.filterRendered = NO;
    self.appliedFilterType = nil;
    self.retryCount = 0;
    self.retryGeneration++;
    self.retryScheduled = NO;
    if (hadState) [self notifyFilterStateChanged];
    [self applyLiquidFilter];
}

- (void)notifyFilterStateChanged {
    if (self.filterReadyHandler) self.filterReadyHandler();
}

- (void)setFilterReadyHandler:(void (^)(void))handler {
    _filterReadyHandler = [handler copy];
    if (self.filterAttached || self.filterRendered) {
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
    self.retryGeneration++;
    self.retryCount = 0;
    self.retryScheduled = NO;
    if (!enabled) {
        [self cancelRenderedObserver];
        @try { self.layer.filters = nil; } @catch (__unused NSException *exception) {}
        self.filterAttached = NO;
        self.filterRendered = NO;
        self.appliedFilterType = nil;
        [self notifyFilterStateChanged];
        return;
    }
    NPGRegisterReloadView(self);
    [self applyLiquidFilter];
}

- (void)applyLiquidFilter {
    if (!self.isFilterEnabled) return;
    Class backdropCls = NSClassFromString(@"CABackdropLayer");
    if (!backdropCls || ![self.layer isKindOfClass:backdropCls] || CGRectIsEmpty(self.bounds)) return;
    NPGRegisterReloadView(self);
    [self configureBackdrop];
    NSString *type = [self effectiveFilterType];
    Class filterCls = NSClassFromString(@"CAFilter");
    SEL factory = NSSelectorFromString(@"filterWithType:");
    id filter = (filterCls && [filterCls respondsToSelector:factory])
        ? ((id (*)(Class, SEL, NSString *))objc_msgSend)(filterCls, factory, type) : nil;
    if (!filter) {
        BOOL hadState = self.filterAttached || self.filterRendered;
        [self cancelRenderedObserver];
        self.filterAttached = NO;
        self.filterRendered = NO;
        self.appliedFilterType = nil;
        if (hadState) [self notifyFilterStateChanged];
        [self scheduleBoundedRetry];
        return;
    }

    NSString *existingType = nil;
    @try {
        NSArray *filters = self.layer.filters;
        if (filters.count > 0) existingType = [filters.lastObject valueForKey:@"type"];
    } @catch (__unused NSException *exception) {}
    if ([existingType isEqualToString:type] && [self.appliedFilterType isEqualToString:type]) {
        self.filterAttached = YES;
        [self observeRenderedForFilterType:type];
        return;
    }
    BOOL wasRendered = self.filterRendered;
    self.filterRendered = NO;
    [self observeRenderedForFilterType:type];
    NSMutableArray *filterChain = [NSMutableArray arrayWithCapacity:3];
    id blurFilter = ((id (*)(Class, SEL, NSString *))objc_msgSend)(filterCls, factory, @"gaussianBlur");
    if (blurFilter) {
        @try {
            [blurFilter setValue:@(kNPGBackdropBlurRadius) forKey:@"inputRadius"];
            [blurFilter setValue:@YES forKey:@"inputNormalizeEdges"];
            [filterChain addObject:blurFilter];
        } @catch (__unused NSException *exception) {}
    }
    id satFilter = ((id (*)(Class, SEL, NSString *))objc_msgSend)(filterCls, factory, @"colorSaturate");
    if (satFilter) {
        @try {
            [satFilter setValue:@(kNPGBackdropSaturation) forKey:@"inputAmount"];
            [filterChain addObject:satFilter];
        } @catch (__unused NSException *exception) {}
    }
    [filterChain addObject:filter];
    @try {
        [self.layer setValue:@1.0 forKey:@"zoom"];
        self.layer.filters = filterChain;
    } @catch (__unused NSException *exception) {
        [self cancelRenderedObserver];
        self.filterAttached = NO;
        self.filterRendered = NO;
        if (wasRendered) [self notifyFilterStateChanged];
        [self scheduleBoundedRetry];
        return;
    }
    self.appliedFilterType = type;
    self.filterAttached = YES;
    self.retryGeneration++;
    self.retryCount = 0;
    self.retryScheduled = NO;
    [self notifyFilterStateChanged];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.isFilterEnabled) [self applyLiquidFilter];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    [super traitCollectionDidChange:previous];
    if (self.isFilterEnabled && previous.userInterfaceStyle != self.traitCollection.userInterfaceStyle) {
        BOOL hadState = self.filterAttached || self.filterRendered;
        [self cancelRenderedObserver];
        self.filterAttached = NO;
        self.filterRendered = NO;
        self.appliedFilterType = nil;
        self.retryGeneration++;
        self.retryCount = 0;
        self.retryScheduled = NO;
        if (hadState) [self notifyFilterStateChanged];
        [self applyLiquidFilter];
    }
}

- (void)dealloc {
    [self cancelRenderedObserver];
}

@end
