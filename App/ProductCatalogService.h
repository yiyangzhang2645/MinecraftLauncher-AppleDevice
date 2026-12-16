#import <Foundation/Foundation.h>

/// Product catalog visibility rules.
///
/// After a future official Microsoft/Minecraft authorized sign-in, sidebar
/// product entries may be shown only for products returned by the official
/// authorized API. Products the API does not return must never be presented
/// as purchased or available. The shell cannot read Apple ID App Store
/// purchase records; no purchase-history detection is implemented.
///
/// This phase wires no official product API, so the visible product list is
/// empty. Home, News and Settings navigation entries remain placeholders.
@interface ProductCatalogService : NSObject

/// Product keys visible in the sidebar. Empty until an official authorized
/// product API is integrated; callers must not fabricate entries.
+ (NSArray<NSString *> *)visibleProductKeys;

@end
