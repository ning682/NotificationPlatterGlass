#import "PreferencesHeaders.h"
#import <CoreFoundation/CoreFoundation.h>
@interface NPGRootListController : PSListController
@end

static CFStringRef const kNPGDomain = CFSTR("com.ning.notificationplatterglass");
static CFStringRef const kNPGNotify = CFSTR("com.ning.notificationplatterglass.preferences-changed");

@implementation NPGRootListController
- (NSMutableArray *)specifiers {
    // Keep PSListController's cache without linking its private ivar symbol.
    NSMutableArray *specifiers = [self valueForKey:@"_specifiers"];
    if (!specifiers) {
        specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
        [self setValue:specifiers forKey:@"_specifiers"];
    }
    return specifiers;
}
- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (!key.length) return [specifier propertyForKey:@"default"];
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, kNPGDomain);
    return value ? CFBridgingRelease(value) : ([specifier propertyForKey:@"default"] ?: @9);
}
- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (!key.length || !value) return;
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, kNPGDomain);
    CFPreferencesAppSynchronize(kNPGDomain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), kNPGNotify, NULL, NULL, true);
}
@end
