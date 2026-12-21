// DKSettingsLayout.m — 设置页布局与联动关系表；图标名取自抖音 IconSvgBundle。

#import "DKSettingsLayout.h"
#import "DKKeys.h"

@implementation DKSettingsRow
- (instancetype)initWithKey:(NSString *)key icon:(NSString *)icon {
    if ((self = [super init])) { _key = [key copy]; _icon = [icon copy]; }
    return self;
}
@end

@implementation DKSettingsPage
- (instancetype)initWithTitle:(NSString *)title icon:(NSString *)icon
                   identifier:(NSString *)identifier sections:(NSArray *)sections {
    return [self initWithTitle:title icon:icon identifier:identifier note:nil sections:sections];
}

- (instancetype)initWithTitle:(NSString *)title icon:(NSString *)icon identifier:(NSString *)identifier
                         note:(NSString *)note sections:(NSArray *)sections {
    if ((self = [super init])) {
        _title = [title copy];
        _icon = [icon copy];
        _identifier = [(identifier ?: title) copy];
        _note = [note copy];
        _sections = [sections copy];
    }
    return self;
}
@end

@implementation DKSettingsLink
- (instancetype)initWithTitle:(NSString *)title icon:(NSString *)icon action:(DKSettingsLinkAction)action {
    if ((self = [super init])) { _title = [title copy]; _icon = [icon copy]; _action = action; }
    return self;
}
@end

@implementation DKSettingsBlocker
- (instancetype)initWithKey:(NSString *)key match:(DKSettingsBlockerMatch)match value:(NSInteger)value
                     reason:(NSString *)reason shownValue:(NSNumber *)shownValue {
    if ((self = [super init])) {
        _key = [key copy]; _match = match; _value = value; _reason = [reason copy]; _shownValue = shownValue;
    }
    return self;
}

- (instancetype)initWithKey:(NSString *)key match:(DKSettingsBlockerMatch)match value:(NSInteger)value
                     reason:(NSString *)reason {
    return [self initWithKey:key match:match value:value reason:reason shownValue:nil];
}
@end

@implementation DKSettingsSection
- (instancetype)initWithHeader:(NSString *)header footer:(NSString *)footer rows:(NSArray *)rows {
    if ((self = [super init])) { _header = [header copy]; _footer = [footer copy]; _rows = [rows copy]; }
    return self;
}
@end

static DKSettingsRow *DKRow(NSString *key, NSString *icon) {
    return [[DKSettingsRow alloc] initWithKey:key icon:icon];
}

static DKSettingsSection *DKSection(NSString *header, NSArray *rows) {
    return [[DKSettingsSection alloc] initWithHeader:header footer:nil rows:rows];
}

static DKSettingsSection *DKSectionWithFooter(NSString *header, NSString *footer, NSArray *rows) {
    return [[DKSettingsSection alloc] initWithHeader:header footer:footer rows:rows];
}

static DKSettingsPage *DKPage(NSString *title, NSString *icon, NSArray *sections) {
    return [[DKSettingsPage alloc] initWithTitle:title icon:icon identifier:nil sections:sections];
}

// 带顶部说明的子页；identifier 给前置关系表引用入口。
static DKSettingsPage *DKNotedPage(NSString *title, NSString *icon, NSString *identifier, NSString *note, NSArray *sections) {
    return [[DKSettingsPage alloc] initWithTitle:title icon:icon identifier:identifier note:note sections:sections];
}

static NSString *const kDKDisclaimer =
    @"免责声明\n"
    @"本项目仅供学习、研究与测试使用，严禁用于任何商业用途或违法活动。使用者应自行遵守所在地法律法规及相关平台规则，"
    @"并自行承担因使用、修改或分发本项目所产生的一切风险与责任，包括但不限于账户异常、数据丢失、设备损坏及其他直接或间接损失。"
    @"项目作者及贡献者不对上述后果承担任何责任。下载或使用本项目即表示您已阅读并同意本声明。";

