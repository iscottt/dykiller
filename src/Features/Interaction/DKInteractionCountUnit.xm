// DKInteractionCountUnit.xm — 播放页点赞、评论、收藏、转发数按开关改用 k / m / b。
// 41.5.0 右侧按钮经 AWEPlayInteractionRightElementlHelper showStringFromNumber: 出「万 / 亿」；
// 部分场景（如图集点赞）直接把原始整数写进 AWEFeedVideoButton。两处都改，关闭开关后写回原生文案。

#import "DouyinHeaders.h"
#import "DKKeys.h"
#import "DKSettings.h"
#import "DKUtils.h"
#import <math.h>
#import <objc/runtime.h>

static char kDKCountNativeKey;
static char kDKCountValueKey;
static char kDKCountShownKey;

static NSHashTable<AWEFeedVideoButton *> *gDKCountButtons;
static NSNumber *gDKPendingCount;
static NSString *gDKPendingNative;
static NSString *gDKPendingShown;
static BOOL gDKCountApplying;

static BOOL DKCountRead(id number, long long *value) {
    if ([number isKindOfClass:NSNumber.class] || [number isKindOfClass:NSString.class]) {
        *value = [number longLongValue];
        return YES;
    }
    if ([number respondsToSelector:@selector(longLongValue)]) {
        *value = [number longLongValue];
        return YES;
    }
    return NO;
}

// 满 1000 用 k，满 100 万用 m，满 10 亿用 b；一位小数，末尾 .0 去掉。四舍五入后跨档则进下一档。
static NSString *DKCountKMText(long long count) {
    if (count < 0) count = 0;
    if (count < 1000) return [NSString stringWithFormat:@"%lld", count];

    double scaled = 0;
    NSString *unit = nil;
    if (count < 1000000LL) {
        scaled = count / 1000.0;
        unit = @"k";
        if (round(scaled * 10.0) / 10.0 >= 1000.0) {
            scaled = count / 1000000.0;
            unit = @"m";
        }
    } else if (count < 1000000000LL) {
        scaled = count / 1000000.0;
        unit = @"m";
        if (round(scaled * 10.0) / 10.0 >= 1000.0) {
            scaled = count / 1000000000.0;
            unit = @"b";
        }
    } else {
        scaled = count / 1000000000.0;
        unit = @"b";
    }

    double rounded = round(scaled * 10.0) / 10.0;
    if (fabs(rounded - round(rounded)) < 0.05) {
        return [NSString stringWithFormat:@"%.0f%@", rounded, unit];
    }
    return [NSString stringWithFormat:@"%.1f%@", rounded, unit];
}

// 纯数字，或抖音原生的「1.2万 / 1.2亿」。万、亿只有一位小数，回算会有误差，只作 helper 未覆盖时的兜底。
static BOOL DKCountParseDisplay(NSString *text, long long *value) {
    if (text.length == 0) return NO;
    NSString *trimmed = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (trimmed.length == 0) return NO;

    double multiplier = 1;
    NSString *digits = trimmed;
    if ([trimmed hasSuffix:@"万"]) {
        multiplier = 10000;
        digits = [trimmed substringToIndex:trimmed.length - 1];
    } else if ([trimmed hasSuffix:@"亿"]) {
        multiplier = 100000000;
        digits = [trimmed substringToIndex:trimmed.length - 1];
    } else if ([trimmed hasSuffix:@"k"] || [trimmed hasSuffix:@"K"]) {
        multiplier = 1000;
        digits = [trimmed substringToIndex:trimmed.length - 1];
    } else if ([trimmed hasSuffix:@"m"] || [trimmed hasSuffix:@"M"]) {
        multiplier = 1000000;
        digits = [trimmed substringToIndex:trimmed.length - 1];
    } else if ([trimmed hasSuffix:@"b"] || [trimmed hasSuffix:@"B"]) {
        multiplier = 1000000000;
        digits = [trimmed substringToIndex:trimmed.length - 1];
    }

    NSScanner *scanner = [NSScanner scannerWithString:digits];
    scanner.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    double number = 0;
    if (![scanner scanDouble:&number] || !scanner.isAtEnd || number < 0) return NO;
    *value = (long long)llround(number * multiplier);
    return YES;
}

