// DKInteractionIconHooks.xm — 按所选方案替换播放页互动按钮图标，并在切回原生时还原。

#import "DKInteractionIcons.h"
#import "DKInteractionIconDraw.h"
#import "DKKeys.h"
#import "DKSettings.h"
#import "DKUtils.h"
#import "DouyinHeaders.h"
#import <objc/runtime.h>

@interface DKInteractionIconState : NSObject
@property (nonatomic, weak) UIImageView *view;
@property (nonatomic, strong) UIImage *nativeImage;
@property (nonatomic, strong) UIImage *replacement;
@property (nonatomic) NSUInteger depth;
@end

@implementation DKInteractionIconState
@end

static char kDKInteractionIconState;
static NSHashTable<AWEFeedVideoButton *> *gDKIconButtons;

static BOOL DKIconNameInFamily(NSString *name, NSString *family) {
    return [name isEqualToString:family] || [name hasPrefix:[family stringByAppendingString:@"_"]];
}

// 图文卡片的 mask 图在点赞、收藏后仍用同一资源名，靠原生图是否已变成实心态区分。
static BOOL DKIconImageLooksFilled(UIImage *image) {
    CGImageRef cgImage = image.CGImage;
    if (!cgImage) return NO;
    size_t width = 16;
    size_t height = 16;
    size_t bytesPerRow = width * 4;
    NSMutableData *data = [NSMutableData dataWithLength:bytesPerRow * height];
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(data.mutableBytes, width, height, 8, bytesPerRow, space,
                                                 kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(space);
    if (!context) return NO;
    CGContextDrawImage(context, CGRectMake(0, 0, width, height), cgImage);
    CGContextRelease(context);

    const uint8_t *pixels = (const uint8_t *)data.bytes;
    NSUInteger opaque = 0;
    NSUInteger total = width * height;
    for (NSUInteger i = 0; i < total; i++) {
        if (pixels[i * 4 + 3] > 40) opaque++;
    }
    return total > 0 && (CGFloat)opaque / (CGFloat)total > 0.28;
}

static DKInteractionIconSlot DKInteractionIconSlotForButton(AWEFeedVideoButton *button, UIImage *nativeImage) {
    NSString *name = button.imageNameString;
    if (![name isKindOfClass:NSString.class]) return DKInteractionIconUnknown;

    NSArray<NSString *> *families = @[
        @"icon_home_like_before", @"icon_home_like_after", @"icon_home_comment",
        @"icon_home_unfavorite_v2", @"icon_home_favorite_v2", @"iconHomeShareRight"
    ];
    for (NSInteger slot = 0; slot < (NSInteger)families.count; slot++) {
        if (DKIconNameInFamily(name, families[slot])) return (DKInteractionIconSlot)slot;
    }
    if (DKIconNameInFamily(name, @"icon_home_favorite_imactive")) return DKInteractionIconFavoriteBefore;
    if (DKIconNameInFamily(name, @"icon_home_favorite_active")) return DKInteractionIconFavoriteAfter;
    if (DKIconNameInFamily(name, @"icon_home_share_v2")) return DKInteractionIconShare;

    if (DKIconNameInFamily(name, @"img_like_mask")) {
        return DKIconImageLooksFilled(nativeImage) ? DKInteractionIconLikeAfter : DKInteractionIconLikeBefore;
    }
    if (DKIconNameInFamily(name, @"img_collect_mask")) {
        return DKIconImageLooksFilled(nativeImage) ? DKInteractionIconFavoriteAfter : DKInteractionIconFavoriteBefore;
    }
    if (DKIconNameInFamily(name, @"img_comment_mask")) return DKInteractionIconComment;
    if (DKIconNameInFamily(name, @"img_share_mask")) return DKInteractionIconShare;
    return DKInteractionIconUnknown;
}

static NSInteger DKInteractionIconCurrentStyle(void) {
    NSInteger style = DKPrefInteger(DKKeyInteractionIconStyle);
    if (style < DKInteractionIconStyleNative || style > DKInteractionIconStyleX) return DKInteractionIconStyleNative;
    return style;
}

static BOOL DKIconButtonInScope(AWEFeedVideoButton *button) {
    if (!DKPlayInteractionControllerForView(button)) return NO;
    Class stack = NSClassFromString(@"AWEElementStackView");
    for (UIView *parent = button.superview; parent; parent = parent.superview) {
        if ([parent isKindOfClass:stack]) return YES;
    }
    return NO;
}

static DKInteractionIconState *DKIconState(AWEFeedVideoButton *button, BOOL create) {
    DKInteractionIconState *state = objc_getAssociatedObject(button, &kDKInteractionIconState);
    if (!state && create) {
        state = [[DKInteractionIconState alloc] init];
        objc_setAssociatedObject(button, &kDKInteractionIconState, state, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [gDKIconButtons addObject:button];
    }
    return state;
}

static void DKIconRestore(DKInteractionIconState *state) {
    if (state.replacement && state.view.image == state.replacement) state.view.image = state.nativeImage;
    state.replacement = nil;
}

static NSCache<NSString *, UIImage *> *DKIconImageCache(void) {
    static NSCache *cache;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cache = [[NSCache alloc] init]; });
    return cache;
}