static NSArray<DKSettingsSection *> *DKBuildMain(void) {
    DKSettingsPage *topBar = DKPage(@"顶栏精简", @"ic_eyeslash_outlined_20", @[
        DKSection(@"首页顶栏", @[
            DKRow(DKKeyTopBarSideBarMode, @"ic_hamburgernut_outlined_20"),
            DKRow(DKKeyBlockSideBarSwipe, @"ic_switch_outlined"),
            DKRow(DKKeyTopBarSearchMode, @"ic_videosearch_outlined_20"),
            DKRow(DKKeyTopChannels, @"ic_doublearrowup_outlined_20"),
            DKRow(DKKeyTopBarAlpha, @"ic_eyeslash_outlined_20"),
        ]),
    ]);

    DKSettingsPage *glass = [[DKSettingsPage alloc] initWithTitle:@"液态玻璃 (iOS26+)"
                                                             icon:@"ic_rectangleonrectangleup_outlined_20"
                                                       identifier:DKKeySettingsPageGlass
                                                         sections:@[
        DKSection(@"顶栏", @[
            DKRow(DKKeyTopBarGlass, @"ic_module_outlined_20"),
            DKRow(DKKeyTopBarGlassHeight, @"ic_zoomout_outlined_20"),
            DKRow(DKKeyTopBarGlassLength, @"ic_zoomoutrectangle_outlined"),
        ]),
        DKSection(@"底栏", @[
            DKRow(DKKeyGlassTabBar, @"ic_module_outlined_20"),
            DKRow(DKKeyGlassTabBarCapsuleHeight, @"ic_zoomout_outlined_20"),
            DKRow(DKKeyGlassTabBarCapsuleLength, @"ic_zoomoutrectangle_outlined"),
            DKRow(DKKeyGlassTabBarPlusSize, @"ic_camera_outlined"),
            DKRow(DKKeyGlassTabBarCollapse, @"ic_squaresplit_outlined_20"),
            DKRow(DKKeyGlassTabBarCollapseHideDot, @"ic_bellslash_outlined"),
            DKRow(DKKeyGlassTabBarPadPosition, @"ic_squaresplit_outlined_20"),
        ]),
        DKSection(@"评论区", @[
            DKRow(DKKeyCommentGlass, @"ic_comment_outlined_20"),
        ]),
        DKSection(@"分享面板", @[
            DKRow(DKKeySharePanelGlass, @"ic_share_outlined"),
        ]),
        DKSection(@"聊天页", @[
            DKRow(DKKeyChatInputGlass, @"ic_msg_outlined_20"),
            DKNotedPage(@"聊天页顶栏自定义", @"ic_rectangleportraitmagic_outlined_20", DKKeyChatTopCustomPage,
                        @"调整聊天页顶栏的模糊效果与头像信息排列，需先开启「聊天页液态玻璃」。", @[
                DKSection(@"模糊", @[
                    DKRow(DKKeyChatTopBlur, @"ic_rectangleportraitwater_outlined_20"),
                ]),
                DKSection(@"头像与信息", @[
                    DKRow(DKKeyChatTopCenter, @"ic_personcircle_outlined"),
                    DKRow(DKKeyChatTopStreakPosition, @"ic_fire_outlined_20"),
                    DKRow(DKKeyChatTopOnlinePosition, @"ic_user_outlined_20"),
                ]),
            ]),
        ]),
        DKSection(@"图文详情页", @[
            DKRow(DKKeyNoteDetailGlass, @"ic_image_outlined_20"),
        ]),
        DKSection(@"听抖音", @[
            DKRow(DKKeyListenFeedGlass, @"ic_playbackquaver_outlined"),
        ]),
        DKSection(@"长按菜单", @[
            DKRow(DKKeyFeedMenuGlass, @"ic_squaresplit_outlined_20"),
        ]),
        DKSection(@"应用内通知", @[
            DKRow(DKKeyInnerNotiGlass, @"ic_msg_outlined_20"),
            DKRow(DKKeyInnerNotiCorner, @"ic_circletop_outlined"),
            DKRow(DKKeyTipsGlass, @"ic_msg_outlined_20"),
            DKRow(DKKeyMediaSaveGlass, @"ic_boxarrowdown_outlined"),
        ]),
    ]];

    DKSettingsPage *enhance = DKPage(@"功能增强", @"ic_squaresplit_outlined_20", @[
        DKSection(@"视频", @[
            DKRow(DKKeyVideoFullscreen, @"ic_fullscreen_outlined_16"),
            DKRow(DKKeyDetailHideBottomBar, @"ic_xmark_outlined_20"),
            DKRow(DKKeyInteractionCountKM, @"ic_text_outlined_20"),
            DKPage(@"发布时间与地区", @"ic_clock_outlined_20", @[
                DKSection(@"显示内容", @[
                    DKRow(DKKeyPublishTimeEnabled, @"ic_clock_outlined_20"),
                    DKRow(DKKeyPublishLocationEnabled, @"ic_location_outlined_20"),
                ]),
                DKSectionWithFooter(@"主页作品", @"主页三列封面在点赞上方显示时间与地区；双列卡片把时间与地区并成两行，与点赞数同一行。", @[
                    DKRow(DKKeyProfilePublishTime, @"ic_clock_outlined_20"),
                    DKRow(DKKeyProfilePublishLocation, @"ic_location_outlined_20"),
                ]),
                DKSection(@"文字颜色", @[
                    DKNotedPage(@"文字颜色", @"ic_magic_outlined_20", DKKeyPublishTextColors,
                                @"时间文字与地区文字使用独立的颜色配置。仅在「显示具体发布时间」或「显示发布地区」任一项开启时可用；颜色功能默认关闭。", @[
                        DKSection(@"时间文字", @[
                            DKRow(DKKeyPublishTimeColorEnabled, @"ic_text_outlined_20"),
                            DKRow(DKKeyPublishTimeColorMode, @"ic_magic_outlined_20"),
                        ]),
                        DKSection(@"时间固定颜色", @[
                            DKRow(DKKeyPublishTimeFixedColor, @"ic_pensketch_outlined_20"),
                            DKRow(DKKeyPublishTimeHexColor, @"ic_text_outlined_20"),
                        ]),
                        DKSection(@"时间自定义渐变", @[
                            DKRow(DKKeyPublishTimeGradientColors, @"ic_pluscircle_outlined_20"),
                        ]),
                        DKSection(@"地区文字", @[
                            DKRow(DKKeyPublishLocationColorEnabled, @"ic_location_outlined_20"),
                            DKRow(DKKeyPublishLocationColorMode, @"ic_magic_outlined_20"),
                        ]),
                        DKSection(@"地区固定颜色", @[
                            DKRow(DKKeyPublishLocationFixedColor, @"ic_pensketch_outlined_20"),
                            DKRow(DKKeyPublishLocationHexColor, @"ic_text_outlined_20"),
                        ]),
                        DKSectionWithFooter(@"地区自定义渐变", @"时间文字与地区文字分别保存颜色配置，互不覆盖。置灰的设置保留存值，切回对应模式后继续使用。随机颜色按作品生成，不是逐帧动画。", @[
                            DKRow(DKKeyPublishLocationGradientColors, @"ic_pluscircle_outlined_20"),
                        ]),
                    ]),
                ]),
                DKSectionWithFooter(@"国外地区解析", @"国外地区解析使用 GeoNames 地名服务：先注册免费账号，再在账户管理页面启用 Free Web Services，然后在「国外解析账号」中填写用户名，无需提供密码。", @[
                    DKRow(DKKeyGeoNamesUsername, @"ic_user_outlined_20"),
                    DKRow(DKKeyGeoNamesRegister, @"ic_userplus_outlined_20"),
                    DKRow(DKKeyGeoNamesWebServices, @"ic_switch_outlined"),
                ]),
            ]),
        ]),
        DKSection(@"播放", @[
            DKRow(DKKeyAutoPlay, @"ic_circlearrowpathplay_outlined_20"),
            DKRow(DKKeyAutoPlayLiveIdle, @"ic_livephoto_outlined_20"),
        ]),
        DKSection(@"评论区", @[
            DKRow(DKKeyCommentReplyBottomBarMode, @"ic_comment_outlined_20"),
            DKRow(DKKeyCommentCopyWithoutName, @"ic_text_outlined_20"),
        ]),
    ]);

    DKSettingsPage *media = DKPage(@"媒体保存", @"ic_boxarrowdown_outlined", @[
        DKSection(@"作品长按面板", @[
            DKRow(DKKeyMediaSaveVideo, @"ic_video_outlined_20"),
            DKRow(DKKeyMediaSaveCurrentImage, @"ic_image_outlined_20"),
            DKRow(DKKeyMediaSaveAllImages, @"ic_playsquarestack_outlined_20"),
            DKRow(DKKeyMediaSaveCover, @"ic_image_outlined"),
            DKRow(DKKeyMediaSaveMusic, @"ic_quaver_outlined_20"),
        ]),
        DKSection(@"评论区", @[
            DKRow(DKKeyMediaSaveComment, @"ic_comment_outlined_20"),
            DKRow(DKKeyMediaSaveCommentSticker, @"ic_emoji_outlined_20"),
            DKRow(DKKeyCommentImageNoWatermark, @"ic_removeimage_outlined_20"),
            DKRow(DKKeyCommentLivePhotoNoWatermark, @"ic_livephoto_outlined_20"),
        ]),
        DKSection(@"私信与表情面板", @[
            DKRow(DKKeyMediaSaveChatSticker, @"ic_msg_outlined_20"),
        ]),
        DKSection(@"反馈", @[
            DKRow(DKKeyMediaSaveHaptic, @"ic_bell_outlined_20"),
        ]),
    ]);

    DKSettingsPage *appearance = DKPage(@"外观定制", @"ic_magic_outlined_20", @[
        DKSection(@"底栏图标", @[
            DKRow(DKKeyBottomBar, @"ic_module_outlined_20"),
            DKRow(DKKeyTabBarStyle, @"ic_module_outlined_20"),
            DKRow(DKKeyPlusStyle, @"ic_cameralogo_outlined_20"),
            DKRow(DKKeyPlusIcon, @"ic_pensketch_outlined_20"),
            DKPage(@"修改底栏文字", @"ic_text_outlined_20", @[
                DKSectionWithFooter(@"底栏文字", @"留空为抖音默认文字，最多 6 个汉字。", @[
                    DKRow(DKKeyTabTitleHome, @"ic_text_outlined_20"),
                    DKRow(DKKeyTabTitleFriends, @"ic_text_outlined_20"),
                    DKRow(DKKeyTabTitleMall, @"ic_text_outlined_20"),
                    DKRow(DKKeyTabTitleNotification, @"ic_text_outlined_20"),
                    DKRow(DKKeyTabTitleProfile, @"ic_text_outlined_20"),
                ]),
            ]),
        ]),
        DKSection(@"互动按钮", @[
            DKRow(DKKeyInteractionIconStyle, @"ic_heart_outlined_20"),
        ]),
    ]);

    DKSettingsPage *tools = DKPage(@"插件工具", @"ic_gearsimplify_outlined_20", @[
        DKSection(@"快捷入口", @[
            DKRow(DKKeyProfileSettingsEntry, @"ic_gearsimplify_outlined_20"),
            DKRow(DKKeyProfileSettingsEntryPosition, @"ic_location_outlined_20"),
            DKRow(DKKeyProfileSettingsEntryName, @"ic_text_outlined_20"),
        ]),
        DKSection(@"高级", @[
            DKRow(DKKeyAdjustRangeExtended, @"ic_fullscreen_outlined_16"),
        ]),
    ]);

    DKSettingsPage *backup = DKPage(@"备份工具", @"ic_memorycard_outlined_20", @[
        DKSectionWithFooter(@"备份与恢复",
            @"备份所有设置和自定义拍摄图标。卸载抖音后插件设置会一起清空，请把备份存到「文件」App 或其他设备。", @[
            DKRow(DKKeyBackupExport, @"ic_phonearrowup_outlined_20"),
            DKRow(DKKeyBackupRestore, @"ic_circlearrowin_outlined_20"),
            DKRow(DKKeyBackupUndo, @"ic_arrowcircleleft_outlined_16"),
        ]),
        DKSectionWithFooter(@"重置", @"所有设置回到默认；重置前会自动快照，可以撤销。", @[
            DKRow(DKKeyBackupReset, @"ic_trash_outlined_20"),
        ]),
    ]);

    DKSettingsLink *author = [[DKSettingsLink alloc] initWithTitle:@"作者信息"
                                                               icon:@"ic_personcircleclean_outlined_20"
                                                             action:DKSettingsLinkAuthor];

    return @[
        DKSection(@"功能", @[ topBar, glass, appearance, enhance, media ]),
        [[DKSettingsSection alloc] initWithHeader:@"DYKiller" footer:kDKDisclaimer
                                             rows:@[ tools, backup, author ]],
    ];
}

