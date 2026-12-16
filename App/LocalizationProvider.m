#import "LocalizationProvider.h"

static NSString * const kLanguageDefaultsKey = @"language";

@implementation LocalizationProvider

+ (NSString *)currentLanguageCode {
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:kLanguageDefaultsKey];
    return saved.length > 0 ? saved : @"en";
}

+ (void)setLanguageCode:(NSString *)languageCode {
    if (languageCode.length == 0) { return; }
    [[NSUserDefaults standardUserDefaults] setObject:languageCode forKey:kLanguageDefaultsKey];
}

+ (NSArray<NSDictionary *> *)availableLanguages {
    return @[
        @{ @"code": @"en", @"displayName": @"English" },
        @{ @"code": @"zh-Hans", @"displayName": @"简体中文" },
        @{ @"code": @"ja", @"displayName": @"日本語" },
        @{ @"code": @"fr", @"displayName": @"Français" },
        @{ @"code": @"de", @"displayName": @"Deutsch" },
        @{ @"code": @"es", @"displayName": @"Español" },
        @{ @"code": @"pt", @"displayName": @"Português" },
        @{ @"code": @"ko", @"displayName": @"한국어" },
        @{ @"code": @"ru", @"displayName": @"Русский" },
        @{ @"code": @"it", @"displayName": @"Italiano" },
        @{ @"code": @"ar", @"displayName": @"العربية" },
        @{ @"code": @"hi", @"displayName": @"हिन्दी" },
    ];
}

+ (NSBundle *)bundleForCode:(NSString *)languageCode {
    NSString *path = [[NSBundle mainBundle] pathForResource:languageCode ofType:@"lproj"];
    return path ? [NSBundle bundleWithPath:path] : nil;
}

+ (NSString *)displayNameForCode:(NSString *)languageCode {
    for (NSDictionary *language in [self availableLanguages]) {
        if ([language[@"code"] isEqualToString:languageCode]) {
            return language[@"displayName"];
        }
    }
    return languageCode;
}

+ (NSString *)localizedStringForKey:(NSString *)key {
    NSString *currentCode = [self currentLanguageCode];
    NSBundle *currentBundle = [self bundleForCode:currentCode];
    if (currentBundle) {
        NSString *currentValue = [currentBundle localizedStringForKey:key value:key table:nil];
        if (![currentValue isEqualToString:key]) { return currentValue; }
    }

    NSBundle *englishBundle = [self bundleForCode:@"en"];
    if (englishBundle) {
        return [englishBundle localizedStringForKey:key value:key table:nil];
    }
    return key;
}

@end
