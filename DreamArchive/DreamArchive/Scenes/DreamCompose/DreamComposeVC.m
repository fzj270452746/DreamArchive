#import "DreamComposeVC.h"
#import "../../FoundationKit/DreamTheme.h"
#import "../../FoundationKit/ArchiveVault.h"
#import "../../FoundationKit/DreamObserver.h"
#import "../../FoundationKit/UILabel+LetterSpacing.h"
#import "../../Models/DADream.h"
#import "../../Models/DACharacter.h"
#import "../../Models/DALocation.h"
#import "../../Characters/CharacterTracker.h"
#import "../../Episodes/EpisodeBuilder.h"
#import "../../Components/CommonComponents.h"
#import "TagPickerVC.h"

@interface DreamComposeVC () <UITextViewDelegate, UITextFieldDelegate>

// scroll + container
@property (strong) UIScrollView *scroll;
@property (strong) UIView *container;

// fields
@property (strong) UITextField *titleField;
@property (strong) UITextView  *contentView;

// emotion picker (6 buttons)
@property (strong) NSArray<UIButton *> *emotionBtns;
@property NSInteger selectedEmotion;

// type picker (7 buttons)
@property (strong) NSArray<UIButton *> *typeBtns;
@property NSInteger selectedType;

// color mode (3 buttons)
@property (strong) NSArray<UIButton *> *colorBtns;
@property NSInteger selectedColorMode;

// sliders
@property (strong) SliderSelector *claritySlider;
@property (strong) SliderSelector *realismSlider;

// linked tags
@property (strong) NSMutableArray<DACharacter *> *selectedCharacters;
@property (strong) NSMutableArray<DALocation *>  *selectedLocations;
@property (strong) UIView *charTagsView;
@property (strong) UIView *locTagsView;

// favorite
@property (strong) UIButton *favBtn;
@property BOOL isFavorite;

// private methods
- (CGFloat)_buildPickerSection:(NSString *)title
                         labels:(NSArray<NSString *> *)labels
                     colorBlock:(UIColor *(^)(NSInteger))colorBlock
                       selected:(NSInteger)selected
                         action:(SEL)action
                       outBtns:(NSArray<UIButton *> * __strong *)outBtns
                            atY:(CGFloat)y width:(CGFloat)W pad:(CGFloat)pad;
- (UILabel *)_sectionLabel:(NSString *)text;
- (UIButton *)_addButton:(NSString *)title action:(SEL)action;
- (void)_refreshCharTags;
- (void)_refreshLocTags;
- (void)_rebuildScrollHeight;
- (void)_refreshButtons:(NSArray<UIButton *> *)btns selected:(NSInteger)sel colorBlock:(UIColor*(^)(NSInteger))col;
@end

@implementation DreamComposeVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = DreamTheme.bg;
    _selectedEmotion = DreamEmotionCalm;
    _selectedType = DreamTypeAdventure;
    _selectedColorMode = DreamColorModeColor;
    _selectedCharacters = [NSMutableArray array];
    _selectedLocations  = [NSMutableArray array];

    if (_editingDream) [self _loadFromDream];

    [self _buildNav];
    [self _buildScroll];
}

- (void)_loadFromDream {
    _selectedEmotion   = _editingDream.emotion;
    _selectedType      = _editingDream.type;
    _selectedColorMode = _editingDream.colorMode;
    _isFavorite        = _editingDream.isFavorite;

    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    for (NSUUID *uid in _editingDream.characterIDs ?: @[]) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DACharacter"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        DACharacter *c = [[ctx executeFetchRequest:r error:nil] firstObject];
        if (c) [_selectedCharacters addObject:c];
    }
    for (NSUUID *uid in _editingDream.locationIDs ?: @[]) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DALocation"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        DALocation *l = [[ctx executeFetchRequest:r error:nil] firstObject];
        if (l) [_selectedLocations addObject:l];
    }
}

- (void)_buildNav {
    self.navigationItem.title = _editingDream ? @"Edit Dream" : @"Record Dream";
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(_cancel)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithBarButtonSystemItem:UIBarButtonSystemItemSave target:self action:@selector(_save)];
}

