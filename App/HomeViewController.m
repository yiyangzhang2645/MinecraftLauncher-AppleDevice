#import "HomeViewController.h"
#import "BedrockLauncher.h"
#import "AccountService.h"
#import "NewsFeedService.h"
#import "NewsItem.h"
#import "ProductCatalogService.h"
#import "SettingsViewController.h"

static NSString * const kOfficialNewsWebPage = @"https://www.minecraft.net/en-us/news";
static NSString * const kRegistryFileName = @"launcher-profiles.json";

typedef NS_ENUM(NSInteger, NavKind) {
    NavKindHome = 0,
    NavKindJava,
    NavKindBedrock,
    NavKindDungeons,
    NavKindLegends,
    NavKindNews,
    NavKindSettings,
};

@interface HomeViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *sidebar;
@property (nonatomic, strong) UIScrollView *mainScroll;
@property (nonatomic, strong) UIView *bannerPlaceholder;
@property (nonatomic, strong) UILabel *versionLabel;
@property (nonatomic, strong) UILabel *accountLabel;
@property (nonatomic, strong) UIButton *playButton;
@property (nonatomic, copy) NSArray<NSDictionary *> *navItems;
@property (nonatomic, copy) NSArray<NSDictionary *> *visibleNavItems;
@property (nonatomic, assign) NavKind selectedKind;
@property (nonatomic, copy) NSArray<NewsItem *> *newsItems;
@property (nonatomic, strong) NSMutableDictionary *profileRegistry;
@end

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Minecraft Launcher";
    self.view.backgroundColor = [UIColor colorWithRed:0.075 green:0.082 blue:0.105 alpha:1.0];

    self.navItems = @[
        @{ @"title": @"Home", @"kind": @(NavKindHome), @"productKey": @"" },
        @{ @"title": @"Java Edition", @"kind": @(NavKindJava), @"productKey": @"java" },
        @{ @"title": @"Windows / 基岩版", @"kind": @(NavKindBedrock), @"productKey": @"bedrock" },
        @{ @"title": @"Dungeons", @"kind": @(NavKindDungeons), @"productKey": @"dungeons" },
        @{ @"title": @"Legends", @"kind": @(NavKindLegends), @"productKey": @"legends" },
        @{ @"title": @"新闻", @"kind": @(NavKindNews), @"productKey": @"" },
        @{ @"title": @"设置", @"kind": @(NavKindSettings), @"productKey": @"" },
    ];

    NSArray<NSString *> *visibleProducts = [ProductCatalogService visibleProductKeys];
    NSMutableArray<NSDictionary *> *visible = [NSMutableArray array];
    for (NSDictionary *item in self.navItems) {
        NavKind kind = [item[@"kind"] integerValue];
        if (kind == NavKindBedrock) {
            if ([BedrockLauncher isBedrockInstalled]) {
                [visible addObject:item];
            }
            continue;
        }
        BOOL alwaysVisible = (kind == NavKindHome || kind == NavKindNews || kind == NavKindSettings);
        if (alwaysVisible || [visibleProducts containsObject:item[@"productKey"]]) {
            [visible addObject:item];
        }
    }
    self.visibleNavItems = [visible copy];
    self.selectedKind = NavKindHome;

    [self setupNavigationBar];
    [self setupSidebar];
    [self setupMainContent];
    [self loadProfileRegistry];
    [self refreshNews];
}

- (void)setupNavigationBar {
    UIBarButtonItem *accountButton =
        [[UIBarButtonItem alloc] initWithTitle:@"账号"
                                          style:UIBarButtonItemStylePlain
                                         target:self
                                         action:@selector(openAccountPage)];
    self.navigationItem.rightBarButtonItem = accountButton;
}

- (void)setupSidebar {
    self.sidebar = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.sidebar.translatesAutoresizingMaskIntoConstraints = NO;
    self.sidebar.dataSource = self;
    self.sidebar.delegate = self;
    self.sidebar.backgroundColor = [UIColor colorWithRed:0.055 green:0.060 blue:0.078 alpha:1.0];
    self.sidebar.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.sidebar.rowHeight = 44.0;
    [self.view addSubview:self.sidebar];

    UILabel *accountHeader = [[UILabel alloc] init];
    accountHeader.text = @"未登录";
    accountHeader.textColor = [UIColor colorWithRed:0.78 green:0.80 blue:0.86 alpha:1.0];
    accountHeader.font = [UIFont systemFontOfSize:13.0];
    accountHeader.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:accountHeader];
    self.accountLabel = accountHeader;

    [NSLayoutConstraint activateConstraints:@[
        [self.sidebar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.sidebar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.sidebar.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.sidebar.widthAnchor constraintEqualToConstant:200.0],
        [accountHeader.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:12.0],
        [accountHeader.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16.0],
    ]];
}

