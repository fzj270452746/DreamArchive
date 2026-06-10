#import "DreamDetailVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../FoundationKit/UILabel+LetterSpacing.h"
#import "../../Models/DADream.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DALocation.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DALocation.h"
#import "../../Models/DAEpisode.h"
#import "../../Components/CommonComponents.h"
#import "../DreamCompose/DreamComposeVC.h"

@interface DreamDetailVC () <DreamComposeDelegate>
@property (strong) DADream *dream;
@property (strong) UIScrollView *scroll;
@end

@implementation DreamDetailVC

- (instancetype)initWithDream:(DADream *)dream {
    self = [super init];
    _dream = dream;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.title = @"Dream";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:self action:@selector(_edit)];

    _scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:_scroll];

    [self _buildContent];
}

- (void)_buildContent {
    for (UIView *v in _scroll.subviews) [v removeFromSuperview];
    CGFloat W = self.view.bounds.size.width;
    CGFloat pad = DreamTheme.padding;
    CGFloat y = 20;

    // Date
    UILabel *dateLbl = [UILabel new];
    dateLbl.text = _dream.formattedDate;
    dateLbl.font = DreamTheme.caption;
    dateLbl.textColor = DreamTheme.textMuted;
    dateLbl.frame = CGRectMake(pad, y, W - pad * 2, 18);
    [_scroll addSubview:dateLbl];
    y += 26;

    // Title
    UILabel *titleLbl = [UILabel new];
    titleLbl.text = _dream.title.length ? _dream.title : @"Untitled Dream";
    titleLbl.font = DreamTheme.title1;
    titleLbl.textColor = DreamTheme.textPrimary;
    titleLbl.numberOfLines = 0;
    CGSize tSz = [titleLbl sizeThatFits:CGSizeMake(W - pad * 2, CGFLOAT_MAX)];
    titleLbl.frame = CGRectMake(pad, y, W - pad * 2, tSz.height);
    [_scroll addSubview:titleLbl];
    y += tSz.height + 16;

    // Tags row
    UIColor *eCol = [DreamTheme colorForEmotion:_dream.emotion];
    UIColor *tCol = [DreamTheme colorForType:_dream.type];
    TagLabel *eTag = [[TagLabel alloc] initWithText:_dream.emotionLabel color:eCol];
    TagLabel *tTag = [[TagLabel alloc] initWithText:_dream.typeLabel color:tCol];
    TagLabel *cTag = [[TagLabel alloc] initWithText:_dream.colorModeLabel color:DreamTheme.star];
    CGSize eS = eTag.intrinsicContentSize, tS = tTag.intrinsicContentSize, cS = cTag.intrinsicContentSize;
    eTag.frame = CGRectMake(pad, y, eS.width, eS.height);
    tTag.frame = CGRectMake(pad + eS.width + 8, y, tS.width, tS.height);
    cTag.frame = CGRectMake(pad + eS.width + tS.width + 16, y, cS.width, cS.height);
    [_scroll addSubview:eTag];
    [_scroll addSubview:tTag];
    [_scroll addSubview:cTag];
    y += eS.height + 20;

    // Metrics card
    DarkCardView *metricsCard = [[DarkCardView alloc] initWithRadius:12];
    metricsCard.frame = CGRectMake(pad, y, W - pad * 2, 80);
    CGFloat mW = (W - pad * 2 - 1) / 2;

    UILabel *clarTitle = [UILabel new];
    clarTitle.text = @"CLARITY";
    clarTitle.font = DreamTheme.micro;
    clarTitle.textColor = DreamTheme.textMuted;
    clarTitle.frame = CGRectMake(16, 12, mW - 16, 14);

    UILabel *clarVal = [UILabel new];
    clarVal.text = [NSString stringWithFormat:@"%d / 10", _dream.clarity];
    clarVal.font = DreamTheme.title2;
    clarVal.textColor = DreamTheme.accentGlow;
    clarVal.frame = CGRectMake(16, 28, mW - 16, 30);

    UIView *div = [UIView new];
    div.backgroundColor = DreamTheme.separator;
    div.frame = CGRectMake(mW, 12, 1, 56);

    UILabel *realTitle = [UILabel new];
    realTitle.text = @"REALISM";
    realTitle.font = DreamTheme.micro;
    realTitle.textColor = DreamTheme.textMuted;
    realTitle.frame = CGRectMake(mW + 16, 12, mW - 16, 14);

    UILabel *realVal = [UILabel new];
    realVal.text = [NSString stringWithFormat:@"%d / 10", _dream.realism];
    realVal.font = DreamTheme.title2;
    realVal.textColor = DreamTheme.accentGlow;
    realVal.frame = CGRectMake(mW + 16, 28, mW - 16, 30);

    [metricsCard addSubview:clarTitle];
    [metricsCard addSubview:clarVal];
    [metricsCard addSubview:div];
    [metricsCard addSubview:realTitle];
    [metricsCard addSubview:realVal];
    [_scroll addSubview:metricsCard];
    y += 96;

    // Content
    UILabel *contentHdr = [self _secLabel:@"CONTENT"];
    contentHdr.frame = CGRectMake(pad, y, W - pad * 2, 16);
    [_scroll addSubview:contentHdr];
    y += 24;

    UILabel *contentLbl = [UILabel new];
    contentLbl.text = _dream.content.length ? _dream.content : @"No content recorded.";
    contentLbl.font = DreamTheme.body;
    contentLbl.textColor = _dream.content.length ? DreamTheme.textPrimary : DreamTheme.textMuted;
    contentLbl.numberOfLines = 0;
    CGSize cSz = [contentLbl sizeThatFits:CGSizeMake(W - pad * 2, CGFLOAT_MAX)];
    contentLbl.frame = CGRectMake(pad, y, W - pad * 2, cSz.height);
    [_scroll addSubview:contentLbl];
    y += cSz.height + 24;

    // Characters
    y += [self _buildLinkedSection:@"CHARACTERS" ids:_dream.characterIDs entityName:@"DACharacter" atY:y W:W pad:pad];

    // Locations
    y += [self _buildLinkedSection:@"LOCATIONS" ids:_dream.locationIDs entityName:@"DALocation" atY:y W:W pad:pad];

    // Favorite indicator
    if (_dream.isFavorite) {
        UILabel *favLbl = [UILabel new];
        favLbl.text = @"★ Favorited";
        favLbl.font = DreamTheme.bodySmall;
        favLbl.textColor = DreamTheme.star;
        favLbl.frame = CGRectMake(pad, y, 120, 24);
        [_scroll addSubview:favLbl];
        y += 36;
    }

    // Delete button
    UIButton *delBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    delBtn.frame = CGRectMake(pad, y, W - pad * 2, 44);
    [delBtn setTitle:@"Delete Dream" forState:UIControlStateNormal];
    [delBtn setTitleColor:DreamTheme.danger forState:UIControlStateNormal];
    delBtn.titleLabel.font = DreamTheme.body;
    delBtn.backgroundColor = [DreamTheme.danger colorWithAlphaComponent:0.08];
    delBtn.layer.cornerRadius = 10;
    [delBtn addTarget:self action:@selector(_deleteDream) forControlEvents:UIControlEventTouchUpInside];
    [_scroll addSubview:delBtn];
    y += 60;

    _scroll.contentSize = CGSizeMake(W, y);
}

