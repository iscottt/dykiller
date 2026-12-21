// DKInteractionIconDraw.h — Instagram / X 风格互动图标的矢量绘制接口。

#ifndef DKInteractionIconDraw_h
#define DKInteractionIconDraw_h

#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, DKInteractionIconSlot) {
    DKInteractionIconUnknown = -1,
    DKInteractionIconLikeBefore,
    DKInteractionIconLikeAfter,
    DKInteractionIconComment,
    DKInteractionIconFavoriteBefore,
    DKInteractionIconFavoriteAfter,
    DKInteractionIconShare,
    DKInteractionIconSlotCount,
};

typedef NS_ENUM(NSInteger, DKInteractionIconStyle) {
    DKInteractionIconStyleNative = 0,
    DKInteractionIconStyleInstagram = 1,
    DKInteractionIconStyleX = 2,
};

#ifdef __cplusplus
extern "C" {
#endif

/// 在 24 单位网格上绘制指定槽位图标。style 为 Instagram 或 X；light 为浅色页面，描边改用深色。
/// context 原点在左上、y 向下，且不要预先设置阴影。
void DKInteractionIconDraw(CGContextRef context, DKInteractionIconSlot slot, NSInteger style,
                           CGRect rect, BOOL light);

#ifdef __cplusplus
}
#endif

#endif /* DKInteractionIconDraw_h */
