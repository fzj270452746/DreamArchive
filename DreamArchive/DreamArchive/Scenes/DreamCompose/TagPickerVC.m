#import "TagPickerVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DALocation.h"

@interface TagPickerVC () <UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate>
@property BOOL isCharacterMode;
@property (strong) NSArray *allItems;
@property (strong) NSArray *filtered;
@property (strong) UISearchBar *searchBar;
@property (strong) UITableView *table;
@end

@implementation TagPickerVC

- (instancetype)initForCharacters {
    self = [super init];
    _isCharacterMode = YES;
    return self;
}

- (instancetype)initForLocations {
    self = [super init];
    _isCharacterMode = NO;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = _isCharacterMode ? @"Characters" : @"Locations";
    self.view.backgroundColor = DreamTheme.bg;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemClose target:self action:@selector(_close)];

    _searchBar = [UISearchBar new];
    _searchBar.placeholder = _isCharacterMode ? @"Search or create character..." : @"Search or create location...";
    _searchBar.barStyle = UIBarStyleBlack;
    _searchBar.searchBarStyle = UISearchBarStyleMinimal;
    _searchBar.delegate = self;
    _searchBar.frame = CGRectMake(0, 0, self.view.bounds.size.width, 56);

    _table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _table.backgroundColor = UIColor.clearColor;
    _table.separatorColor = DreamTheme.separator;
    _table.dataSource = self;
    _table.delegate = self;
    [_table registerClass:[UITableViewCell class] forCellReuseIdentifier:@"cell"];

    [self.view addSubview:_searchBar];
    [self.view addSubview:_table];

    [self _loadItems];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _searchBar.frame = CGRectMake(0, 0, self.view.bounds.size.width, 56);
    _table.frame = CGRectMake(0, 56, self.view.bounds.size.width, self.view.bounds.size.height - 56);
}

- (void)_loadItems {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    NSFetchRequest *r = _isCharacterMode ? [DACharacter fetchAll] : [DALocation fetchAll];
    _allItems = [ctx executeFetchRequest:r error:nil] ?: @[];
    _filtered = _allItems;
    [_table reloadData];
}

- (void)_close { [self dismissViewControllerAnimated:YES completion:nil]; }

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s {
    return _filtered.count + 1; // +1 for "Create new"
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *cell = [tv dequeueReusableCellWithIdentifier:@"cell" forIndexPath:ip];
    cell.backgroundColor = UIColor.clearColor;
    cell.textLabel.textColor = DreamTheme.textPrimary;
    cell.textLabel.font = DreamTheme.body;
    cell.detailTextLabel.textColor = DreamTheme.textSecondary;

    if ((NSInteger)ip.row < (NSInteger)_filtered.count) {
        if (_isCharacterMode) {
            DACharacter *c = _filtered[ip.row];
            cell.textLabel.text = c.name;
            cell.detailTextLabel.text = [NSString stringWithFormat:@"×%d", c.appearanceCount];
        } else {
            DALocation *l = _filtered[ip.row];
            cell.textLabel.text = l.name;
            cell.detailTextLabel.text = [NSString stringWithFormat:@"×%d", l.appearanceCount];
        }
        cell.accessoryType = UITableViewCellAccessoryNone;
    } else {
        NSString *term = _searchBar.text.length ? _searchBar.text : (_isCharacterMode ? @"New Character" : @"New Location");
        cell.textLabel.text = [NSString stringWithFormat:@"+ Create \"%@\"", term];
        cell.textLabel.textColor = DreamTheme.accentGlow;
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    return cell;
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if ((NSInteger)ip.row < (NSInteger)_filtered.count) {
        if (_onSelect) _onSelect(_filtered[ip.row]);
    } else {
        NSString *name = _searchBar.text.length ? _searchBar.text : (_isCharacterMode ? @"New Character" : @"New Location");
        if (_onCreate) _onCreate(name);
        [self _loadItems]; // refresh list
    }
    [self _close];
}

#pragma mark - UISearchBarDelegate

- (void)searchBar:(UISearchBar *)sb textDidChange:(NSString *)text {
    if (text.length == 0) { _filtered = _allItems; }
    else {
        NSPredicate *p = [NSPredicate predicateWithFormat:@"name CONTAINS[cd] %@", text];
        _filtered = [_allItems filteredArrayUsingPredicate:p];
    }
    [_table reloadData];
}

@end
