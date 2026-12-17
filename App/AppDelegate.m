#import "AppDelegate.h"
#import "RootViewController.h"
#import "LaunchOverlayViewController.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
        didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    UIWindow *window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window = window;

    RootViewController *root = [[RootViewController alloc] init];
    window.rootViewController = root;
    [window makeKeyAndVisible];

    dispatch_async(dispatch_get_main_queue(), ^{
        LaunchOverlayViewController *overlay = [[LaunchOverlayViewController alloc] init];
        overlay.modalPresentationStyle = UIModalPresentationFullScreen;
        [root presentViewController:overlay animated:NO completion:^{
            [overlay runSequenceWithCompletion:^{
                [overlay dismissViewControllerAnimated:NO completion:nil];
            }];
        }];
    });
    return YES;
}

@end
