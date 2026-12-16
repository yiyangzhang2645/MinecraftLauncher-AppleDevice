#import <UIKit/UIKit.h>

/// Account entry.
///
/// The shell never collects a password, SMS/email verification code, or
/// access token, and nothing credential-related is persisted in the bundle or
/// the app sandbox. Any future sign-in must use the official Microsoft /
/// Minecraft OAuth web flow (Safari or SFSafariViewController); this class
/// only opens the official account web page as an external entry point.
@interface AccountService : NSObject

/// Open the official Microsoft account web page from the given presenter.
+ (void)openOfficialAccountPageFromViewController:(UIViewController *)presenter;

@end
