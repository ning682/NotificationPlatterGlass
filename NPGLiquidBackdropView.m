#import "NPGLiquidBackdropView.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/message.h>

// The installed Liquid Dock SpringBoard dylib supplies the actual CA-backed
// LGLiveBackdropView; its companion backboardd dylib supplies the Metal pass.
// This adapter only constructs/positions that existing host view.
static NSString *const kNPGFilterType = @"com.hang.liquiddock.liquidglass.notification";
static NSString *const kNPGGroupName = @"Notification";
static NSString *const kFilterAttachedNotification = @"LGLiveBackdropViewFilterDidAttach";

@interface NPGLiquidBackdropView ()
@property(nonatomic, strong) UIView *backend;
@property(nonatomic, strong) id observer;
@property(nonatomic, readwrite, getter=isFilterAttached) BOOL filterAttached;
@property(nonatomic, copy) void (^filterReadyHandler)(void);
@property(nonatomic) BOOL readyWasAnnounced;
- (void)npg_announceReadyIfNeeded;
@end

@implementation NPGLiquidBackdropView

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = UIColor.clearColor;
        self.opaque = NO;
        self.userInteractionEnabled = NO;
        self.clipsToBounds = YES;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        [self ensureBackend];
    }
    return self;
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.window && !self.backend) [self ensureBackend];
    [self applyLiquidFilter];
}

- (void)ensureBackend {
    Class c = NSClassFromString(@"LGLiveBackdropView");
    SEL init = NSSelectorFromString(@"initWithFrame:groupName:filterType:");
    if (!c || ![c instancesRespondToSelector:init]) return;

    if (!self.observer) {
        __weak typeof(self) weakSelf = self;
        self.observer = [[NSNotificationCenter defaultCenter]
            addObserverForName:kFilterAttachedNotification object:nil queue:NSOperationQueue.mainQueue
            usingBlock:^(NSNotification *note) {
                typeof(self) strongSelf = weakSelf;
                if (!strongSelf || note.object != strongSelf.backend) return;
                SEL attached = NSSelectorFromString(@"lgFilterAttached");
                if (![strongSelf.backend respondsToSelector:attached] ||
                    !((BOOL (*)(id, SEL))objc_msgSend)(strongSelf.backend, attached)) return;
                strongSelf.filterAttached = YES;
                [strongSelf npg_announceReadyIfNeeded];
            }];
    }

    self.backend = ((id (*)(id, SEL, CGRect, id, id))objc_msgSend)(
        [c alloc], init, self.bounds, kNPGGroupName, kNPGFilterType);
    if (![self.backend isKindOfClass:UIView.class]) {
        self.backend = nil;
        return;
    }
    self.backend.userInteractionEnabled = NO;
    self.backend.backgroundColor = UIColor.clearColor;
    self.backend.opaque = NO;
    self.backend.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.backend.layer.cornerCurve = kCACornerCurveContinuous;
    self.backend.layer.masksToBounds = YES;
    [self addSubview:self.backend];
    [self setNeedsLayout];
    [self applyLiquidFilter];
}

- (BOOL)isFilterAttached {
    SEL s = NSSelectorFromString(@"lgFilterAttached");
    return self.backend && [self.backend respondsToSelector:s] &&
           ((BOOL (*)(id, SEL))objc_msgSend)(self.backend, s);
}

- (void)npg_announceReadyIfNeeded {
    if (!self.isFilterAttached || self.readyWasAnnounced || !self.filterReadyHandler) return;
    self.readyWasAnnounced = YES;
    self.filterReadyHandler();
}

- (void)setFilterReadyHandler:(void (^)(void))filterReadyHandler {
    _filterReadyHandler = [filterReadyHandler copy];
    if (self.isFilterAttached)
        dispatch_async(dispatch_get_main_queue(), ^{ [self npg_announceReadyIfNeeded]; });
}

- (void)applyLiquidFilter {
    if (!self.backend) [self ensureBackend];
    SEL s = NSSelectorFromString(@"applyFilters");
    if (self.backend && [self.backend respondsToSelector:s])
        ((void (*)(id, SEL))objc_msgSend)(self.backend, s);
    self.filterAttached = self.isFilterAttached;
    [self npg_announceReadyIfNeeded];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.backend.frame = self.bounds;
    self.backend.layer.cornerRadius = self.layer.cornerRadius;
    self.backend.layer.cornerCurve = kCACornerCurveContinuous;
    self.backend.layer.masksToBounds = YES;
    SEL shapeRect = NSSelectorFromString(@"setLgShapeRect:");
    SEL shapeRadius = NSSelectorFromString(@"setLgShapeCornerRadius:");
    if ([self.backend respondsToSelector:shapeRect])
        ((void (*)(id, SEL, CGRect))objc_msgSend)(self.backend, shapeRect, self.bounds);
    if ([self.backend respondsToSelector:shapeRadius])
        ((void (*)(id, SEL, CGFloat))objc_msgSend)(self.backend, shapeRadius, self.layer.cornerRadius);
    [self applyLiquidFilter];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    [super traitCollectionDidChange:previous];
    if (previous.userInterfaceStyle != self.traitCollection.userInterfaceStyle) {
        self.filterAttached = NO;
        [self applyLiquidFilter];
    }
}

- (void)dealloc {
    if (self.observer) [[NSNotificationCenter defaultCenter] removeObserver:self.observer];
}

@end
