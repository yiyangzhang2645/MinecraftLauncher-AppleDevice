#import <Foundation/Foundation.h>

/// Minimal built-in localization provider for the launcher shell.
///
/// Only `en` and `zh-Hans` ship complete `.strings` tables. Other selectable
/// languages fall back to English; missing keys fall back to the key itself.
/// No third-party localization dependency is used.
@interface LocalizationProvider : NSObject

/// Persisted language code (`en`, `zh-Hans`, ...); defaults to `en`.
+ (NSString *)currentLanguageCode;

/// Save the selected language code to UserDefaults.
+ (void)setLanguageCode:(NSString *)languageCode;

/// Selectable languages: each dictionary has `code` and `displayName`.
+ (NSArray<NSDictionary *> *)availableLanguages;

/// Human-readable display name for a language code.
+ (NSString *)displayNameForCode:(NSString *)languageCode;

/// Resolve a strings key for the current language, then English, then key.
+ (NSString *)localizedStringForKey:(NSString *)key;

@end