NSArray<DKSettingsSection *> *DKSettingsLayoutMain(void) {
    static NSArray<DKSettingsSection *> *main;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ main = DKBuildMain(); });
    return main;
}

@interface DKSettingsLayoutEntry : NSObject
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *pageTitle;
@property (nonatomic, copy) NSString *icon;
@end

@implementation DKSettingsLayoutEntry
@end

static void DKCollectEntries(NSArray<DKSettingsSection *> *sections, NSString *pageTitle,
                             NSMutableArray<DKSettingsLayoutEntry *> *entries) {
    for (DKSettingsSection *section in sections) {
        for (id row in section.rows) {
            if ([row isKindOfClass:DKSettingsRow.class]) {
                DKSettingsLayoutEntry *entry = [[DKSettingsLayoutEntry alloc] init];
                entry.key = ((DKSettingsRow *)row).key;
                entry.pageTitle = pageTitle;
                entry.icon = ((DKSettingsRow *)row).icon;
                [entries addObject:entry];
            } else if ([row isKindOfClass:DKSettingsPage.class]) {
                DKCollectEntries(((DKSettingsPage *)row).sections, ((DKSettingsPage *)row).title, entries);
            }
        }
    }
}

static NSArray<DKSettingsLayoutEntry *> *DKLayoutEntries(void) {
    static NSArray<DKSettingsLayoutEntry *> *entries;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableArray<DKSettingsLayoutEntry *> *list = [NSMutableArray array];
        DKCollectEntries(DKSettingsLayoutMain(), @"DYKiller", list);
        entries = [list copy];
    });
    return entries;
}