static UIImage *DKInteractionIconImage(DKInteractionIconSlot slot, NSInteger style, CGSize size, CGFloat scale, BOOL light) {
    if (style != DKInteractionIconStyleInstagram && style != DKInteractionIconStyleX) return nil;
    if (!isfinite(size.width) || !isfinite(size.height) || !isfinite(scale)) return nil;
    if (size.width <= 0 || size.height <= 0 || scale <= 0) return nil;
    if (MAX(size.width, size.height) * scale > 2048) return nil;

    NSString *key = [NSString stringWithFormat:@"%ld/%ld/%.2f/%.2f/%.2f/%d",
                     (long)slot, (long)style, size.width, size.height, scale, light];
    UIImage *cached = [DKIconImageCache() objectForKey:key];
    if (cached) return cached;

    UIGraphicsImageRendererFormat *format = UIGraphicsImageRendererFormat.preferredFormat;
    format.opaque = NO;
    format.scale = scale;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:size format:format];
    CGFloat side = MIN(size.width, size.height);
    CGRect iconRect = CGRectMake((size.width - side) / 2.0, (size.height - side) / 2.0, side, side);
    UIImage *icon = [renderer imageWithActions:^(UIGraphicsImageRendererContext *rendererContext) {
        DKInteractionIconDraw(rendererContext.CGContext, slot, style, iconRect, light);
    }];
    // 图标先在无阴影画布成形，再整体投影，贴近信息流原生图标。iOS 16.1 不能在位图上下文开透明层。
    UIImage *image = [renderer imageWithActions:^(UIGraphicsImageRendererContext *rendererContext) {
        CGContextSetShadowWithColor(rendererContext.CGContext, CGSizeMake(0, 0.5), light ? 1.4 : 1.2,
                                    [UIColor colorWithWhite:0 alpha:light ? 0.28 : 0.34].CGColor);
        [icon drawAtPoint:CGPointZero];
    }];
    image = [image imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    if (image) {
        [DKIconImageCache() setObject:image forKey:key
                                 cost:(NSUInteger)(size.width * scale * size.height * scale * 4)];
    }
    return image;
}

