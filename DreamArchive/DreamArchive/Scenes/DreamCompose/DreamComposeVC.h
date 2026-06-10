#import <UIKit/UIKit.h>

@class DADream;

NS_ASSUME_NONNULL_BEGIN

@class DreamComposeVC;

@protocol DreamComposeDelegate <NSObject>
- (void)dreamCompose:(DreamComposeVC *)vc didSaveDream:(DADream *)dream;
@end

@interface DreamComposeVC : UIViewController

@property (nonatomic, weak, nullable) id<DreamComposeDelegate> delegate;
// pass existing dream to edit; nil for new
@property (nonatomic, strong, nullable) DADream *editingDream;

@end

NS_ASSUME_NONNULL_END
