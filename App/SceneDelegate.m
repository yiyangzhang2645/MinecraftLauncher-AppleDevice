#import "SceneDelegate.h"
#import "RootViewController.h"
#import "LaunchOverlayViewController.h"

@implementation SceneDelegate

- (void)scene:(UIWindowScene *)scene
    willConnectToSession:(UISceneSession *)session
         options:(UISceneConnectionOptions *)connectionOptions {
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:scene];
    self.window = window;

    RootViewController *root = [[RootViewController alloc] init];
    window.rootViewController = root;
    [window makeKeyAndVisible];

    LaunchOverlayViewController *overlay = [[LaunchOverlayViewController alloc] init];
    overlay.modalPresentationStyle = UIModalPresentationFullScreen;
    [root presentViewController:overlay animated:NO completion:^{
        [overlay runSequenceWithCompletion:^{
            [overlay dismissViewControllerAnimated:NO completion:nil];
        }];
    }];
}

- (void)sceneDidDisconnect:(UIScene *)scene {
    self.window = nil;
}

@end
