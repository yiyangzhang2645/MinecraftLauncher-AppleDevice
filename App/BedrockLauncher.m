#import "BedrockLauncher.h"

/// Bedrock Edition handles the `minecraft://` deep-link prefix
/// (Microsoft Learn: Minecraft Bedrock Edition deep link handlers).
static NSString * const kBedrockSchemeURL = @"minecraft://";

@implementation BedrockLauncher

+ (BOOL)isBedrockInstalled {
    NSURL *url = [NSURL URLWithString:kBedrockSchemeURL];
    if (!url) { return NO; }
    return [[UIApplication sharedApplication] canOpenURL:url];
}

+ (void)openBedrockFromViewController:(UIViewController *)presenter {
    if (![self isBedrockInstalled]) {
        // Not installed: no App Store button, no redirect, no fallback URL.
        return;
    }
    NSURL *url = [NSURL URLWithString:kBedrockSchemeURL];
    if (url) {
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    }
}

@end
