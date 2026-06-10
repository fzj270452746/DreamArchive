#import "EmotionTimelineView.h"
#import "../FoundationKit/DreamTheme.h"

@implementation EmotionPoint
@end

@implementation EmotionTimelineView

- (void)setPoints:(NSArray<EmotionPoint *> *)points {
    _points = points;
    [self setNeedsDisplay];
}

- (void)reload { [self setNeedsDisplay]; }

- (void)drawRect:(CGRect)rect {
    if (!_points.count) {
        // empty state
        NSDictionary *attrs = @{
            NSFontAttributeName: DreamTheme.caption,
            NSForegroundColorAttributeName: DreamTheme.textMuted
        };
        [@"No dreams yet" drawAtPoint:CGPointMake(rect.size.width/2 - 40, rect.size.height/2)
                        withAttributes:attrs];
        return;
    }

    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat W = rect.size.width, H = rect.size.height;
    CGFloat pad = 24, topPad = 16, bottomPad = 28;
    CGFloat drawH = H - topPad - bottomPad;
    NSInteger cnt = _points.count;

    // Draw background grid lines
    for (NSInteger i = 0; i <= 5; i++) {
        CGFloat y = topPad + drawH * (1.0 - i / 5.0);
        CGContextSetStrokeColorWithColor(ctx, [DreamTheme separator].CGColor);
        CGContextSetLineWidth(ctx, 0.5);
        CGContextMoveToPoint(ctx, pad, y);
        CGContextAddLineToPoint(ctx, W - pad, y);
        CGContextStrokePath(ctx);
    }

    if (cnt < 2) return;

    // Draw curve
    CGFloat stepX = (W - pad * 2) / (cnt - 1);

    // Build path
    UIBezierPath *path = [UIBezierPath bezierPath];
    for (NSInteger i = 0; i < cnt; i++) {
        EmotionPoint *p = _points[i];
        CGFloat x = pad + i * stepX;
        CGFloat y = topPad + drawH * (1.0 - p.emotion / 5.0);
        if (i == 0) [path moveToPoint:CGPointMake(x, y)];
        else {
            EmotionPoint *prev = _points[i - 1];
            CGFloat px = pad + (i - 1) * stepX;
            CGFloat py = topPad + drawH * (1.0 - prev.emotion / 5.0);
            CGFloat cp1x = px + stepX * 0.4, cp1y = py;
            CGFloat cp2x = x - stepX * 0.4, cp2y = y;
            [path addCurveToPoint:CGPointMake(x, y) controlPoint1:CGPointMake(cp1x, cp1y) controlPoint2:CGPointMake(cp2x, cp2y)];
        }
    }

    // Fill gradient under curve
    UIBezierPath *fill = [path copy];
    EmotionPoint *last = _points.lastObject;
    [fill addLineToPoint:CGPointMake(pad + (cnt - 1) * stepX, H - bottomPad)];
    [fill addLineToPoint:CGPointMake(pad, H - bottomPad)];
    [fill closePath];

    CGContextSaveGState(ctx);
    [fill addClip];
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGFloat components[] = {0.482, 0.369, 0.655, 0.35, 0.482, 0.369, 0.655, 0.0};
    CGFloat locations[] = {0.0, 1.0};
    CGGradientRef grad = CGGradientCreateWithColorComponents(cs, components, locations, 2);
    CGContextDrawLinearGradient(ctx, grad, CGPointMake(0, topPad), CGPointMake(0, H - bottomPad), 0);
    CGGradientRelease(grad);
    CGColorSpaceRelease(cs);
    CGContextRestoreGState(ctx);

    // Stroke line
    CGContextSetStrokeColorWithColor(ctx, DreamTheme.accentGlow.CGColor);
    CGContextSetLineWidth(ctx, 2.0);
    [path stroke];

    // Dots
    for (NSInteger i = 0; i < cnt; i++) {
        EmotionPoint *p = _points[i];
        CGFloat x = pad + i * stepX;
        CGFloat y = topPad + drawH * (1.0 - p.emotion / 5.0);
        UIColor *dotColor = [DreamTheme colorForEmotion:p.emotion];
        CGContextSetFillColorWithColor(ctx, dotColor.CGColor);
        CGContextFillEllipseInRect(ctx, CGRectMake(x - 3, y - 3, 6, 6));
    }

    // Date labels (show first, middle, last)
    NSArray *labelIdxs = @[@0, @(cnt / 2), @(cnt - 1)];
    NSDateFormatter *df = [NSDateFormatter new];
    df.dateFormat = @"MM/dd";
    for (NSNumber *idxN in labelIdxs) {
        NSInteger idx = idxN.integerValue;
        EmotionPoint *p = _points[idx];
        CGFloat x = pad + idx * stepX;
        NSString *label = p.date ? [df stringFromDate:p.date] : @"";
        NSDictionary *attrs = @{NSFontAttributeName: DreamTheme.micro, NSForegroundColorAttributeName: DreamTheme.textMuted};
        CGSize sz = [label sizeWithAttributes:attrs];
        [label drawAtPoint:CGPointMake(x - sz.width / 2, H - bottomPad + 6) withAttributes:attrs];
    }

    // Suppress unused var warning
    (void)last;
}

@end