static DKSettingsLayoutEntry *DKLayoutEntry(NSString *key) {
    static NSDictionary<NSString *, DKSettingsLayoutEntry *> *byKey;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableDictionary *map = [NSMutableDictionary dictionary];
        for (DKSettingsLayoutEntry *entry in DKLayoutEntries()) {
            if (!map[entry.key]) map[entry.key] = entry;
        }
        byKey = [map copy];
    });
    return key ? byKey[key] : nil;
}

NSArray<NSString *> *DKSettingsLayoutOrderedKeys(void) {
    return [DKLayoutEntries() valueForKey:@"key"];
}

NSSet<NSString *> *DKSettingsLayoutKeys(void) {
    static NSSet<NSString *> *keys;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ keys = [NSSet setWithArray:DKSettingsLayoutOrderedKeys()]; });
    return keys;
}

NSString *DKSettingsLayoutPageTitle(NSString *key) {
    return DKLayoutEntry(key).pageTitle;
}

NSString *DKSettingsLayoutIcon(NSString *key) {
    return DKLayoutEntry(key).icon;
}

NSArray<NSString *> *DKSettingsLayoutRequires(NSString *key) {
    static NSDictionary<NSString *, NSArray<NSString *> *> *requires;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        requires = @{
            DKKeyTopBarGlassHeight:      @[ DKKeyTopBarGlass ],
            DKKeyTopBarGlassLength:      @[ DKKeyTopBarGlass ],
            DKKeyGlassTabBarPadPosition: @[ DKKeyGlassTabBar ],
            DKKeyGlassTabBarCapsuleHeight: @[ DKKeyGlassTabBar ],
            DKKeyGlassTabBarCapsuleLength: @[ DKKeyGlassTabBar ],
            DKKeyGlassTabBarPlusSize:    @[ DKKeyGlassTabBar ],
            DKKeyGlassTabBarCollapse:    @[ DKKeyGlassTabBar ],
            DKKeyGlassTabBarCollapseHideDot: @[ DKKeyGlassTabBarCollapse ],
            DKKeyInnerNotiCorner:        @[ DKKeyInnerNotiGlass ],
            DKKeyChatTopCustomPage:      @[ DKKeyChatInputGlass ],
            DKKeyChatTopBlur:            @[ DKKeyChatInputGlass ],
            DKKeyChatTopCenter:          @[ DKKeyChatInputGlass ],
            DKKeyChatTopStreakPosition:  @[ DKKeyChatTopCenter ],
            DKKeyChatTopOnlinePosition:  @[ DKKeyChatTopCenter ],
            DKKeyProfileSettingsEntryPosition: @[ DKKeyProfileSettingsEntry ],
            DKKeyProfileSettingsEntryName: @[ DKKeyProfileSettingsEntry ],
            DKKeyAutoPlayLiveIdle: @[ DKKeyAutoPlay ],
            DKKeyPublishTimeColorMode: @[ DKKeyPublishTimeColorEnabled ],
            DKKeyPublishTimeFixedColor: @[ DKKeyPublishTimeColorEnabled ],
            DKKeyPublishTimeHexColor: @[ DKKeyPublishTimeColorEnabled ],
            DKKeyPublishTimeGradientColors: @[ DKKeyPublishTimeColorEnabled ],
            DKKeyPublishLocationColorMode: @[ DKKeyPublishLocationColorEnabled ],
            DKKeyPublishLocationFixedColor: @[ DKKeyPublishLocationColorEnabled ],
            DKKeyPublishLocationHexColor: @[ DKKeyPublishLocationColorEnabled ],
            DKKeyPublishLocationGradientColors: @[ DKKeyPublishLocationColorEnabled ],
        };
    });
    return (key ? requires[key] : nil) ?: @[];
}

