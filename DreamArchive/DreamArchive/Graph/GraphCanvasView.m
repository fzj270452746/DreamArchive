#import "GraphCanvasView.h"
#import "../Universe/UniverseGraph.h"
#import "../FoundationKit/DreamTheme.h"

@interface GraphCanvasView () <UIGestureRecognizerDelegate>
@property CGFloat scale;
@property CGPoint offset;
@property CGPoint pinchAnchor;
@property CGFloat lastScale;
@end

@implementation GraphCanvasView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    _scale = 1.0;
    _offset = CGPointZero;
    _lastScale = 1.0;
    self.backgroundColor = UIColor.clearColor;
    [self _setupGestures];
    return self;
}

- (void)_setupGestures {
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(_handlePan:)];
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(_handlePinch:)];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_handleTap:)];
    pinch.delegate = self;
    pan.delegate = self;
    [self addGestureRecognizer:pan];
    [self addGestureRecognizer:pinch];
    [self addGestureRecognizer:tap];
}

- (void)reload {
    [self setNeedsDisplay];
}

- (void)setGraph:(UniverseGraph *)graph {
    _graph = graph;
    [self setNeedsDisplay];
}

- (void)setHighlightedNodeID:(NSString *)highlightedNodeID {
    _highlightedNodeID = highlightedNodeID;
    [self setNeedsDisplay];
}

- (void)drawRect:(CGRect)rect {
    if (!_graph) return;
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSaveGState(ctx);
    CGContextTranslateCTM(ctx, _offset.x, _offset.y);
    CGContextScaleCTM(ctx, _scale, _scale);

    // Draw edges
    for (GraphEdge *e in _graph.edges) {
        GraphNode *from = [self nodeForID:e.fromID];
        GraphNode *to = [self nodeForID:e.toID];
        if (!from || !to) continue;

        CGFloat alpha = MIN(0.6, 0.1 + e.strength * 0.1);
        CGFloat lineW = MAX(0.5, MIN(2.0, e.strength * 0.4));
        CGContextSetStrokeColorWithColor(ctx, [[DreamTheme accent] colorWithAlphaComponent:alpha].CGColor);
        CGContextSetLineWidth(ctx, lineW);
        CGContextMoveToPoint(ctx, from.pos.x, from.pos.y);
        CGContextAddLineToPoint(ctx, to.pos.x, to.pos.y);
        CGContextStrokePath(ctx);
    }

    // Draw nodes
    for (GraphNode *n in _graph.nodes) {
        BOOL highlighted = [n.nodeID isEqualToString:_highlightedNodeID];
        CGFloat r = MAX(10, MIN(32, 8 + n.weight * 3));
        CGRect nodeRect = CGRectMake(n.pos.x - r, n.pos.y - r, r * 2, r * 2);

        UIColor *fillColor;
        if (n.kind == 1) fillColor = DreamTheme.accent;
        else if (n.kind == 2) fillColor = [UIColor colorWithRed:0.35 green:0.75 blue:0.65 alpha:1];
        else fillColor = DreamTheme.star;

        if (highlighted) {
            CGContextSetFillColorWithColor(ctx, [fillColor colorWithAlphaComponent:0.3].CGColor);
            CGContextFillEllipseInRect(ctx, CGRectInset(nodeRect, -6, -6));
        }

        CGContextSetFillColorWithColor(ctx, fillColor.CGColor);
        CGContextFillEllipseInRect(ctx, nodeRect);

        // Label
        NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new];
        ps.alignment = NSTextAlignmentCenter;
        NSDictionary *attrs = @{
            NSFontAttributeName: [UIFont systemFontOfSize:9],
            NSForegroundColorAttributeName: DreamTheme.textPrimary,
            NSParagraphStyleAttributeName: ps
        };
        CGRect labelRect = CGRectMake(n.pos.x - 36, n.pos.y + r + 3, 72, 16);
        [n.label drawInRect:labelRect withAttributes:attrs];
    }

    CGContextRestoreGState(ctx);
}

- (GraphNode *)nodeForID:(NSString *)nodeID {
    for (GraphNode *n in _graph.nodes) {
        if ([n.nodeID isEqualToString:nodeID]) return n;
    }
    return nil;
}

#pragma mark - Gestures

- (void)_handlePan:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:self];
    _offset = CGPointMake(_offset.x + t.x, _offset.y + t.y);
    [g setTranslation:CGPointZero inView:self];
    [self setNeedsDisplay];
}

- (void)_handlePinch:(UIPinchGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan) _lastScale = _scale;
    _scale = MAX(0.3, MIN(3.0, _lastScale * g.scale));
    [self setNeedsDisplay];
}

- (void)_handleTap:(UITapGestureRecognizer *)g {
    if (!_graph || !_delegate) return;
    CGPoint pt = [g locationInView:self];
    CGPoint canvasPt = CGPointMake((pt.x - _offset.x) / _scale, (pt.y - _offset.y) / _scale);

    for (GraphNode *n in _graph.nodes) {
        CGFloat r = MAX(10, MIN(32, 8 + n.weight * 3)) + 8;
        if (hypot(canvasPt.x - n.pos.x, canvasPt.y - n.pos.y) < r) {
            [_delegate graphCanvas:self didTapNode:n];
            return;
        }
    }
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b {
    return YES;
}

@end
