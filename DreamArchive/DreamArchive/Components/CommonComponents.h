#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// A star-field background layer for cosmic atmosphere
@interface StarFieldView : UIView
- (void)startAnimation;
- (void)stopAnimation;
@end

// A card view with dark surface styling
@interface DarkCardView : UIView
- (instancetype)initWithRadius:(CGFloat)radius;
@end

// A tag-style label (rounded pill)
@interface TagLabel : UILabel
- (instancetype)initWithText:(NSString *)text color:(UIColor *)color;
@end

// A horizontal metric row: label + value
@interface MetricRow : UIView
- (instancetype)initWithLabel:(NSString *)label value:(NSString *)value;
- (void)setValue:(NSString *)value;
@end

// A circle avatar with initials
@interface AvatarView : UIView
- (instancetype)initWithSize:(CGFloat)size;
- (void)setInitials:(NSString *)initials color:(UIColor *)color;
@end

// Numbered selector (e.g. clarity 1-10)
@interface SliderSelector : UIView
@property (nonatomic) NSInteger value; // 1-10
@property (nonatomic, copy) void (^onValueChanged)(NSInteger value);
- (instancetype)initWithMin:(NSInteger)min max:(NSInteger)max;
@end

NS_ASSUME_NONNULL_END
