#import <UIKit/UIKit.h>

/// Bedrock Edition entry in the shell.
///
/// Boundary: this shell does NOT embed the Bedrock game binary.
///
/// Installed-state detection: a third-party iOS app cannot read Apple ID
/// purchase history. Installed state is inferred only from
/// `canOpenURL("minecraft://")`. No purchase-based detection or hiding
/// exists. When Bedrock is not installed, the sidebar entry/card itself is
/// hidden: the shell shows no App Store jump button and performs no
/// redirect; only an installed Bedrock entry offers "Open game" and wakes
/// the app through the scheme.
@interface BedrockLauncher : NSObject

/// `canOpenURL:` result for the `minecraft://` scheme. Requires the scheme
/// to be declared in `LSApplicationQueriesSchemes` in Info.plist.
+ (BOOL)isBedrockInstalled;

/// Wake Bedrock through the scheme when installed; otherwise do nothing.
+ (void)openBedrockFromViewController:(UIViewController *)presenter;

@end
