#import "UILabel+LetterSpacing.h"
#import <objc/runtime.h>

@implementation UILabel (LetterSpacing)

- (void)setLetterSpacing:(CGFloat)spacing {
    NSString *t = self.text ?: @"";
    NSMutableAttributedString *as = [[NSMutableAttributedString alloc] initWithString:t
        attributes:@{NSKernAttributeName: @(spacing),
                     NSFontAttributeName: self.font ?: [UIFont systemFontOfSize:12],
                     NSForegroundColorAttributeName: self.textColor ?: UIColor.labelColor}];
    self.attributedText = as;
    objc_setAssociatedObject(self, @selector(letterSpacing), @(spacing), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (CGFloat)letterSpacing {
    return [objc_getAssociatedObject(self, @selector(letterSpacing)) floatValue];
}

@end