- (void)_buildScroll {
    _scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    _scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _scroll.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    [self.view addSubview:_scroll];

    _container = [UIView new];
    [_scroll addSubview:_container];

    CGFloat W = self.view.bounds.size.width;
    CGFloat pad = DreamTheme.padding;
    CGFloat y = 20;

    // Title field
    UILabel *titleHdr = [self _sectionLabel:@"TITLE"];
    titleHdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:titleHdr];
    y += 28;

    _titleField = [[UITextField alloc] initWithFrame:CGRectMake(pad, y, W - pad * 2, 44)];
    _titleField.placeholder = @"Give this dream a name...";
    _titleField.font = DreamTheme.title3;
    _titleField.textColor = DreamTheme.textPrimary;
    _titleField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:_titleField.placeholder
        attributes:@{NSForegroundColorAttributeName: DreamTheme.textMuted}];
    _titleField.backgroundColor = DreamTheme.surface;
    _titleField.layer.cornerRadius = 10;
    _titleField.layer.masksToBounds = YES;
    UIView *pad2 = [[UIView alloc] initWithFrame:CGRectMake(0,0,12,0)];
    _titleField.leftView = pad2;
    _titleField.leftViewMode = UITextFieldViewModeAlways;
    _titleField.returnKeyType = UIReturnKeyNext;
    _titleField.delegate = self;
    if (_editingDream) _titleField.text = _editingDream.title;
    [_container addSubview:_titleField];
    y += 56;

    // Content
    UILabel *contentHdr = [self _sectionLabel:@"DREAM CONTENT"];
    contentHdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:contentHdr];
    y += 28;

    _contentView = [[UITextView alloc] initWithFrame:CGRectMake(pad, y, W - pad * 2, 160)];
    _contentView.font = DreamTheme.body;
    _contentView.textColor = DreamTheme.textPrimary;
    _contentView.backgroundColor = DreamTheme.surface;
    _contentView.layer.cornerRadius = 12;
    _contentView.layer.masksToBounds = YES;
    _contentView.textContainerInset = UIEdgeInsetsMake(12, 12, 12, 12);
    _contentView.delegate = self;
    if (_editingDream) _contentView.text = _editingDream.content;
    else {
        _contentView.text = @"Describe what happened in the dream...";
        _contentView.textColor = DreamTheme.textMuted;
    }
    [_container addSubview:_contentView];
    y += 172;

    // Emotion
    y += [self _buildPickerSection:@"EMOTION"
                            labels:@[@"Happy", @"Excited", @"Calm", @"Anxious", @"Fear", @"Sadness"]
                        colorBlock:^UIColor*(NSInteger i){ return [DreamTheme colorForEmotion:i]; }
                         selected:_selectedEmotion
                            action:@selector(_emotionTap:)
                          outBtns:&_emotionBtns
                               atY:y width:W pad:pad];
    y += 16;

    // Type
    y += [self _buildPickerSection:@"DREAM TYPE"
                            labels:@[@"Adventure", @"Chase", @"Flying", @"Fight", @"Romance", @"Nightmare", @"Fantasy"]
                        colorBlock:^UIColor*(NSInteger i){ return [DreamTheme colorForType:i]; }
                         selected:_selectedType
                            action:@selector(_typeTap:)
                          outBtns:&_typeBtns
                               atY:y width:W pad:pad];
    y += 16;

    // Color mode
    y += [self _buildPickerSection:@"COLOR"
                            labels:@[@"Colorful", @"B&W", @"Grey"]
                        colorBlock:^UIColor*(NSInteger i){ return DreamTheme.accentGlow; }
                         selected:_selectedColorMode
                            action:@selector(_colorTap:)
                          outBtns:&_colorBtns
                               atY:y width:W pad:pad];
    y += 16;

    // Clarity slider
    UILabel *clarHdr = [self _sectionLabel:@"CLARITY  (1–10)"];
    clarHdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:clarHdr];
    y += 28;
    _claritySlider = [[SliderSelector alloc] initWithMin:1 max:10];
    _claritySlider.frame = CGRectMake(pad, y, W - pad * 2, 36);
    _claritySlider.value = _editingDream ? _editingDream.clarity : 5;
    [_container addSubview:_claritySlider];
    y += 52;

    // Realism slider
    UILabel *realHdr = [self _sectionLabel:@"REALISM  (1–10)"];
    realHdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:realHdr];
    y += 28;
    _realismSlider = [[SliderSelector alloc] initWithMin:1 max:10];
    _realismSlider.frame = CGRectMake(pad, y, W - pad * 2, 36);
    _realismSlider.value = _editingDream ? _editingDream.realism : 5;
    [_container addSubview:_realismSlider];
    y += 52;

    // Characters
    UILabel *charHdr = [self _sectionLabel:@"CHARACTERS"];
    charHdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:charHdr];
    y += 28;
    UIButton *addCharBtn = [self _addButton:@"+ Add Character" action:@selector(_addCharacter)];
    addCharBtn.frame = CGRectMake(pad, y, 140, 32);
    [_container addSubview:addCharBtn];
    y += 44;
    _charTagsView = [[UIView alloc] initWithFrame:CGRectMake(pad, y, W - pad * 2, 0)];
    [_container addSubview:_charTagsView];
    [self _refreshCharTags];
    y += _charTagsView.frame.size.height + 16;

    // Locations
    UILabel *locHdr = [self _sectionLabel:@"LOCATIONS"];
    locHdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:locHdr];
    y += 28;
    UIButton *addLocBtn = [self _addButton:@"+ Add Location" action:@selector(_addLocation)];
    addLocBtn.frame = CGRectMake(pad, y, 140, 32);
    [_container addSubview:addLocBtn];
    y += 44;
    _locTagsView = [[UIView alloc] initWithFrame:CGRectMake(pad, y, W - pad * 2, 0)];
    [_container addSubview:_locTagsView];
    [self _refreshLocTags];
    y += _locTagsView.frame.size.height + 16;

    // Favorite toggle
    _favBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    _favBtn.frame = CGRectMake(pad, y, W - pad * 2, 44);
    [_favBtn setTitle:_isFavorite ? @"★  Favorited" : @"☆  Add to Favorites" forState:UIControlStateNormal];
    [_favBtn setTitleColor:DreamTheme.star forState:UIControlStateNormal];
    _favBtn.titleLabel.font = DreamTheme.body;
    _favBtn.backgroundColor = [DreamTheme.star colorWithAlphaComponent:0.08];
    _favBtn.layer.cornerRadius = 10;
    [_favBtn addTarget:self action:@selector(_toggleFav) forControlEvents:UIControlEventTouchUpInside];
    [_container addSubview:_favBtn];
    y += 56;

    y += 40; // bottom padding
    _container.frame = CGRectMake(0, 0, W, y);
    _scroll.contentSize = CGSizeMake(W, y);
}

