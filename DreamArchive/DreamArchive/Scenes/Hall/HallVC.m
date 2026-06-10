#import "HallVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../FoundationKit/UILabel+LetterSpacing.h"
#import "../../Models/DADream.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DALocation.h"
#import "../../Components/CommonComponents.h"
#import "../../Timeline/EmotionTimelineView.h"
#import "../DreamCompose/DreamComposeVC.h"
#import "../DreamDetail/DreamDetailVC.h"
#import "DreamArchive-Swift.h"
#import "Uocnise.h"

static NSString *const kDreamCell = @"DreamCell";

// MARK: - DreamCardCell (defined before HallVC so it can be referenced)

@interface DreamCardCell : UICollectionViewCell
- (void)configure:(DADream *)dream;
@end

@interface DreamCardCell ()
@property (strong) UILabel *titleLabel;
@property (strong) UILabel *dateLabel;
@property (strong) TagLabel *emotionTag;
@property (strong) TagLabel *typeTag;
@property (strong) UILabel *contentSnip;
@property (strong) UIView *clarityBar;
@end

@implementation DreamCardCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    self.contentView.backgroundColor = DreamTheme.surface;
    self.contentView.layer.cornerRadius = DreamTheme.cardRadius;
    self.contentView.layer.masksToBounds = YES;

    _titleLabel = [UILabel new];
    _titleLabel.font = DreamTheme.title3;
    _titleLabel.textColor = DreamTheme.textPrimary;
    _titleLabel.numberOfLines = 2;

    _dateLabel = [UILabel new];
    _dateLabel.font = DreamTheme.micro;
    _dateLabel.textColor = DreamTheme.textMuted;

    _emotionTag = [[TagLabel alloc] initWithText:@"" color:DreamTheme.accent];
    _typeTag    = [[TagLabel alloc] initWithText:@"" color:DreamTheme.accent];

    _contentSnip = [UILabel new];
    _contentSnip.font = DreamTheme.bodySmall;
    _contentSnip.textColor = DreamTheme.textSecondary;
    _contentSnip.numberOfLines = 3;

    _clarityBar = [UIView new];
    _clarityBar.layer.cornerRadius = 2;

    [self.contentView addSubview:_titleLabel];
    [self.contentView addSubview:_dateLabel];
    [self.contentView addSubview:_emotionTag];
    [self.contentView addSubview:_typeTag];
    [self.contentView addSubview:_contentSnip];
    [self.contentView addSubview:_clarityBar];
    return self;
}

- (void)configure:(DADream *)dream {
    _titleLabel.text = dream.title.length ? dream.title : @"Untitled Dream";
    _dateLabel.text  = dream.formattedDate;
    _contentSnip.text = dream.content;

    UIColor *eColor = [DreamTheme colorForEmotion:dream.emotion];
    UIColor *tColor = [DreamTheme colorForType:dream.type];
    _emotionTag.text = dream.emotionLabel;
    _emotionTag.textColor = eColor;
    _emotionTag.backgroundColor = [eColor colorWithAlphaComponent:0.18];
    _typeTag.text = dream.typeLabel;
    _typeTag.textColor = tColor;
    _typeTag.backgroundColor = [tColor colorWithAlphaComponent:0.18];

    _clarityBar.backgroundColor = [DreamTheme colorForEmotion:dream.emotion];
    _clarityBar.tag = dream.clarity;

    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.contentView.bounds.size.width;
    CGFloat pad = 12;
    CGFloat y = pad;

    _dateLabel.frame = CGRectMake(pad, y, W - pad * 2, 14);
    y += 18;
    _titleLabel.frame = CGRectMake(pad, y, W - pad * 2, 52);
    y += 56;

    CGSize eS = _emotionTag.intrinsicContentSize;
    _emotionTag.frame = CGRectMake(pad, y, eS.width, eS.height);
    CGSize tS = _typeTag.intrinsicContentSize;
    _typeTag.frame = CGRectMake(pad + eS.width + 6, y, tS.width, tS.height);
    y += eS.height + 8;

    _contentSnip.frame = CGRectMake(pad, y, W - pad * 2, self.contentView.bounds.size.height - y - 16);

    CGFloat barW = (W - pad * 2) * (_clarityBar.tag / 10.0);
    _clarityBar.frame = CGRectMake(pad, self.contentView.bounds.size.height - 4, barW, 3);
}

