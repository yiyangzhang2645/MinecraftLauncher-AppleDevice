#import "NewsFeedService.h"

@implementation NewsFeedService

+ (NSArray<NSString *> *)configuredFeedEndpoints {
    // No official public RSS endpoint is bundled in this phase. A future
    // revision may add an official Minecraft / Mojang public RSS URL here.
    // Unofficial mirrors, repacked news, or scraped JSON must not be added.
    return @[];
}

+ (void)loadOfficialNewsWithCompletion:(void (^)(NSArray<NewsItem *> *items))completion {
    NSArray<NSString *> *endpoints = [self configuredFeedEndpoints];
    if (completion == nil) { return; }
    if (endpoints.count == 0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(@[]);
        });
        return;
    }

    NSMutableArray<NewsItem *> *collected = [NSMutableArray array];
    dispatch_group_t group = dispatch_group_create();
    NSURLSession *session = [NSURLSession sharedSession];

    for (NSString *endpoint in endpoints) {
        NSURL *url = [NSURL URLWithString:endpoint];
        if (!url) { continue; }
        dispatch_group_enter(group);
        NSURLSessionDataTask *task = [session dataTaskWithURL:url
            completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            // Parsing of official RSS/XML entries belongs to a later revision.
            // Failures must not produce fabricated entries; leave the list empty.
            dispatch_group_leave(group);
        }];
        [task resume];
    }

    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        completion([collected copy]);
    });
}

@end