static void DKCountRemember(AWEFeedVideoButton *button, NSString *native, NSNumber *count, NSString *shown) {
    if (!button || !native || !count || !shown) return;
    objc_setAssociatedObject(button, &kDKCountNativeKey, native, OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(button, &kDKCountValueKey, count, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(button, &kDKCountShownKey, shown, OBJC_ASSOCIATION_COPY_NONATOMIC);
    [gDKCountButtons addObject:button];
}

static void DKCountForget(AWEFeedVideoButton *button) {
    objc_setAssociatedObject(button, &kDKCountNativeKey, nil, OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(button, &kDKCountValueKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(button, &kDKCountShownKey, nil, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

static NSString *DKCountWanted(NSString *native, NSNumber *count) {
    if (!DKPrefBool(DKKeyInteractionCountKM) || !count) return native;
    return DKCountKMText(count.longLongValue) ?: native;
}

static void DKCountClearPending(void) {
    gDKPendingCount = nil;
    gDKPendingNative = nil;
    gDKPendingShown = nil;
}

void DKInteractionCountUnitRefresh(void) {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ DKInteractionCountUnitRefresh(); });
        return;
    }
    for (AWEFeedVideoButton *button in gDKCountButtons.allObjects) {
        NSString *native = objc_getAssociatedObject(button, &kDKCountNativeKey);
        NSNumber *count = objc_getAssociatedObject(button, &kDKCountValueKey);
        NSString *shown = objc_getAssociatedObject(button, &kDKCountShownKey);
        if (!native || !count) continue;
        // 分享动效等会把数字换成「分享」，这时不再把计数写回去。
        if (shown.length && button.labelString.length && ![button.labelString isEqualToString:shown]) continue;
        NSString *wanted = DKCountWanted(native, count);
        if ([button.labelString isEqualToString:wanted]) {
            objc_setAssociatedObject(button, &kDKCountShownKey, wanted, OBJC_ASSOCIATION_COPY_NONATOMIC);
            continue;
        }
        gDKCountApplying = YES;
        [button setLabelString:wanted];
        gDKCountApplying = NO;
        objc_setAssociatedObject(button, &kDKCountShownKey, wanted, OBJC_ASSOCIATION_COPY_NONATOMIC);
    }
}

%group DKInteractionCountUnitHooks

%hook AWEPlayInteractionRightElementlHelper

+ (NSString *)showStringFromNumber:(id)number {
    NSString *native = %orig;
    long long value = 0;
    if (!DKCountRead(number, &value)) {
        DKCountClearPending();
        return native;
    }
    NSString *shown = native;
    if (DKPrefBool(DKKeyInteractionCountKM)) {
        shown = DKCountKMText(value) ?: native;
    }
    if (NSThread.isMainThread) {
        gDKPendingCount = @(value);
        gDKPendingNative = native ?: @"";
        gDKPendingShown = shown ?: @"";
    }
    return shown;
}

%end

%hook AWEFeedVideoButton

- (void)setLabelString:(NSString *)labelString {
    if (gDKCountApplying) {
        %orig;
        return;
    }

    NSNumber *pendingCount = gDKPendingCount;
    NSString *pendingNative = gDKPendingNative;
    NSString *pendingShown = gDKPendingShown;
    DKCountClearPending();

    NSString *native = labelString;
    NSNumber *count = nil;
    if (pendingCount && ([labelString isEqualToString:pendingShown] || [labelString isEqualToString:pendingNative])) {
        native = pendingNative;
        count = pendingCount;
    } else {
        long long parsed = 0;
        if (DKCountParseDisplay(labelString, &parsed)) {
            count = @(parsed);
            native = labelString;
        }
    }

    if (!count) {
        DKCountForget(self);
        %orig;
        return;
    }

    NSString *wanted = DKCountWanted(native, count);
    DKCountRemember(self, native, count, wanted);
    %orig(wanted);
}

%end

%end

%ctor {
    gDKCountButtons = [NSHashTable weakObjectsHashTable];
    DKSettingsRegister(DKKeyInteractionCountKM, ^AWESettingItemModel *{
        return DKSettingsOnChange(DKMakeSwitch(DKKeyInteractionCountKM, @"互动数使用 k/m",
            @"开启后，播放页的点赞、评论、收藏、转发数改用国际单位：满 1000 显示为 k，满 100 万显示为 m，满 10 亿显示为 b。"
            @"例如 1200 显示为 1.2k，12300 显示为 12.3k。关闭后恢复抖音默认的万、亿。"),
            ^{ DKInteractionCountUnitRefresh(); });
    });

    Class helper = NSClassFromString(@"AWEPlayInteractionRightElementlHelper");
    Class button = NSClassFromString(@"AWEFeedVideoButton");
    BOOL helperOK = helper && class_getClassMethod(helper, @selector(showStringFromNumber:));
    BOOL buttonOK = button && class_getInstanceMethod(button, @selector(setLabelString:));
    if (helperOK && buttonOK) {
        %init(DKInteractionCountUnitHooks);
    }
}