// Returns height added
- (CGFloat)_buildPickerSection:(NSString *)title
                         labels:(NSArray<NSString *> *)labels
                     colorBlock:(UIColor *(^)(NSInteger))colorBlock
                       selected:(NSInteger)selected
                         action:(SEL)action
                       outBtns:(NSArray<UIButton *> * __strong *)outBtns
                            atY:(CGFloat)y width:(CGFloat)W pad:(CGFloat)pad {
    UILabel *hdr = [self _sectionLabel:title];
    hdr.frame = CGRectMake(pad, y, W - pad * 2, 20);
    [_container addSubview:hdr];
    y += 28;

    CGFloat btnH = 32, gap = 8;
    CGFloat maxW = W - pad * 2;
    CGFloat curX = 0, curY = y;
    NSMutableArray *btns = [NSMutableArray array];

    for (NSInteger i = 0; i < (NSInteger)labels.count; i++) {
        NSString *lbl = labels[i];
        UIColor *col = colorBlock(i);
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
        CGFloat bW = [lbl sizeWithAttributes:@{NSFontAttributeName: DreamTheme.bodySmall}].width + 24;
        if (curX + bW > maxW && curX > 0) { curX = 0; curY += btnH + gap; }
        btn.frame = CGRectMake(pad + curX, curY, bW, btnH);
        btn.tag = i;
        [btn setTitle:lbl forState:UIControlStateNormal];
        [btn setTitleColor:col forState:UIControlStateNormal];
        btn.titleLabel.font = DreamTheme.bodySmall;
        btn.layer.cornerRadius = btnH / 2;
        btn.layer.borderWidth = 1;
        btn.layer.borderColor = [col colorWithAlphaComponent:0.5].CGColor;
        btn.backgroundColor = (i == selected) ? [col colorWithAlphaComponent:0.22] : UIColor.clearColor;
        [btn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
        [_container addSubview:btn];
        [btns addObject:btn];
        curX += bW + gap;
    }

    if (outBtns) *outBtns = btns;
    CGFloat totalH = (curY - y) + btnH + 28;
    return totalH;
}

- (UILabel *)_sectionLabel:(NSString *)text {
    UILabel *l = [UILabel new];
    l.text = text;
    l.font = DreamTheme.micro;
    l.textColor = DreamTheme.textMuted;
    l.letterSpacing = 1.5;
    return l;
}

- (UIButton *)_addButton:(NSString *)title action:(SEL)action {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:DreamTheme.accentGlow forState:UIControlStateNormal];
    btn.titleLabel.font = DreamTheme.bodySmall;
    btn.backgroundColor = [DreamTheme.accent colorWithAlphaComponent:0.12];
    btn.layer.cornerRadius = 8;
    [btn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

#pragma mark - Picker actions

- (void)_emotionTap:(UIButton *)btn {
    _selectedEmotion = btn.tag;
    [self _refreshButtons:_emotionBtns selected:_selectedEmotion colorBlock:^UIColor*(NSInteger i){ return [DreamTheme colorForEmotion:i]; }];
}

- (void)_typeTap:(UIButton *)btn {
    _selectedType = btn.tag;
    [self _refreshButtons:_typeBtns selected:_selectedType colorBlock:^UIColor*(NSInteger i){ return [DreamTheme colorForType:i]; }];
}

- (void)_colorTap:(UIButton *)btn {
    _selectedColorMode = btn.tag;
    [self _refreshButtons:_colorBtns selected:_selectedColorMode colorBlock:^UIColor*(NSInteger i){ return DreamTheme.accentGlow; }];
}

- (void)_refreshButtons:(NSArray<UIButton *> *)btns selected:(NSInteger)sel colorBlock:(UIColor*(^)(NSInteger))col {
    for (UIButton *b in btns) {
        UIColor *c = col(b.tag);
        b.backgroundColor = (b.tag == sel) ? [c colorWithAlphaComponent:0.22] : UIColor.clearColor;
    }
}

#pragma mark - Tags

- (void)_refreshCharTags {
    for (UIView *v in _charTagsView.subviews) [v removeFromSuperview];
    CGFloat x = 0, y = 0, h = 32, gap = 8;
    CGFloat maxW = _charTagsView.bounds.size.width;
    for (DACharacter *c in _selectedCharacters) {
        UIColor *col = [UIColor colorWithRed:0.482 green:0.369 blue:0.655 alpha:1];
        TagLabel *tag = [[TagLabel alloc] initWithText:c.name color:col];
        CGSize sz = tag.intrinsicContentSize;
        if (x + sz.width > maxW && x > 0) { x = 0; y += h + gap; }
        tag.frame = CGRectMake(x, y, sz.width, h);
        UITapGestureRecognizer *gr = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_removeCharTag:)];
        [tag addGestureRecognizer:gr];
        tag.userInteractionEnabled = YES;
        tag.tag = [_selectedCharacters indexOfObject:c];
        [_charTagsView addSubview:tag];
        x += sz.width + gap;
    }
    CGFloat newH = _selectedCharacters.count ? y + h : 0;
    CGRect f = _charTagsView.frame;
    f.size.height = newH;
    _charTagsView.frame = f;
}

