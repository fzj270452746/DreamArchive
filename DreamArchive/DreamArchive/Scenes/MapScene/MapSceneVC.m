#import "MapSceneVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../Models/DALocation.h"
#import "../../Models/DAMapEdge.h"
#import "../../Components/CommonComponents.h"

// Location node on map
@interface LocationNode : NSObject
@property (strong) DALocation *location;
@property CGPoint pos;
@end

@implementation LocationNode
@end

// Map canvas view
@interface MapCanvasView : UIView <UIGestureRecognizerDelegate>
@property (strong) NSArray<LocationNode *> *nodes;
@property (strong) NSArray<DAMapEdge *> *edges;
@property (copy) void(^onTapLocation)(DALocation *);
- (void)reload;
@end

@interface MapCanvasView ()
@property CGFloat scale;
@property CGPoint offset;
@property CGFloat lastScale;
@end

@implementation MapCanvasView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    _scale = 1.0; _offset = CGPointZero; _lastScale = 1.0;
    self.backgroundColor = UIColor.clearColor;
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(_pan:)];
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(_pinch:)];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_tap:)];
    pan.delegate = self; pinch.delegate = self;
    [self addGestureRecognizer:pan];
    [self addGestureRecognizer:pinch];
    [self addGestureRecognizer:tap];
    return self;
}

- (void)reload { [self setNeedsDisplay]; }

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSaveGState(ctx);
    CGContextTranslateCTM(ctx, _offset.x, _offset.y);
    CGContextScaleCTM(ctx, _scale, _scale);

    // Draw edges
    NSDictionary *nodeByID = [self _nodeByID];
    for (DAMapEdge *e in _edges) {
        LocationNode *from = nodeByID[e.fromLocationID.UUIDString];
        LocationNode *to = nodeByID[e.toLocationID.UUIDString];
        if (!from || !to) continue;
        CGFloat alpha = MIN(0.7, 0.15 + e.strength * 0.1);
        CGContextSetStrokeColorWithColor(ctx, [[DreamTheme accentGlow] colorWithAlphaComponent:alpha].CGColor);
        CGContextSetLineWidth(ctx, MAX(0.5, e.strength * 0.5));
        CGContextMoveToPoint(ctx, from.pos.x, from.pos.y);
        CGContextAddLineToPoint(ctx, to.pos.x, to.pos.y);
        CGContextStrokePath(ctx);
    }

    // Draw nodes
    UIColor *nodeColor = [UIColor colorWithRed:0.35 green:0.75 blue:0.65 alpha:1];
    for (LocationNode *n in _nodes) {
        CGFloat r = MAX(12, MIN(36, 8 + n.location.appearanceCount * 4));
        CGRect nr = CGRectMake(n.pos.x - r, n.pos.y - r, r*2, r*2);

        // glow
        CGContextSetFillColorWithColor(ctx, [nodeColor colorWithAlphaComponent:0.15].CGColor);
        CGContextFillEllipseInRect(ctx, CGRectInset(nr, -4, -4));

        CGContextSetFillColorWithColor(ctx, nodeColor.CGColor);
        CGContextFillEllipseInRect(ctx, nr);

        // label
        NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new];
        ps.alignment = NSTextAlignmentCenter;
        NSDictionary *attrs = @{
            NSFontAttributeName: [UIFont systemFontOfSize:9],
            NSForegroundColorAttributeName: DreamTheme.textPrimary,
            NSParagraphStyleAttributeName: ps
        };
        [n.location.name drawInRect:CGRectMake(n.pos.x - 40, n.pos.y + r + 4, 80, 16) withAttributes:attrs];
    }

    CGContextRestoreGState(ctx);
}

- (NSDictionary<NSString *, LocationNode *> *)_nodeByID {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (LocationNode *n in _nodes) d[n.location.id.UUIDString] = n;
    return d;
}

- (void)_pan:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:self];
    _offset = CGPointMake(_offset.x + t.x, _offset.y + t.y);
    [g setTranslation:CGPointZero inView:self];
    [self setNeedsDisplay];
}

