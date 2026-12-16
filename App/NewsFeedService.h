#import <Foundation/Foundation.h>
#import "NewsItem.h"

/// Runtime news feed loader.
///
/// Only official public RSS / web pages / APIs may be configured here. Feed
/// entries are fetched at runtime; the IPA bundles no official news copy,
/// image, or video cover. When no public endpoint is configured (or the
/// request fails), the UI renders a placeholder card with an external link
/// instead of a fabricated list.
@interface NewsFeedService : NSObject

/// Configured official public feed endpoints. Empty by default; add official
/// RSS URLs only, never unofficial mirrors or repacked content.
+ (NSArray<NSString *> *)configuredFeedEndpoints;

/// Fetch the latest entries. Completion always returns on the main queue.
/// Returns an empty array when no endpoint is configured or the load fails;
/// callers must treat an empty result as a placeholder state.
+ (void)loadOfficialNewsWithCompletion:(void (^)(NSArray<NewsItem *> *items))completion;

@end
