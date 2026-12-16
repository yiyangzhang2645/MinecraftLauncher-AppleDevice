#import "UpdateCheckService.h"

@implementation UpdateCheckService

+ (NSURL *)publicVersionEndpoint {
    // No official public version endpoint is configured in this phase.
    // A future revision may point this at an official public JSON / web page;
    // unofficial mirrors or repacked manifests must not be added.
    return nil;
}

+ (void)checkForUpdateWithCompletion:(void (^)(BOOL updateAvailable, NSString *latestVersion))completion {
    if (completion == nil) { return; }
    NSURL *endpoint = [self publicVersionEndpoint];
    if (endpoint == nil) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(NO, nil);
        });
        return;
    }

    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *task = [session dataTaskWithURL:endpoint
        completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        // Version comparison and official manifest parsing belong to a later
        // revision. Failures must not be reported as an available update.
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(NO, nil);
        });
    }];
    [task resume];
}

@end
