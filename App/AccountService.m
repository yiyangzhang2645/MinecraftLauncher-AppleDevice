#import "AccountService.h"

static NSString * const kOfficialAccountURL = @"https://account.microsoft.com/";

@implementation AccountService

+ (void)openOfficialAccountPageFromViewController:(UIViewController *)presenter {
    NSURL *url = [NSURL URLWithString:kOfficialAccountURL];
    if (url) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

@end