NSArray<NSString *> *DKSettingsLayoutRequiresAny(NSString *key) {
    static NSDictionary<NSString *, NSArray<NSString *> *> *requires;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        requires = @{
            DKKeyPublishTextColors: @[ DKKeyPublishTimeEnabled, DKKeyPublishLocationEnabled ],
            DKKeyGeoNamesUsername: @[ DKKeyPublishLocationEnabled, DKKeyProfilePublishLocation ],
        };
    });
    return (key ? requires[key] : nil) ?: @[];
}

static DKSettingsBlocker *DKBlockOn(NSString *key, NSString *reason) {
    return [[DKSettingsBlocker alloc] initWithKey:key match:DKSettingsBlockerWhenOn value:0 reason:reason];
}

static DKSettingsBlocker *DKBlockEqual(NSString *key, NSInteger value, NSString *reason) {
    return [[DKSettingsBlocker alloc] initWithKey:key match:DKSettingsBlockerWhenEqual value:value reason:reason];
}

static DKSettingsBlocker *DKBlockNotEqual(NSString *key, NSInteger value, NSString *reason) {
    return [[DKSettingsBlocker alloc] initWithKey:key match:DKSettingsBlockerWhenNotEqual value:value reason:reason];
}

// 底栏文字：「单图标」不显示文字；该项被「移除底栏项目」移除时也无处显示。
static NSArray<DKSettingsBlocker *> *DKTitleBlockers(NSString *removalKey) {
    NSMutableArray<DKSettingsBlocker *> *list = [NSMutableArray arrayWithObject:
        DKBlockEqual(DKKeyTabBarStyle, 1, @"「单图标」样式不显示文字")];
    if (removalKey) [list addObject:DKBlockOn(removalKey, @"该项已在「移除底栏项目」中移除")];
    return list;
}