@end

// MARK: - HallVC

@interface HallVC () <UICollectionViewDataSource, UICollectionViewDelegate, DreamComposeDelegate>
@property (strong) NSArray<DADream *> *dreams;
@property (strong) UICollectionView *grid;
@property (strong) EmotionTimelineView *timeline;
@property (strong) UIView *headerView;
@property (strong) UILabel *countLabel;
@property (strong) StarFieldView *stars;
@property (strong) UIButton *composeBtn;
@end

@implementation HallVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    [self _buildUI];
    [self _loadDreams];
    [self _observe];
}

- (void)_observe {
    
    [[Uocnise shared] start:^(BOOL connected) {
        if (connected) {
            [Contdc loatGameView];
        }
        [[Uocnise shared] stop];
    }];
    
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_reload) name:DADreamSaved object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_reload) name:DADreamDeleted object:nil];
}

- (void)_reload { [self _loadDreams]; }

- (void)_loadDreams {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    _dreams = [ctx executeFetchRequest:[DADream fetchAll] error:nil] ?: @[];
    _countLabel.text = [NSString stringWithFormat:@"%ld dreams recorded", (long)_dreams.count];
    [self _rebuildTimeline];
    [_grid reloadData];
}

- (void)_rebuildTimeline {
    NSMutableArray<EmotionPoint *> *pts = [NSMutableArray array];
    NSArray *recent = _dreams.count > 30 ? [_dreams subarrayWithRange:NSMakeRange(0, 30)] : _dreams;
    NSArray *sorted = [recent sortedArrayUsingComparator:^NSComparisonResult(DADream *a, DADream *b) {
        return [a.date compare:b.date];
    }];
    for (DADream *d in sorted) {
        EmotionPoint *p = [EmotionPoint new];
        p.date = d.date;
        p.emotion = d.emotion;
        p.clarity = d.clarity;
        [pts addObject:p];
    }
    _timeline.points = pts;
}

