#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DreamTheme : NSObject

// Colors
@property (class, readonly) UIColor *bg;          // #0A0B14
@property (class, readonly) UIColor *surface;     // #12152A
@property (class, readonly) UIColor *surfaceHigh; // #1C2040
@property (class, readonly) UIColor *accent;      // #7B5EA7
@property (class, readonly) UIColor *accentGlow;  // #9B7EC8
@property (class, readonly) UIColor *star;        // #E8D5B7
@property (class, readonly) UIColor *textPrimary; // #EEF0FF
@property (class, readonly) UIColor *textSecondary; // #8A8FAA
@property (class, readonly) UIColor *textMuted;   // #4A4F6A
@property (class, readonly) UIColor *separator;   // #1E2245
@property (class, readonly) UIColor *danger;      // #C75E6E

// Emotion colors
+ (UIColor *)colorForEmotion:(NSInteger)emotion;
// Type colors
+ (UIColor *)colorForType:(NSInteger)type;

// Fonts
@property (class, readonly) UIFont *title1;   // 28 medium
@property (class, readonly) UIFont *title2;   // 22 medium
@property (class, readonly) UIFont *title3;   // 18 medium
@property (class, readonly) UIFont *body;     // 16 regular
@property (class, readonly) UIFont *bodySmall;// 14 regular
@property (class, readonly) UIFont *caption;  // 12 regular
@property (class, readonly) UIFont *micro;    // 10 regular

// Layout helpers
+ (CGFloat)safeScale; // adaptive scale for different screen sizes
+ (CGFloat)cardRadius;
+ (CGFloat)padding;
+ (CGFloat)paddingLarge;

@end

NS_ASSUME_NONNULL_END