NSArray<DKSettingsBlocker *> *DKSettingsLayoutBlockers(NSString *key) {
    static NSDictionary<NSString *, NSArray<DKSettingsBlocker *> *> *blockers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *removedPlus = @"拍摄按钮已在「移除底栏项目」中移除";
        blockers = @{
            DKKeyPublishTimeFixedColor: @[ DKBlockNotEqual(DKKeyPublishTimeColorMode, 0, @"当前颜色模式不是「固定颜色」") ],
            DKKeyPublishTimeHexColor: @[ DKBlockNotEqual(DKKeyPublishTimeColorMode, 0, @"当前颜色模式不是「固定颜色」") ],
            DKKeyPublishTimeGradientColors: @[ DKBlockNotEqual(DKKeyPublishTimeColorMode, 4, @"当前颜色模式不是「自定义渐变」") ],
            DKKeyPublishLocationFixedColor: @[ DKBlockNotEqual(DKKeyPublishLocationColorMode, 0, @"当前颜色模式不是「固定颜色」") ],
            DKKeyPublishLocationHexColor: @[ DKBlockNotEqual(DKKeyPublishLocationColorMode, 0, @"当前颜色模式不是「固定颜色」") ],
            DKKeyPublishLocationGradientColors: @[ DKBlockNotEqual(DKKeyPublishLocationColorMode, 4, @"当前颜色模式不是「自定义渐变」") ],
            DKKeyPlusStyle: @[ DKBlockOn(DKKeyHidePlusButton, removedPlus) ],
            DKKeyPlusIcon: @[ DKBlockNotEqual(DKKeyPlusStyle, 3, @"需先在「拍摄按钮」中选择「自定义图片」"),
                              DKBlockOn(DKKeyHidePlusButton, removedPlus) ],
            DKKeyGlassTabBarPlusSize: @[ DKBlockOn(DKKeyHidePlusButton, removedPlus) ],
            DKKeyTabTitleHome: DKTitleBlockers(nil),
            DKKeyTabTitleFriends: DKTitleBlockers([DKKeyBottomBarHidePrefix stringByAppendingString:@"homepage_familiar"]),
            DKKeyTabTitleMall: DKTitleBlockers([DKKeyBottomBarHidePrefix stringByAppendingString:@"homepage_mall"]),
            DKKeyTabTitleNotification: DKTitleBlockers([DKKeyBottomBarHidePrefix stringByAppendingString:@"homepage_notification"]),
            DKKeyTabTitleProfile: DKTitleBlockers([DKKeyBottomBarHidePrefix stringByAppendingString:@"homepage_profile"]),
        };
    });
    return (key ? blockers[key] : nil) ?: @[];
}
