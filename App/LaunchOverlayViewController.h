#import <UIKit/UIKit.h>

/// Self-drawn launch overlay shown after the system launch screen.
///
/// Layout: black background, abstract placeholder character area in the
/// center (no bundled character image), status text at the bottom-right, and
/// a custom rotation spinner drawn with a `CAShapeLayer`. The spinner and
/// layout are implemented in code; no official title font, official icon,
/// or character artwork is bundled.
@interface LaunchOverlayViewController : UIViewController

/// Run the launch sequence: account-auth check state -> update-check state,
/// then dismiss into the home screen.
- (void)runSequenceWithCompletion:(void (^)(void))completion;

@end
