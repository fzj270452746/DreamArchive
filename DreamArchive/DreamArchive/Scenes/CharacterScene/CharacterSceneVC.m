#import "CharacterSceneVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DADream.h"
#import "../../Components/CommonComponents.h"

static NSString *const kCharCell = @"CharCell";

// MARK: - CharacterCell

@interface CharacterCell : UITableViewCell
- (void)configure:(DACharacter *)character;
@end

@interface CharacterCell ()
@property (strong) AvatarView *avatar;
@property (strong) UILabel *nameLabel;
@property (strong) UILabel *statsLabel;
@property (strong) UILabel *dateLabel;
@end

@implementation CharacterCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)ident {
    self = [super initWithStyle:style reuseIdentifier:ident];
    self.backgroundColor = UIColor.clearColor;
    self.selectionStyle = UITableViewCellSelectionStyleDefault;

    _avatar = [[AvatarView alloc] initWithSize:48];

    _nameLabel = [UILabel new];
    _nameLabel.font = DreamTheme.title3;
    _nameLabel.textColor = DreamTheme.textPrimary;

    _statsLabel = [UILabel new];
    _statsLabel.font = DreamTheme.bodySmall;
    _statsLabel.textColor = DreamTheme.textSecondary;

    _dateLabel = [UILabel new];
    _dateLabel.font = DreamTheme.micro;
    _dateLabel.textColor = DreamTheme.textMuted;
    _dateLabel.textAlignment = NSTextAlignmentRight;

    [self.contentView addSubview:_avatar];
    [self.contentView addSubview:_nameLabel];
    [self.contentView addSubview:_statsLabel];
    [self.contentView addSubview:_dateLabel];
    return self;
}

- (void)configure:(DACharacter *)c {
    UIColor *col = DreamTheme.accent;
    if (c.avatarColor) col = [self _colorFromHex:c.avatarColor];
    [_avatar setInitials:c.initials color:col];
    _nameLabel.text = c.name;
    _statsLabel.text = [NSString stringWithFormat:@"×%d appearances", c.appearanceCount];
    NSDateFormatter *df = [NSDateFormatter new];
    df.dateFormat = @"MMM yyyy";
    _dateLabel.text = c.firstAppearance ? [NSString stringWithFormat:@"Since %@", [df stringFromDate:c.firstAppearance]] : @"";
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat H = self.contentView.bounds.size.height;
    CGFloat W = self.contentView.bounds.size.width;
    _avatar.frame  = CGRectMake(16, (H - 48) / 2, 48, 48);
    CGFloat lx = 76;
    _nameLabel.frame  = CGRectMake(lx, 14, W - lx - 120, 22);
    _statsLabel.frame = CGRectMake(lx, 38, W - lx - 120, 18);
    _dateLabel.frame  = CGRectMake(W - 120, 14, 108, 18);
}

- (UIColor *)_colorFromHex:(NSString *)hex {
    if ([hex hasPrefix:@"#"]) hex = [hex substringFromIndex:1];
    unsigned int rgb = 0;
    [[NSScanner scannerWithString:hex] scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0
                           green:((rgb >>  8) & 0xFF) / 255.0
                            blue: (rgb        & 0xFF) / 255.0 alpha:1];
}

@end

// MARK: - CharacterSceneVC

@interface CharacterSceneVC () <UITableViewDataSource, UITableViewDelegate>
@property (strong) NSArray<DACharacter *> *characters;
@property (strong) UITableView *table;
@end

@implementation CharacterSceneVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.title = @"Characters";

    _table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    _table.backgroundColor = UIColor.clearColor;
    _table.separatorColor = DreamTheme.separator;
    _table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _table.dataSource = self;
    _table.delegate = self;
    [_table registerClass:[CharacterCell class] forCellReuseIdentifier:kCharCell];
    [self.view addSubview:_table];

    [self _load];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(_load)
        name:DADreamSaved object:nil];
}

- (void)_load {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    _characters = [ctx executeFetchRequest:[DACharacter fetchAll] error:nil] ?: @[];
    [_table reloadData];
}

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return _characters.count;
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    CharacterCell *cell = [tv dequeueReusableCellWithIdentifier:kCharCell forIndexPath:ip];
    [cell configure:_characters[ip.row]];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tv heightForRowAtIndexPath:(NSIndexPath *)ip {
    return 80;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    [self _showDetail:_characters[ip.row]];
}

- (void)_showDetail:(DACharacter *)character {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    NSFetchRequest *r = [DADream fetchAll];
    NSArray<DADream *> *all = [ctx executeFetchRequest:r error:nil] ?: @[];
    NSPredicate *p = [NSPredicate predicateWithBlock:^BOOL(DADream *d, NSDictionary *b) {
        for (NSUUID *uid in d.characterIDs ?: @[]) {
            if ([uid isEqual:character.id]) return YES;
        }
        return NO;
    }];
    NSArray *related = [all filteredArrayUsingPredicate:p];

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:character.name
        message:[NSString stringWithFormat:@"Appearances: %d\nRelated dreams: %ld\n%@",
                 character.appearanceCount, (long)related.count, character.note ?: @""]
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Edit Note" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [self _editNote:character];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Close" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)_editNote:(DACharacter *)character {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Edit Note"
        message:nil preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = character.note;
        tf.placeholder = @"Notes about this character...";
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        character.note = alert.textFields.firstObject.text;
        [ArchiveVault.shared save];
        [self _load];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