- (void)setupMainContent {
    self.mainScroll = [[UIScrollView alloc] init];
    self.mainScroll.translatesAutoresizingMaskIntoConstraints = NO;
    self.mainScroll.backgroundColor = UIColor.clearColor;
    [self.view addSubview:self.mainScroll];

    UIStackView *contentStack = [[UIStackView alloc] init];
    contentStack.axis = UILayoutConstraintAxisVertical;
    contentStack.spacing = 16.0;
    contentStack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.mainScroll addSubview:contentStack];

    UISegmentedControl *tabs = [[UISegmentedControl alloc] initWithItems:@[
        @"开始游戏", @"配置", @"Realms", @"皮肤", @"更新说明"
    ]];
    tabs.selectedSegmentIndex = 0;
    tabs.backgroundColor = [UIColor colorWithRed:0.12 green:0.135 blue:0.17 alpha:1.0];
    [contentStack addArrangedSubview:tabs];

    self.bannerPlaceholder = [[UIView alloc] init];
    self.bannerPlaceholder.backgroundColor = [UIColor colorWithRed:0.13 green:0.145 blue:0.18 alpha:1.0];
    self.bannerPlaceholder.layer.cornerRadius = 12.0;
    self.bannerPlaceholder.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *bannerHint = [[UILabel alloc] init];
    bannerHint.text = @"横幅占位区（官方插画与封面不打包进外壳）";
    bannerHint.textColor = [UIColor colorWithRed:0.62 green:0.65 blue:0.72 alpha:1.0];
    bannerHint.font = [UIFont systemFontOfSize:14.0];
    bannerHint.textAlignment = NSTextAlignmentCenter;
    bannerHint.translatesAutoresizingMaskIntoConstraints = NO;
    [self.bannerPlaceholder addSubview:bannerHint];
    [contentStack addArrangedSubview:self.bannerPlaceholder];

    UIView *bottomRow = [[UIView alloc] init];
    bottomRow.translatesAutoresizingMaskIntoConstraints = NO;
    [contentStack addArrangedSubview:bottomRow];

    self.versionLabel = [[UILabel alloc] init];
    self.versionLabel.text = @"最新版本 · 未选择版本";
    self.versionLabel.textColor = [UIColor whiteColor];
    self.versionLabel.font = [UIFont systemFontOfSize:15.0];
    self.versionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [bottomRow addSubview:self.versionLabel];

    self.playButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.playButton setTitle:@"开始游戏" forState:UIControlStateNormal];
    [self.playButton setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.playButton.titleLabel.font = [UIFont systemFontOfSize:17.0 weight:UIFontWeightSemibold];
    self.playButton.backgroundColor = [UIColor colorWithRed:0.18 green:0.62 blue:0.31 alpha:1.0];
    self.playButton.layer.cornerRadius = 10.0;
    self.playButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.playButton addTarget:self action:@selector(handlePlay) forControlEvents:UIControlEventTouchUpInside];
    [bottomRow addSubview:self.playButton];

    [NSLayoutConstraint activateConstraints:@[
        [self.bannerPlaceholder.heightAnchor constraintEqualToConstant:220.0],
        [bannerHint.centerXAnchor constraintEqualToAnchor:self.bannerPlaceholder.centerXAnchor],
        [bannerHint.centerYAnchor constraintEqualToAnchor:self.bannerPlaceholder.centerYAnchor],
        [self.versionLabel.leadingAnchor constraintEqualToAnchor:bottomRow.leadingAnchor constant:8.0],
        [self.versionLabel.centerYAnchor constraintEqualToAnchor:bottomRow.centerYAnchor],
        [self.playButton.centerXAnchor constraintEqualToAnchor:bottomRow.centerXAnchor],
        [self.playButton.centerYAnchor constraintEqualToAnchor:bottomRow.centerYAnchor],
        [self.playButton.widthAnchor constraintEqualToConstant:180.0],
        [self.playButton.heightAnchor constraintEqualToConstant:48.0],
        [self.mainScroll.leadingAnchor constraintEqualToAnchor:self.sidebar.trailingAnchor],
        [self.mainScroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.mainScroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.mainScroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [contentStack.topAnchor constraintEqualToAnchor:self.mainScroll.contentLayoutGuide.topAnchor constant:16.0],
        [contentStack.leadingAnchor constraintEqualToAnchor:self.mainScroll.contentLayoutGuide.leadingAnchor constant:16.0],
        [contentStack.trailingAnchor constraintEqualToAnchor:self.mainScroll.contentLayoutGuide.trailingAnchor constant:-16.0],
        [contentStack.bottomAnchor constraintEqualToAnchor:self.mainScroll.contentLayoutGuide.bottomAnchor constant:-16.0],
        [contentStack.widthAnchor constraintEqualToAnchor:self.mainScroll.frameLayoutGuide.widthAnchor],
    ]];
}

