#import "RootViewController.h"
#import "HomeViewController.h"

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.043 green:0.063 blue:0.125 alpha:1.0];

    HomeViewController *home = [[HomeViewController alloc] init];
    [self addChildViewController:home];
    home.view.frame = self.view.bounds;
    home.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:home.view];
    [home didMoveToParentViewController:self];
}

@end
