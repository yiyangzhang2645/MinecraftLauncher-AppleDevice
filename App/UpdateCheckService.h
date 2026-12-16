#import <Foundation/Foundation.h>

/// Public version-information check for the launch update step.
///
/// Only an official public version endpoint / web page may be configured.
/// The shell never fakes an "up to date" or "update available" result:
/// with no endpoint configured, or on request failure, it reports no update
/// available and proceeds to the home screen. No installer package is bundled.
@interface UpdateCheckService : NSObject

/// Check the public version endpoint. Completion runs on the main queue.
/// `updateAvailable` is YES only when a newer version is actually detected;
/// `latestVersion` may be nil when unknown.
+ (void)checkForUpdateWithCompletion:(void (^)(BOOL updateAvailable, NSString *latestVersion))completion;

@end