- (CGFloat)_buildLinkedSection:(NSString *)title ids:(NSArray<NSUUID *> *)ids
                     entityName:(NSString *)entity atY:(CGFloat)y W:(CGFloat)W pad:(CGFloat)pad {
    if (!ids.count) return 0;
    UILabel *hdr = [self _secLabel:title];
    hdr.frame = CGRectMake(pad, y, W - pad * 2, 16);
    [_scroll addSubview:hdr];
    CGFloat baseY = y;
    y += 22;

    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    CGFloat x = pad;
    for (NSUUID *uid in ids) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:entity];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        NSManagedObject *obj = [[ctx executeFetchRequest:r error:nil] firstObject];
        NSString *name = [obj valueForKey:@"name"] ?: @"?";
        UIColor *col = [entity isEqualToString:@"DACharacter"] ? DreamTheme.accent :
                       [UIColor colorWithRed:0.35 green:0.75 blue:0.65 alpha:1];
        TagLabel *tag = [[TagLabel alloc] initWithText:name color:col];
        CGSize sz = tag.intrinsicContentSize;
        tag.frame = CGRectMake(x, y, sz.width, sz.height);
        [_scroll addSubview:tag];
        x += sz.width + 8;
        if (x > W - pad * 2) { x = pad; y += sz.height + 8; }
    }
    y += 36;
    return y - baseY;
}

- (UILabel *)_secLabel:(NSString *)text {
    UILabel *l = [UILabel new];
    l.text = text;
    l.font = DreamTheme.micro;
    l.textColor = DreamTheme.textMuted;
    return l;
}

- (void)_edit {
    DreamComposeVC *vc = [DreamComposeVC new];
    vc.editingDream = _dream;
    vc.delegate = self;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)dreamCompose:(DreamComposeVC *)vc didSaveDream:(DADream *)dream {
    _dream = dream;
    [self _buildContent];
}

- (void)_deleteDream {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Delete Dream"
        message:@"This cannot be undone." preferredStyle:UIAlertControllerStyleActionSheet];
    [alert addAction:[UIAlertAction actionWithTitle:@"Delete" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
        [ctx deleteObject:self->_dream];
        [ArchiveVault.shared save];
        [[NSNotificationCenter defaultCenter] postNotificationName:DADreamDeleted object:nil];
        [self.navigationController popViewControllerAnimated:YES];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