- (void)loadProfileRegistry {
    self.profileRegistry = [NSMutableDictionary dictionary];
    NSURL *docsDir = [[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory
                                                             inDomains:NSUserDomainMask].firstObject;
    NSURL *registryURL = [docsDir URLByAppendingPathComponent:kRegistryFileName];
    NSData *data = [NSData dataWithContentsOfURL:registryURL];
    if (data) {
        NSDictionary *saved = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if ([saved isKindOfClass:[NSDictionary class]]) {
            [self.profileRegistry addEntriesFromDictionary:saved];
        }
    }
}

- (void)refreshNews {
    [NewsFeedService loadOfficialNewsWithCompletion:^(NSArray<NewsItem *> *items) {
        self.newsItems = items ?: @[];
    }];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.visibleNavItems.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                   reuseIdentifier:@"NavCell"];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary *item = self.visibleNavItems[indexPath.row];
    cell.textLabel.text = item[@"title"];
    cell.textLabel.textColor = [UIColor colorWithRed:0.86 green:0.88 blue:0.93 alpha:1.0];
    cell.textLabel.font = [UIFont systemFontOfSize:15.0];
    NavKind kind = [item[@"kind"] integerValue];
    cell.accessoryType = (kind == self.selectedKind) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *item = self.visibleNavItems[indexPath.row];
    NavKind kind = [item[@"kind"] integerValue];
    self.selectedKind = kind;
    [tableView reloadData];

    switch (kind) {
        case NavKindJava:
            [self showJavaPreflight];
            break;
        case NavKindBedrock:
            if ([BedrockLauncher isBedrockInstalled]) {
                [BedrockLauncher openBedrockFromViewController:self];
            }
            break;
        case NavKindDungeons:
        case NavKindLegends:
            [self showPlaceholderTitle:item[@"title"]];
            break;
        case NavKindNews: {
            NSURL *url = [NSURL URLWithString:kOfficialNewsWebPage];
            if (url) {
                [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
            }
            break;
        }
        case NavKindSettings: {
            SettingsViewController *settings = [[SettingsViewController alloc] init];
            UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settings];
            [self presentViewController:nav animated:YES completion:nil];
            break;
        }
        case NavKindHome:
        default:
            break;
    }
}

- (void)handlePlay {
    switch (self.selectedKind) {
        case NavKindJava:
            [self showJavaPreflight];
            break;
        case NavKindBedrock:
            if ([BedrockLauncher isBedrockInstalled]) {
                [BedrockLauncher openBedrockFromViewController:self];
            }
            break;
        case NavKindDungeons:
        case NavKindLegends:
            [self showPlaceholderTitle:self.navItems[[self indexOfKind:self.selectedKind]][@"title"]];
            break;
        case NavKindNews:
        case NavKindSettings:
        case NavKindHome:
        default:
            break;
    }
}

- (NSUInteger)indexOfKind:(NavKind)kind {
    for (NSUInteger i = 0; i < self.navItems.count; i++) {
        if ([self.navItems[i][@"kind"] integerValue] == kind) { return i; }
    }
    return 0;
}

- (void)openAccountPage {
    [AccountService openOfficialAccountPageFromViewController:self];
}

- (void)showJavaPreflight {
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"Java 版启动说明"
                                            message:@"本应用是独立启动器外壳：不内置 Java 运行时，也不内置 Minecraft Java 游戏引擎。"
                                     preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)showPlaceholderTitle:(NSString *)title {
    NSString *message = [NSString stringWithFormat:@"%@ 无 iPad 官方入口；本外壳仅提供占位与外链，不提供可运行的游戏本体。", title];
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:title message:message
                                 preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
