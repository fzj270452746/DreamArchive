#import "UniverseVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../Models/DADream.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DALocation.h"
#import "../../Universe/UniverseGraph.h"
#import "../../Graph/GraphCanvasView.h"
#import "../../Components/CommonComponents.h"

@interface UniverseVC () <GraphCanvasDelegate>
@property (strong) GraphCanvasView *canvas;
@property (strong) UILabel *infoLabel;
@property (strong) UIView *legendView;
@end

@implementation UniverseVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.title = @"Subconscious Universe";

    StarFieldView *stars = [[StarFieldView alloc] initWithFrame:self.view.bounds];
    stars.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:stars];
    [stars startAnimation];

    _canvas = [[GraphCanvasView alloc] initWithFrame:self.view.bounds];
    _canvas.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _canvas.backgroundColor = UIColor.clearColor;
    _canvas.delegate = self;
    [self.view addSubview:_canvas];

    // Info label at bottom
    _infoLabel = [UILabel new];
    _infoLabel.font = DreamTheme.caption;
    _infoLabel.textColor = DreamTheme.textSecondary;
    _infoLabel.textAlignment = NSTextAlignmentCenter;
    _infoLabel.text = @"Tap a node to explore";
    [self.view addSubview:_infoLabel];

    [self _buildLegend];
    [self _loadGraph];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_loadGraph)
        name:DADreamSaved object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_loadGraph)
        name:DADreamDeleted object:nil];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    _canvas.frame = CGRectMake(0, 0, W, H);
    _infoLabel.frame = CGRectMake(0, H - 60 - self.view.safeAreaInsets.bottom, W, 20);
    _legendView.frame = CGRectMake(DreamTheme.padding, self.view.safeAreaInsets.top + 60, 140, 68);
}

- (void)_buildLegend {
    _legendView = [[DarkCardView alloc] initWithRadius:10];
    _legendView.alpha = 0.85;

    struct { NSString *label; UIColor *color; } items[] = {
        { @"● Character", DreamTheme.accent },
        { @"● Location", [UIColor colorWithRed:0.35 green:0.75 blue:0.65 alpha:1] },
    };

    CGFloat y = 10;
    for (int i = 0; i < 2; i++) {
        UILabel *l = [UILabel new];
        l.text = items[i].label;
        l.font = DreamTheme.caption;
        l.textColor = items[i].color;
        l.frame = CGRectMake(12, y, 116, 18);
        [_legendView addSubview:l];
        y += 22;
    }
    [self.view addSubview:_legendView];
}

- (void)_loadGraph {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    NSArray<DADream *> *dreams  = [ctx executeFetchRequest:[DADream fetchAll] error:nil] ?: @[];
    NSArray<DACharacter *> *chars = [ctx executeFetchRequest:[DACharacter fetchAll] error:nil] ?: @[];
    NSArray<DALocation *> *locs   = [ctx executeFetchRequest:[DALocation fetchAll] error:nil] ?: @[];

    UniverseGraph *g = [UniverseGraph buildFromDreams:dreams characters:chars locations:locs];
    _canvas.graph = g;

    _infoLabel.text = [NSString stringWithFormat:@"%ld nodes · %ld connections · Pinch to zoom",
                       (long)g.nodes.count, (long)g.edges.count];
}

#pragma mark - GraphCanvasDelegate

- (void)graphCanvas:(GraphCanvasView *)canvas didTapNode:(GraphNode *)node {
    _canvas.highlightedNodeID = node.nodeID;
    _infoLabel.text = [NSString stringWithFormat:@"%@ (×%ld appearances)", node.label, (long)node.weight];

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:node.label
        message:[NSString stringWithFormat:@"Appearances: %ld\nType: %@",
                 (long)node.weight, node.kind == 1 ? @"Character" : @"Location"]
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