static void DKIconApply(AWEFeedVideoButton *button) {
    if (!NSThread.isMainThread) return;
    UIImageView *view = button.buttonImageView;
    DKInteractionIconState *probe = DKIconState(button, NO);
    UIImage *nativeImage = probe.nativeImage ?: view.image;
    DKInteractionIconSlot slot = DKInteractionIconSlotForButton(button, nativeImage);
    BOOL inScope = slot != DKInteractionIconUnknown && DKIconButtonInScope(button);
    DKInteractionIconState *state = DKIconState(button, inScope);
    if (!state || state.depth) return;
    if (!inScope) {
        DKIconRestore(state);
        return;
    }

    if (state.view != view) {
        DKIconRestore(state);
        state.view = view;
        state.nativeImage = view.image;
    } else if (!state.replacement || view.image != state.replacement) {
        state.nativeImage = view.image;
    }

    NSInteger style = DKInteractionIconCurrentStyle();
    CGFloat scale = button.window.screen.scale ?: UIScreen.mainScreen.scale;
    BOOL light = [button.imageNameString containsString:@"_4_light"];
    slot = DKInteractionIconSlotForButton(button, state.nativeImage);
    UIImage *image = DKInteractionIconImage(slot, style, view.bounds.size, scale, light);
    if (!image) {
        DKIconRestore(state);
        return;
    }
    state.replacement = image;
    if (view.image != image) view.image = image;
}

// 原生写入期间先露出原生图，写完再换成方案图；嵌套 setter 只在最外层应用一次。
static DKInteractionIconState *DKIconBeginWrite(AWEFeedVideoButton *button) {
    if (!NSThread.isMainThread) return nil;
    DKInteractionIconState *state = DKIconState(button, DKIconButtonInScope(button));
    if (state && state.depth++ == 0) DKIconRestore(state);
    return state;
}

static void DKIconEndWrite(AWEFeedVideoButton *button, DKInteractionIconState *state) {
    if (state && state.depth) state.depth--;
    DKIconApply(button);
}

void DKInteractionIconsRefresh(void) {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ DKInteractionIconsRefresh(); });
        return;
    }
    [DKIconImageCache() removeAllObjects];
    for (AWEFeedVideoButton *button in gDKIconButtons.allObjects) DKIconApply(button);
}

%group DKInteractionIconHooks

%hook AWEFeedVideoButton

- (void)didMoveToWindow {
    %orig;
    DKIconApply(self);
}

- (void)layoutSubviews {
    %orig;
    DKIconApply(self);
}

- (void)setImage:(UIImage *)image {
    DKInteractionIconState *state = DKIconBeginWrite(self);
    %orig;
    DKIconEndWrite(self, state);
}

- (void)setImageNameString:(NSString *)name {
    DKInteractionIconState *state = DKIconBeginWrite(self);
    %orig;
    DKIconEndWrite(self, state);
}

%end

// 图片尺寸在容器布局时才排好；按钮刚写图时还没有尺寸，容器布局后再应用一次。
%hook AWEFeedVideoButtonContainerView

- (void)layoutSubviews {
    %orig;
    UIView *button = self.superview;
    if ([button isKindOfClass:%c(AWEFeedVideoButton)]) DKIconApply((AWEFeedVideoButton *)button);
}

%end

%end

%ctor {
    gDKIconButtons = [NSHashTable weakObjectsHashTable];
    DKSettingsRegister(DKKeyInteractionIconStyle, ^AWESettingItemModel *{
        AWESettingItemModel *item = DKMakeChoice(DKKeyInteractionIconStyle, @"互动按钮图标",
                                                 @[ @"原生", @"Instagram 风格", @"X 风格" ]);
        DKSettingsOnChange(item, ^{ DKInteractionIconsRefresh(); });
        return DKSettingsWithInfo(item,
            @"替换播放页右侧点赞、评论、收藏、分享的图标。"
            @"原生为抖音原样；Instagram 风格为爱心、评论气泡、书签和纸飞机；"
            @"X 风格为爱心、回复气泡、书签和转发箭头。"
            @"点赞后爱心变为对应平台的红色，收藏后书签变为实心。");
    });

    Class button = NSClassFromString(@"AWEFeedVideoButton");
    Class container = NSClassFromString(@"AWEFeedVideoButtonContainerView");
    BOOL buttonOK = button
        && class_getInstanceMethod(button, @selector(setImageNameString:))
        && class_getInstanceMethod(button, @selector(setImage:))
        && class_getInstanceMethod(button, @selector(buttonImageView));
    if (buttonOK && container) %init(DKInteractionIconHooks);
}
