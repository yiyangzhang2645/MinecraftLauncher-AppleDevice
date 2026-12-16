#import "SettingsViewController.h"
#import "LocalizationProvider.h"

typedef NS_ENUM(NSInteger, SettingsRow) {
    SettingsRowLanguage = 0,
    SettingsRowBoundary,
    SettingsRowAbout,
    SettingsRowOfficialLinks,
};

@interface SettingsViewController () <UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [LocalizationProvider localizedStringForKey:@"settings.title"];
    self.view.backgroundColor = [UIColor colorWithRed:0.043 green:0.063 blue:0.125 alpha:1.0];
    self.navigationItem.leftBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                      target:self
                                                      action:@selector(dismissSettings)];
    [self setupTableView];
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds
                                                  style:UITableViewStyleInsetGrouped];
    self.tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.view addSubview:self.tableView];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 4;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1
                                                   reuseIdentifier:@"SettingsCell"];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.detailTextLabel.textColor = [UIColor colorWithRed:0.72 green:0.76 blue:0.86 alpha:1.0];

    switch (indexPath.row) {
        case SettingsRowLanguage: {
            cell.textLabel.text = @"语言";
            NSString *currentCode = [LocalizationProvider currentLanguageCode];
            cell.detailTextLabel.text = [LocalizationProvider displayNameForCode:currentCode];
            break;
        }
        case SettingsRowBoundary:
            cell.textLabel.text = @"能力边界";
            cell.detailTextLabel.text = @"外壳不内置游戏本体、运行时与凭据";
            break;
        case SettingsRowAbout:
            cell.textLabel.text = @"关于";
            cell.detailTextLabel.text = @"独立自研启动器外壳 v1.0.0";
            break;
        case SettingsRowOfficialLinks:
            cell.textLabel.text = @"官方链接";
            cell.detailTextLabel.text = @"minecraft.net 官方网页";
            break;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row == SettingsRowLanguage) {
        [self showLanguagePicker];
    }
}

- (void)showLanguagePicker {
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"语言"
                                            message:nil
                                     preferredStyle:UIAlertControllerStyleActionSheet];

    for (NSDictionary *language in [LocalizationProvider availableLanguages]) {
        NSString *code = language[@"code"];
        NSString *displayName = language[@"displayName"];
        [alert addAction:[UIAlertAction actionWithTitle:displayName
                                                  style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction *_Nonnull action) {
            [LocalizationProvider setLanguageCode:code];
            [self.tableView reloadData];
        }]];
    }

    [alert addAction:[UIAlertAction actionWithTitle:@"取消"
                                              style:UIAlertActionStyleCancel
                                            handler:nil]];

    UIPopoverPresentationController *popover = alert.popoverPresentationController;
    if (popover) {
        popover.sourceView = self.view;
        popover.sourceRect = self.view.bounds;
    }
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)dismissSettings {
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end
