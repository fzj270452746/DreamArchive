#import "EpisodeSceneVC.h"
#import <objc/runtime.h>
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../Models/DAEpisode.h"
#import "../../Models/DADream.h"
#import "../../Components/CommonComponents.h"
#import "../DreamDetail/DreamDetailVC.h"

static NSString *const kEpCell = @"EpCell";

// MARK: - EpisodeCell

@interface EpisodeCell : UITableViewCell
- (void)configure:(DAEpisode *)episode;
@end

@interface EpisodeCell ()
@property (strong) UIView *colorBar;
@property (strong) UILabel *titleLabel;
@property (strong) UILabel *summaryLabel;
@property (strong) UILabel *countLabel;
@end

@implementation EpisodeCell

- (instancetype)initWithStyle:(UITableViewCellStyle)s reuseIdentifier:(NSString *)r {
    self = [super initWithStyle:s reuseIdentifier:r];
    self.backgroundColor = UIColor.clearColor;
    self.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    _colorBar = [UIView new];
    _colorBar.layer.cornerRadius = 2;

    _titleLabel = [UILabel new];
    _titleLabel.font = DreamTheme.title3;
    _titleLabel.textColor = DreamTheme.textPrimary;

    _summaryLabel = [UILabel new];
    _summaryLabel.font = DreamTheme.bodySmall;
    _summaryLabel.textColor = DreamTheme.textSecondary;
    _summaryLabel.numberOfLines = 2;

    _countLabel = [UILabel new];
    _countLabel.font = DreamTheme.micro;
    _countLabel.textColor = DreamTheme.textMuted;
    _countLabel.textAlignment = NSTextAlignmentRight;

    [self.contentView addSubview:_colorBar];
    [self.contentView addSubview:_titleLabel];
    [self.contentView addSubview:_summaryLabel];
    [self.contentView addSubview:_countLabel];
    return self;
}

- (void)configure:(DAEpisode *)ep {
    _colorBar.backgroundColor = [DreamTheme colorForEmotion:ep.coverEmotion];
    _titleLabel.text = ep.title ?: @"Unnamed Episode";
    _summaryLabel.text = ep.summary ?: @"";
    _countLabel.text = [NSString stringWithFormat:@"%ld chapters", (long)ep.dreamIDs.count];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.contentView.bounds.size.width, H = self.contentView.bounds.size.height;
    _colorBar.frame     = CGRectMake(16, 12, 4, H - 24);
    _titleLabel.frame   = CGRectMake(28, 12, W - 148, 24);
    _summaryLabel.frame = CGRectMake(28, 38, W - 148, 36);
    _countLabel.frame   = CGRectMake(W - 100, 12, 80, 18);
}

@end

// MARK: - _EpisodeDreamDataSource

@interface _EpisodeDreamDataSource : NSObject <UITableViewDataSource, UITableViewDelegate>
- (instancetype)initWithDreams:(NSArray<DADream *> *)dreams nav:(UINavigationController *)nav;
@end

@interface _EpisodeDreamDataSource ()
@property (strong) NSArray<DADream *> *dreams;
@property (weak)   UINavigationController *nav;
@end

@implementation _EpisodeDreamDataSource

- (instancetype)initWithDreams:(NSArray<DADream *> *)dreams nav:(UINavigationController *)nav {
    self = [super init];
    _dreams = dreams;
    _nav = nav;
    return self;
}

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return _dreams.count;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [tv dequeueReusableCellWithIdentifier:@"dc" forIndexPath:ip];
    DADream *d = _dreams[ip.row];
    c.backgroundColor = UIColor.clearColor;
    c.textLabel.text = d.title.length ? d.title : @"Untitled";
    c.textLabel.textColor = DreamTheme.textPrimary;
    c.textLabel.font = DreamTheme.body;
    c.detailTextLabel.text = d.formattedDate;
    c.detailTextLabel.textColor = DreamTheme.textMuted;
    c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return c;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    DreamDetailVC *vc = [[DreamDetailVC alloc] initWithDream:_dreams[ip.row]];
    [_nav pushViewController:vc animated:YES];
}

@end

// MARK: - EpisodeSceneVC

@interface EpisodeSceneVC () <UITableViewDataSource, UITableViewDelegate>
@property (strong) NSArray<DAEpisode *> *episodes;
@property (strong) UITableView *table;
@end

@implementation EpisodeSceneVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.title = @"Story Gallery";

    _table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    _table.backgroundColor = UIColor.clearColor;
    _table.separatorColor = DreamTheme.separator;
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self;
    _table.delegate = self;
    [_table registerClass:[EpisodeCell class] forCellReuseIdentifier:kEpCell];
    [self.view addSubview:_table];

    [self _load];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_load) name:DAEpisodeUpdated object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_load) name:DADreamSaved object:nil];
}

- (void)_load {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    _episodes = [ctx executeFetchRequest:[DAEpisode fetchAll] error:nil] ?: @[];
    [_table reloadData];
}

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return _episodes.count > 0 ? _episodes.count : 1;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (_episodes.count == 0) {
        UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"empty"];
        c.backgroundColor = UIColor.clearColor;
        c.textLabel.text = @"No episodes yet — record more dreams with shared characters or locations";
        c.textLabel.textColor = DreamTheme.textMuted;
        c.textLabel.font = DreamTheme.bodySmall;
        c.textLabel.numberOfLines = 0;
        c.textLabel.textAlignment = NSTextAlignmentCenter;
        return c;
    }
    EpisodeCell *cell = [tv dequeueReusableCellWithIdentifier:kEpCell forIndexPath:ip];
    [cell configure:_episodes[ip.row]];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tv heightForRowAtIndexPath:(NSIndexPath *)ip {
    return _episodes.count == 0 ? 120 : 90;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (_episodes.count == 0) return;
    [self _showEpisode:_episodes[ip.row]];
}

- (void)_showEpisode:(DAEpisode *)ep {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    NSMutableArray<DADream *> *dreams = [NSMutableArray array];
    for (NSUUID *uid in ep.dreamIDs ?: @[]) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DADream"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        DADream *d = [[ctx executeFetchRequest:r error:nil] firstObject];
        if (d) [dreams addObject:d];
    }

    UITableViewController *detail = [[UITableViewController alloc] initWithStyle:UITableViewStylePlain];
    detail.title = ep.title;
    detail.view.backgroundColor = DreamTheme.bg;
    detail.tableView.backgroundColor = UIColor.clearColor;
    detail.tableView.separatorColor = DreamTheme.separator;

    _EpisodeDreamDataSource *ds = [[_EpisodeDreamDataSource alloc] initWithDreams:dreams nav:self.navigationController];
    [detail.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"dc"];
    detail.tableView.dataSource = ds;
    detail.tableView.delegate = ds;

    // Keep ds alive via association
    objc_setAssociatedObject(detail, "ds", ds, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UILabel *hdr = [UILabel new];
    hdr.text = ep.summary;
    hdr.font = DreamTheme.bodySmall;
    hdr.textColor = DreamTheme.textSecondary;
    hdr.numberOfLines = 0;
    hdr.textAlignment = NSTextAlignmentCenter;
    hdr.frame = CGRectMake(0, 0, detail.tableView.bounds.size.width, 60);
    detail.tableView.tableHeaderView = hdr;

    [self.navigationController pushViewController:detail animated:YES];
}

@end
