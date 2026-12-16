#import "ProductCatalogService.h"

@implementation ProductCatalogService

+ (NSArray<NSString *> *)visibleProductKeys {
    // Official authorized product API integration belongs to a later phase.
    // Returning an empty list keeps Java / Bedrock / Dungeons / Legends
    // entries out of the sidebar until the API confirms the product.
    return @[];
}

@end