- (void)_refreshLocTags {
    for (UIView *v in _locTagsView.subviews) [v removeFromSuperview];
    CGFloat x = 0, y = 0, h = 32, gap = 8;
    CGFloat maxW = _locTagsView.bounds.size.width;
    for (DALocation *l in _selectedLocations) {
        UIColor *col = [UIColor colorWithRed:0.35 green:0.75 blue:0.65 alpha:1];
        TagLabel *tag = [[TagLabel alloc] initWithText:l.name color:col];
        CGSize sz = tag.intrinsicContentSize;
        if (x + sz.width > maxW && x > 0) { x = 0; y += h + gap; }
        tag.frame = CGRectMake(x, y, sz.width, h);
        UITapGestureRecognizer *gr = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(_removeLocTag:)];
        [tag addGestureRecognizer:gr];
        tag.userInteractionEnabled = YES;
        tag.tag = [_selectedLocations indexOfObject:l];
        [_locTagsView addSubview:tag];
        x += sz.width + gap;
    }
    CGFloat newH = _selectedLocations.count ? y + h : 0;
    CGRect f = _locTagsView.frame;
    f.size.height = newH;
    _locTagsView.frame = f;
}

- (void)_removeCharTag:(UITapGestureRecognizer *)gr {
    NSInteger idx = gr.view.tag;
    if (idx < (NSInteger)_selectedCharacters.count)
        [_selectedCharacters removeObjectAtIndex:idx];
    [self _refreshCharTags];
    [self _rebuildScrollHeight];
}

- (void)_removeLocTag:(UITapGestureRecognizer *)gr {
    NSInteger idx = gr.view.tag;
    if (idx < (NSInteger)_selectedLocations.count)
        [_selectedLocations removeObjectAtIndex:idx];
    [self _refreshLocTags];
    [self _rebuildScrollHeight];
}

