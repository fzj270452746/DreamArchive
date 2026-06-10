#import "DreamTheme.h"

@implementation DreamTheme

+ (UIColor *)bg           { return [UIColor colorWithRed:0.039 green:0.043 blue:0.078 alpha:1]; }
+ (UIColor *)surface      { return [UIColor colorWithRed:0.071 green:0.082 blue:0.165 alpha:1]; }
+ (UIColor *)surfaceHigh  { return [UIColor colorWithRed:0.110 green:0.125 blue:0.251 alpha:1]; }
+ (UIColor *)accent       { return [UIColor colorWithRed:0.482 green:0.369 blue:0.655 alpha:1]; }
+ (UIColor *)accentGlow   { return [UIColor colorWithRed:0.608 green:0.494 blue:0.784 alpha:1]; }
+ (UIColor *)star         { return [UIColor colorWithRed:0.910 green:0.835 blue:0.718 alpha:1]; }
+ (UIColor *)textPrimary  { return [UIColor colorWithRed:0.933 green:0.941 blue:1.000 alpha:1]; }
+ (UIColor *)textSecondary{ return [UIColor colorWithRed:0.541 green:0.561 blue:0.667 alpha:1]; }
+ (UIColor *)textMuted    { return [UIColor colorWithRed:0.290 green:0.310 blue:0.416 alpha:1]; }
+ (UIColor *)separator    { return [UIColor colorWithRed:0.118 green:0.133 blue:0.271 alpha:1]; }
+ (UIColor *)danger       { return [UIColor colorWithRed:0.780 green:0.369 blue:0.431 alpha:1]; }

+ (UIColor *)colorForEmotion:(NSInteger)emotion {
    // 0=happy 1=excited 2=calm 3=anxious 4=fear 5=sadness
    NSArray *colors = @[
        [UIColor colorWithRed:0.97 green:0.82 blue:0.27 alpha:1], // happy
        [UIColor colorWithRed:0.98 green:0.55 blue:0.22 alpha:1], // excited
        [UIColor colorWithRed:0.35 green:0.80 blue:0.72 alpha:1], // calm
        [UIColor colorWithRed:0.95 green:0.75 blue:0.20 alpha:1], // anxious
        [UIColor colorWithRed:0.55 green:0.30 blue:0.75 alpha:1], // fear
        [UIColor colorWithRed:0.35 green:0.55 blue:0.90 alpha:1], // sadness
    ];
    if (emotion < 0 || emotion >= (NSInteger)colors.count) return DreamTheme.textMuted;
    return colors[emotion];
}

+ (UIColor *)colorForType:(NSInteger)type {
    // 0=adventure 1=chase 2=flying 3=fight 4=romance 5=nightmare 6=fantasy
    NSArray *colors = @[
        [UIColor colorWithRed:0.35 green:0.75 blue:0.45 alpha:1], // adventure
        [UIColor colorWithRed:0.90 green:0.40 blue:0.30 alpha:1], // chase
        [UIColor colorWithRed:0.40 green:0.70 blue:0.95 alpha:1], // flying
        [UIColor colorWithRed:0.85 green:0.30 blue:0.30 alpha:1], // fight
        [UIColor colorWithRed:0.92 green:0.55 blue:0.70 alpha:1], // romance
        [UIColor colorWithRed:0.45 green:0.20 blue:0.60 alpha:1], // nightmare
        [UIColor colorWithRed:0.60 green:0.45 blue:0.90 alpha:1], // fantasy
    ];
    if (type < 0 || type >= (NSInteger)colors.count) return DreamTheme.accent;
    return colors[type];
}

+ (UIFont *)title1    { return [UIFont systemFontOfSize:28 * DreamTheme.safeScale weight:UIFontWeightMedium]; }
+ (UIFont *)title2    { return [UIFont systemFontOfSize:22 * DreamTheme.safeScale weight:UIFontWeightMedium]; }
+ (UIFont *)title3    { return [UIFont systemFontOfSize:18 * DreamTheme.safeScale weight:UIFontWeightMedium]; }
+ (UIFont *)body      { return [UIFont systemFontOfSize:16 * DreamTheme.safeScale weight:UIFontWeightRegular]; }
+ (UIFont *)bodySmall { return [UIFont systemFontOfSize:14 * DreamTheme.safeScale weight:UIFontWeightRegular]; }
+ (UIFont *)caption   { return [UIFont systemFontOfSize:12 * DreamTheme.safeScale weight:UIFontWeightRegular]; }
+ (UIFont *)micro     { return [UIFont systemFontOfSize:10 * DreamTheme.safeScale weight:UIFontWeightRegular]; }

+ (CGFloat)safeScale {
    CGFloat w = UIScreen.mainScreen.bounds.size.width;
    // base 375, scale up gently for larger screens
    return MIN(1.2, MAX(0.85, w / 375.0));
}
+ (CGFloat)cardRadius    { return 16; }
+ (CGFloat)padding       { return 16; }
+ (CGFloat)paddingLarge  { return 24; }

@end
