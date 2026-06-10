#import "ArchiveSceneVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../Archive/SubconsciousArchive.h"
#import "../../Components/CommonComponents.h"

@interface ArchiveSceneVC ()
@property (strong) UIScrollView *scroll;
@property (strong) ArchiveReport *report;
- (CGFloat)_buildCard:(NSString *)title rows:(NSArray<NSString *> *)rows atY:(CGFloat)y W:(CGFloat)W pad:(CGFloat)pad;
- (CGFloat)_buildMonthlyChart:(NSArray<NSNumber *> *)counts atY:(CGFloat)y W:(CGFloat)W pad:(CGFloat)pad;
- (UILabel *)_secLabel:(NSString *)text;
@end

@implementation ArchiveSceneVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.title = @"Subconscious Report";

    _scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:_scroll];

    [self _rebuild];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_rebuild) name:DADreamSaved object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_rebuild) name:DADreamDeleted object:nil];
}

- (void)_rebuild {
    for (UIView *v in _scroll.subviews) [v removeFromSuperview];
    _report = [SubconsciousArchive buildReport:ArchiveVault.shared.ctx];
    [self _buildUI];
}

- (void)_buildUI {
    CGFloat W = self.view.bounds.size.width;
    CGFloat pad = DreamTheme.padding;
    CGFloat y = 20;

    // Totals hero card
    DarkCardView *hero = [[DarkCardView alloc] initWithRadius:DreamTheme.cardRadius];
    hero.frame = CGRectMake(pad, y, W - pad * 2, 100);

    NSArray *totals = @[
        @{@"val": [@(_report.totalDreams) stringValue], @"lbl": @"Dreams"},
        @{@"val": [@(_report.totalCharacters) stringValue], @"lbl": @"Characters"},
        @{@"val": [@(_report.totalLocations) stringValue], @"lbl": @"Locations"},
        @{@"val": [@(_report.totalEpisodes) stringValue], @"lbl": @"Episodes"},
    ];
    CGFloat colW = (W - pad * 2) / 4;
    for (NSInteger i = 0; i < 4; i++) {
        UILabel *val = [UILabel new];
        val.text = totals[i][@"val"];
        val.font = DreamTheme.title2;
        val.textColor = DreamTheme.accentGlow;
        val.textAlignment = NSTextAlignmentCenter;
        val.frame = CGRectMake(i * colW, 16, colW, 36);
        UILabel *lbl = [UILabel new];
        lbl.text = totals[i][@"lbl"];
        lbl.font = DreamTheme.micro;
        lbl.textColor = DreamTheme.textMuted;
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.frame = CGRectMake(i * colW, 54, colW, 16);
        [hero addSubview:val];
        [hero addSubview:lbl];
    }
    [_scroll addSubview:hero];
    y += 116;

    // Streaks
    y += [self _buildCard:@"STREAKS" rows:@[
        [NSString stringWithFormat:@"Current Streak: %ld days", (long)_report.currentStreak],
        [NSString stringWithFormat:@"Longest Streak: %ld days", (long)_report.longestStreak],
    ] atY:y W:W pad:pad];

    // Top stats
    y += [self _buildCard:@"TOP STATS" rows:@[
        [NSString stringWithFormat:@"Dominant Emotion: %@ (×%ld)", _report.topEmotionLabel, (long)_report.topEmotionCount],
        [NSString stringWithFormat:@"Top Character: %@ (×%ld)", _report.topCharacterName, (long)_report.topCharacterCount],
        [NSString stringWithFormat:@"Top Location: %@ (×%ld)", _report.topLocationName, (long)_report.topLocationCount],
        [NSString stringWithFormat:@"Top Dream Type: %@ (×%ld)", _report.topTypeLabel, (long)_report.topTypeCount],
    ] atY:y W:W pad:pad];

    // Averages
    y += [self _buildCard:@"AVERAGES" rows:@[
        [NSString stringWithFormat:@"Avg Clarity:  %.1f / 10", _report.avgClarity],
        [NSString stringWithFormat:@"Avg Realism: %.1f / 10", _report.avgRealism],
    ] atY:y W:W pad:pad];

    // Monthly chart
    y += [self _buildMonthlyChart:_report.monthlyCounts atY:y W:W pad:pad];

    y += 40;
    _scroll.contentSize = CGSizeMake(W, y);
}

- (CGFloat)_buildCard:(NSString *)title rows:(NSArray<NSString *> *)rows atY:(CGFloat)y W:(CGFloat)W pad:(CGFloat)pad {
    UILabel *hdr = [self _secLabel:title];
    hdr.frame = CGRectMake(pad, y, W - pad * 2, 16);
    [_scroll addSubview:hdr];
    y += 22;

    CGFloat rowH = 28;
    DarkCardView *card = [[DarkCardView alloc] initWithRadius:12];
    card.frame = CGRectMake(pad, y, W - pad * 2, rowH * rows.count + 16);
    for (NSInteger i = 0; i < (NSInteger)rows.count; i++) {
        UILabel *l = [UILabel new];
        l.text = rows[i];
        l.font = DreamTheme.bodySmall;
        l.textColor = DreamTheme.textPrimary;
        l.frame = CGRectMake(16, 8 + i * rowH, W - pad * 2 - 32, rowH);
        [card addSubview:l];
    }
    [_scroll addSubview:card];
    return 22 + card.frame.size.height + 16;
}

- (CGFloat)_buildMonthlyChart:(NSArray<NSNumber *> *)counts atY:(CGFloat)y W:(CGFloat)W pad:(CGFloat)pad {
    UILabel *hdr = [self _secLabel:@"MONTHLY ACTIVITY"];
    hdr.frame = CGRectMake(pad, y, W - pad * 2, 16);
    [_scroll addSubview:hdr];
    y += 22;

    DarkCardView *card = [[DarkCardView alloc] initWithRadius:12];
    CGFloat chartH = 80;
    card.frame = CGRectMake(pad, y, W - pad * 2, chartH + 40);

    NSInteger maxVal = 1;
    for (NSNumber *n in counts) if (n.integerValue > maxVal) maxVal = n.integerValue;

    NSArray *monthLabels = @[@"J",@"F",@"M",@"A",@"M",@"J",@"J",@"A",@"S",@"O",@"N",@"D"];
    CGFloat colW = (W - pad * 2 - 32) / 12;
    for (NSInteger i = 0; i < 12; i++) {
        CGFloat val = counts[i].floatValue;
        CGFloat barH = maxVal > 0 ? (val / maxVal) * chartH : 0;
        UIView *bar = [UIView new];
        bar.backgroundColor = val > 0 ? DreamTheme.accent : DreamTheme.surfaceHigh;
        bar.layer.cornerRadius = 3;
        bar.frame = CGRectMake(16 + i * colW + colW * 0.1, 8 + (chartH - barH), colW * 0.8, barH);
        [card addSubview:bar];

        UILabel *ml = [UILabel new];
        ml.text = monthLabels[i];
        ml.font = DreamTheme.micro;
        ml.textColor = DreamTheme.textMuted;
        ml.textAlignment = NSTextAlignmentCenter;
        ml.frame = CGRectMake(16 + i * colW, 8 + chartH + 6, colW, 14);
        [card addSubview:ml];
    }
    [_scroll addSubview:card];
    return 22 + card.frame.size.height + 16;
}

- (UILabel *)_secLabel:(NSString *)text {
    UILabel *l = [UILabel new];
    l.text = text;
    l.font = DreamTheme.micro;
    l.textColor = DreamTheme.textMuted;
    return l;
}

@end