- (void)_pinch:(UIPinchGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan) _lastScale = _scale;
    _scale = MAX(0.3, MIN(3.0, _lastScale * g.scale));
    [self setNeedsDisplay];
}

- (void)_tap:(UITapGestureRecognizer *)g {
    CGPoint pt = [g locationInView:self];
    CGPoint cp = CGPointMake((pt.x - _offset.x) / _scale, (pt.y - _offset.y) / _scale);
    for (LocationNode *n in _nodes) {
        CGFloat r = MAX(12, MIN(36, 8 + n.location.appearanceCount * 4)) + 10;
        if (hypot(cp.x - n.pos.x, cp.y - n.pos.y) < r) {
            if (_onTapLocation) _onTapLocation(n.location);
            return;
        }
    }
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b {
    return YES;
}

@end

// MARK: - MapSceneVC

@interface MapSceneVC ()
@property (strong) MapCanvasView *mapCanvas;
@property (strong) NSArray<LocationNode *> *nodes;
@property (strong) NSArray<DAMapEdge *> *edges;
@property (strong) UILabel *hintLabel;
@end

@implementation MapSceneVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.title = @"Dream Map";

    StarFieldView *stars = [[StarFieldView alloc] initWithFrame:self.view.bounds];
    stars.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:stars];
    [stars startAnimation];

    _mapCanvas = [[MapCanvasView alloc] initWithFrame:self.view.bounds];
    _mapCanvas.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    __weak typeof(self) weak = self;
    _mapCanvas.onTapLocation = ^(DALocation *loc) { [weak _showLocationDetail:loc]; };
    [self.view addSubview:_mapCanvas];

    _hintLabel = [UILabel new];
    _hintLabel.font = DreamTheme.caption;
    _hintLabel.textColor = DreamTheme.textSecondary;
    _hintLabel.textAlignment = NSTextAlignmentCenter;
    _hintLabel.text = @"Tap a location node to view details";
    [self.view addSubview:_hintLabel];

    [self _load];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_load) name:DADreamSaved object:nil];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    _mapCanvas.frame = CGRectMake(0, 0, W, H);
    _hintLabel.frame = CGRectMake(0, H - 50 - self.view.safeAreaInsets.bottom, W, 20);
}

- (void)_load {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    NSArray<DALocation *> *locs = [ctx executeFetchRequest:[DALocation fetchAll] error:nil] ?: @[];
    NSArray<DAMapEdge *> *edges = [ctx executeFetchRequest:[DAMapEdge fetchAll] error:nil] ?: @[];

    NSMutableArray<LocationNode *> *nodes = [NSMutableArray array];
    for (DALocation *l in locs) {
        LocationNode *n = [LocationNode new];
        n.location = l;
        n.pos = CGPointMake(l.x > 10 ? l.x : 100 + arc4random_uniform(500),
                            l.y > 10 ? l.y : 100 + arc4random_uniform(700));
        [nodes addObject:n];
    }

    _mapCanvas.nodes = nodes;
    _mapCanvas.edges = edges;
    [_mapCanvas reload];
    _hintLabel.text = [NSString stringWithFormat:@"%ld locations · %ld connections", (long)locs.count, (long)edges.count];
}

- (void)_showLocationDetail:(DALocation *)loc {
    NSDateFormatter *df = [NSDateFormatter new];
    df.dateFormat = @"MMM d, yyyy";
    NSString *first = loc.firstAppearance ? [df stringFromDate:loc.firstAppearance] : @"?";
    NSString *last  = loc.lastAppearance  ? [df stringFromDate:loc.lastAppearance]  : @"?";

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:loc.name
        message:[NSString stringWithFormat:@"Appearances: %d\nFirst: %@\nLast: %@\n%@",
                 loc.appearanceCount, first, last, loc.note ?: @""]
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Add Note" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [self _editNote:loc];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Close" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)_editNote:(DALocation *)loc {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Location Note"
        message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = loc.note;
        tf.placeholder = @"Notes about this place...";
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        loc.note = alert.textFields.firstObject.text;
        [ArchiveVault.shared save];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
