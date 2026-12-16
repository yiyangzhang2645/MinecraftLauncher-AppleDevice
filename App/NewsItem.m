#import "NewsItem.h"

@implementation NewsItem

- (instancetype)initWithTitle:(NSString *)title
                      summary:(NSString *)summary
                  officialURL:(NSURL *)officialURL
                 thumbnailURL:(NSURL *)thumbnailURL {
    self = [super init];
    if (self) {
        _title = [title copy];
        _summary = [summary copy];
        _officialURL = officialURL;
        _thumbnailURL = thumbnailURL;
    }
    return self;
}

@end
