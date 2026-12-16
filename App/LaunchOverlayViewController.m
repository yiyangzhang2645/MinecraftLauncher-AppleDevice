#import "LaunchOverlayViewController.h"
#import "UpdateCheckService.h"
#import <math.h>
#import <QuartzCore/QuartzCore.h>

@interface LaunchOverlayViewController ()
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) CAShapeLayer *spinnerLayer;
@end

@implementation LaunchOverlayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;

    // Central abstract placeholder: a rounded outline on a plain dark disc.
    // This area stands in for a character image; no image asset is used.
    UIView *disc = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 180, 180)];
    disc.center = CGPointMake(self.view.bounds.size.width / 2.0,
                              self.view.bounds.size.height / 2.0 - 20.0);
    disc.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin |
                            UIViewAutoresizingFlexibleRightMargin |
                            UIViewAutoresizingFlexibleTopMargin |
                            UIViewAutoresizingFlexibleBottomMargin;
    disc.layer.cornerRadius = 90.0;
    disc.backgroundColor = [UIColor colorWithRed:0.08 green:0.09 blue:0.14 alpha:1.0];
    [self.view addSubview:disc];

    UIBezierPath *outlinePath = [UIBezierPath bezierPathWithRoundedRect:disc.bounds
                                                         cornerRadius:90.0];
    CAShapeLayer *outline = [CAShapeLayer layer];
    outline.path = outlinePath.CGPath;
    outline.strokeColor = [UIColor colorWithRed:0.72 green:0.76 blue:0.86 alpha:1.0].CGColor;
    outline.lineWidth = 2.0;
    outline.fillColor = UIColor.clearColor.CGColor;
    [disc.layer addSublayer:outline];

    // Bottom-right status label.
    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.textColor = UIColor.whiteColor;
    self.statusLabel.font = [UIFont systemFontOfSize:15.0];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.statusLabel];

    // Custom spinner: arc shape + continuous rotation animation, drawn in code.
    self.spinnerLayer = [CAShapeLayer layer];
    CGFloat radius = 12.0;
    UIBezierPath *arc = [UIBezierPath bezierPathWithArcCenter:CGPointZero
                                                      radius:radius
                                                  startAngle:0.0
                                                    endAngle:M_PI * 1.5
                                                   clockwise:YES];
    self.spinnerLayer.path = arc.CGPath;
    self.spinnerLayer.strokeColor = UIColor.whiteColor.CGColor;
    self.spinnerLayer.lineWidth = 3.0;
    self.spinnerLayer.fillColor = UIColor.clearColor.CGColor;
    self.spinnerLayer.bounds = CGRectMake(0.0, 0.0, radius * 2.0, radius * 2.0);

    CABasicAnimation *rotation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    rotation.toValue = @(M_PI * 2.0);
    rotation.duration = 1.0;
    rotation.repeatCount = HUGE_VALF;
    rotation.removedOnCompletion = NO;
    [self.spinnerLayer addAnimation:rotation forKey:@"launchSpinner"];

    [self.view.layer addSublayer:self.spinnerLayer];

    [NSLayoutConstraint activateConstraints:@[
        [self.statusLabel.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-28.0],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-28.0],
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGPoint spinnerCenter = CGPointMake(self.view.bounds.size.width - 44.0,
                                        self.view.bounds.size.height - 36.0);
    self.spinnerLayer.position = spinnerCenter;
}

- (void)runSequenceWithCompletion:(void (^)(void))completion {
    self.statusLabel.text = @"正在登录…";

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        self.statusLabel.text = @"正在检查更新…";
        [UpdateCheckService checkForUpdateWithCompletion:^(BOOL updateAvailable, NSString *latestVersion) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                if (updateAvailable) {
                    [self presentUpdateAlertWithLatest:latestVersion completion:completion];
                } else {
                    if (completion) { completion(); }
                }
            });
        }];
    });
}

- (void)presentUpdateAlertWithLatest:(NSString *)latestVersion
                         completion:(void (^)(void))completion {
    NSString *message = latestVersion.length > 0
        ? [NSString stringWithFormat:@"发现新版本（%@），是否更新？", latestVersion]
        : @"发现新版本，是否更新？";
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"更新提示"
                                            message:message
                                     preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:[UIAlertAction actionWithTitle:@"更新" style:UIAlertActionStyleDefault
        handler:^(UIAlertAction *_Nonnull action) {
        // Confirm -> official Minecraft web page; the shell hosts no installer
        // and opens no App Store product page.
        NSURL *official = [NSURL URLWithString:@"https://www.minecraft.net/en-us/download"];
        if (official) {
            [[UIApplication sharedApplication] openURL:official options:@{} completionHandler:nil];
        }
        if (completion) { completion(); }
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel
        handler:^(UIAlertAction *_Nonnull action) {
        if (completion) { completion(); }
    }]];

    [self presentViewController:alert animated:YES completion:nil];
}

@end