- (void)_rebuildScrollHeight {
    // re-layout the container – simplified: just invalidate
    [self.view setNeedsLayout];
}

#pragma mark - Add Character / Location

- (void)_addCharacter {
    TagPickerVC *vc = [[TagPickerVC alloc] initForCharacters];
    __weak typeof(self) weak = self;
    vc.onSelect = ^(id item) {
        DACharacter *c = (DACharacter *)item;
        if (![weak.selectedCharacters containsObject:c]) {
            [weak.selectedCharacters addObject:c];
            [weak _refreshCharTags];
        }
    };
    vc.onCreate = ^(NSString *name) {
        NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
        DACharacter *c = [DACharacter insertInContext:ctx name:name];
        [ArchiveVault.shared save];
        [weak.selectedCharacters addObject:c];
        [weak _refreshCharTags];
    };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)_addLocation {
    TagPickerVC *vc = [[TagPickerVC alloc] initForLocations];
    __weak typeof(self) weak = self;
    vc.onSelect = ^(id item) {
        DALocation *l = (DALocation *)item;
        if (![weak.selectedLocations containsObject:l]) {
            [weak.selectedLocations addObject:l];
            [weak _refreshLocTags];
        }
    };
    vc.onCreate = ^(NSString *name) {
        NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
        DALocation *l = [DALocation insertInContext:ctx name:name];
        [ArchiveVault.shared save];
        [weak.selectedLocations addObject:l];
        [weak _refreshLocTags];
    };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;
    [self presentViewController:nav animated:YES completion:nil];
}

#pragma mark - Favorite

- (void)_toggleFav {
    _isFavorite = !_isFavorite;
    [_favBtn setTitle:_isFavorite ? @"★  Favorited" : @"☆  Add to Favorites" forState:UIControlStateNormal];
}

#pragma mark - Save / Cancel

- (void)_cancel { [self dismissViewControllerAnimated:YES completion:nil]; }

- (void)_save {
    NSManagedObjectContext *ctx = ArchiveVault.shared.ctx;
    DADream *dream = _editingDream ?: [DADream insertInContext:ctx];

    dream.title    = _titleField.text.length ? _titleField.text : @"Untitled Dream";
    NSString *raw  = _contentView.textColor == DreamTheme.textMuted ? @"" : _contentView.text;
    dream.content  = raw;
    dream.emotion  = (int16_t)_selectedEmotion;
    dream.type     = (int16_t)_selectedType;
    dream.colorMode= (int16_t)_selectedColorMode;
    dream.clarity  = (int16_t)_claritySlider.value;
    dream.realism  = (int16_t)_realismSlider.value;
    dream.isFavorite = _isFavorite;

    // Undo old stats if editing
    if (_editingDream) [CharacterTracker removeDream:dream context:ctx];

    dream.characterIDs = [_selectedCharacters valueForKey:@"id"];
    dream.locationIDs  = [_selectedLocations  valueForKey:@"id"];

    [CharacterTracker syncDream:dream context:ctx];

    // Rebuild episodes async
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_BACKGROUND, 0), ^{
        NSManagedObjectContext *bg = ArchiveVault.shared.bgCtx;
        [bg performBlock:^{
            NSFetchRequest *r = [DADream fetchAll];
            NSArray *all = [bg executeFetchRequest:r error:nil];
            [EpisodeBuilder rebuildEpisodesInContext:bg dreams:all];
            NSError *e;
            [bg save:&e];
        }];
    });

    [ArchiveVault.shared save];

    [[NSNotificationCenter defaultCenter] postNotificationName:DADreamSaved
        object:nil userInfo:@{DAKeyDreamID: dream.id.UUIDString}];

    if (_delegate) [_delegate dreamCompose:self didSaveDream:dream];
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - UITextViewDelegate

- (void)textViewDidBeginEditing:(UITextView *)tv {
    if (tv.textColor == DreamTheme.textMuted) {
        tv.text = @"";
        tv.textColor = DreamTheme.textPrimary;
    }
}

- (void)textViewDidEndEditing:(UITextView *)tv {
    if (tv.text.length == 0) {
        tv.text = @"Describe what happened in the dream...";
        tv.textColor = DreamTheme.textMuted;
    }
}

#pragma mark - UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)tf {
    [_contentView becomeFirstResponder];
    return YES;
}

@end