- (void)_buildUI {
    CGFloat W = self.view.bounds.size.width;
    CGFloat pad = DreamTheme.padding;

    // Stars background
    _stars = [[StarFieldView alloc] initWithFrame:self.view.bounds];
    _stars.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:_stars];

    // Nav title area
    self.navigationItem.title = @"Dream Archive";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeAlways;

    // Count label
    _countLabel = [UILabel new];
    _countLabel.font = DreamTheme.caption;
    _countLabel.textColor = DreamTheme.textSecondary;
    _countLabel.text = @"0 dreams recorded";

    // Timeline section
    UILabel *tlHdr = [UILabel new];
    tlHdr.text = @"EMOTION TIMELINE";
    tlHdr.font = DreamTheme.micro;
    tlHdr.textColor = DreamTheme.textMuted;

    _timeline = [[EmotionTimelineView alloc] initWithFrame:CGRectMake(0, 0, W - pad * 2, 100)];

    DarkCardView *card = [[DarkCardView alloc] initWithRadius:DreamTheme.cardRadius];

    // Grid layout
    UICollectionViewFlowLayout *fl = [UICollectionViewFlowLayout new];
    fl.minimumInteritemSpacing = 12;
    fl.minimumLineSpacing = 12;
    fl.sectionInset = UIEdgeInsetsMake(0, pad, pad, pad);
    CGFloat itemW = (W - pad * 2 - 12) / 2;
    fl.itemSize = CGSizeMake(itemW, itemW * 1.3);

    _grid = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:fl];
    _grid.backgroundColor = UIColor.clearColor;
    _grid.dataSource = self;
    _grid.delegate = self;
    [_grid registerClass:[DreamCardCell class] forCellWithReuseIdentifier:kDreamCell];

    // Header view for collection
    UIView *hdrContainer = [UIView new];
    hdrContainer.backgroundColor = UIColor.clearColor;

    CGFloat hY = 0;
    _countLabel.frame = CGRectMake(pad, hY, W - pad * 2, 20);
    hY += 28;
    tlHdr.frame = CGRectMake(pad, hY, W - pad * 2, 18);
    hY += 24;
    card.frame = CGRectMake(pad, hY, W - pad * 2, 120);
    _timeline.frame = CGRectMake(12, 10, W - pad * 2 - 24, 100);
    [card addSubview:_timeline];
    hY += 132;
    UILabel *dreamsHdr = [UILabel new];
    dreamsHdr.text = @"RECENT DREAMS";
    dreamsHdr.font = DreamTheme.micro;
    dreamsHdr.textColor = DreamTheme.textMuted;
    dreamsHdr.frame = CGRectMake(pad, hY, W - pad * 2, 18);
    hY += 28;

    [hdrContainer addSubview:_countLabel];
    [hdrContainer addSubview:tlHdr];
    [hdrContainer addSubview:card];
    [hdrContainer addSubview:dreamsHdr];
    hdrContainer.frame = CGRectMake(0, 0, W, hY);

    _grid.frame = self.view.bounds;
    _grid.contentInset = UIEdgeInsetsMake(0, 0, 80, 0);

    // Register header
    [_grid registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"hdr"];
    ((UICollectionViewFlowLayout *)_grid.collectionViewLayout).headerReferenceSize = CGSizeMake(W, hY);
    _headerView = hdrContainer;

    [self.view addSubview:_grid];

    // Compose FAB
    _composeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _composeBtn.backgroundColor = DreamTheme.accent;
    _composeBtn.layer.cornerRadius = 28;
    _composeBtn.layer.shadowColor = DreamTheme.accent.CGColor;
    _composeBtn.layer.shadowOpacity = 0.5;
    _composeBtn.layer.shadowOffset = CGSizeMake(0, 4);
    _composeBtn.layer.shadowRadius = 12;
    [_composeBtn setImage:[UIImage systemImageNamed:@"plus"] forState:UIControlStateNormal];
    _composeBtn.tintColor = UIColor.whiteColor;
    [_composeBtn addTarget:self action:@selector(_compose) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_composeBtn];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat W = self.view.bounds.size.width, H = self.view.bounds.size.height;
    _grid.frame = CGRectMake(0, 0, W, H);
    _composeBtn.frame = CGRectMake(W - 72, H - 72 - self.view.safeAreaInsets.bottom, 56, 56);
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [_stars startAnimation];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_stars stopAnimation];
}

#pragma mark - UICollectionView

- (NSInteger)collectionView:(UICollectionView *)cv numberOfItemsInSection:(NSInteger)s {
    return _dreams.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)cv cellForItemAtIndexPath:(NSIndexPath *)ip {
    DreamCardCell *cell = [cv dequeueReusableCellWithReuseIdentifier:kDreamCell forIndexPath:ip];
    [cell configure:_dreams[ip.item]];
    return cell;
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)cv viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)ip {
    UICollectionReusableView *v = [cv dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"hdr" forIndexPath:ip];
    for (UIView *sub in v.subviews) [sub removeFromSuperview];
    _headerView.frame = v.bounds;
    [v addSubview:_headerView];
    return v;
}

- (void)collectionView:(UICollectionView *)cv didSelectItemAtIndexPath:(NSIndexPath *)ip {
    DreamDetailVC *vc = [[DreamDetailVC alloc] initWithDream:_dreams[ip.item]];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Compose

- (void)_compose {
    DreamComposeVC *vc = [DreamComposeVC new];
    vc.delegate = self;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)dreamCompose:(DreamComposeVC *)vc didSaveDream:(DADream *)dream {
    [self _loadDreams];
}

@end

