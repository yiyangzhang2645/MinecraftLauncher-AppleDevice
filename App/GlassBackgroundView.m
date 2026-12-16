#import "GlassBackgroundView.h"
#import <QuartzCore/QuartzCore.h>

@implementation GlassBackgroundView

+ (Class)layerClass {
    return [CAGradientLayer class];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        CAGradientLayer *gradient = (CAGradientLayer *)self.layer;
        gradient.colors = @[
            (__bridge id)[UIColor colorWithRed:0.043 green:0.063 blue:0.125 alpha:1.0].CGColor,
            (__bridge id)[UIColor colorWithRed:0.078 green:0.102 blue:0.180 alpha:1.0].CGColor,
        ];
        gradient.startPoint = CGPointMake(0.0, 0.0);
        gradient.endPoint = CGPointMake(0.0, 1.0);
    }
    return self;
}

@end
