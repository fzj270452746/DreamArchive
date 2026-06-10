#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// A simple entry for the timeline
@interface EmotionPoint : NSObject
@property NSDate *date;
@property NSInteger emotion; // 0-5
@property CGFloat clarity;
@end

@interface EmotionTimelineView : UIView

@property (nonatomic, strong) NSArray<EmotionPoint *> *points;
- (void)reload;

@end

NS_ASSUME_NONNULL_END
