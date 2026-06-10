#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// Shared picker for characters and locations
@interface TagPickerVC : UIViewController

- (instancetype)initForCharacters;
- (instancetype)initForLocations;

@property (nonatomic, copy) void (^onSelect)(id item);
@property (nonatomic, copy) void (^onCreate)(NSString *name);

@end

NS_ASSUME_NONNULL_END
