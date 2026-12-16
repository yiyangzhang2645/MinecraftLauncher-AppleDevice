#import <Foundation/Foundation.h>

/// One news entry rendered on the home news section.
///
/// Boundary: title, summary, official link and thumbnail URL are obtained at
/// runtime from official public RSS / web / API sources. No official news
/// text, image or video cover is copied into bundled IPA resources. The
/// thumbnail URL is remote only; the shell never ships a cached news image.
@interface NewsItem : NSObject

@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *summary;
@property (nonatomic, copy) NSURL *officialURL;
@property (nonatomic, copy) NSURL *thumbnailURL;

- (instancetype)initWithTitle:(NSString *)title
                      summary:(NSString *)summary
                  officialURL:(NSURL *)officialURL
                 thumbnailURL:(NSURL *)thumbnailURL;

@end
