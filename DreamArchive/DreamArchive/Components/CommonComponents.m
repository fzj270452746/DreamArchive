#import "CommonComponents.h"
#import "../FoundationKit/DreamTheme.h"

// MARK: - StarFieldView

@interface StarFieldView ()
@property (strong) CADisplayLink *link;
@property (strong) NSMutableArray<CALayer *> *stars;
@end

@implementation StarFieldView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    self.backgroundColor = UIColor.clearColor;
    self.userInteractionEnabled = NO;
    _stars = [NSMutableArray array];
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (_stars.count == 0) [self _spawnStars];
}

- (void)_spawnStars {
    NSInteger count = 60;
    for (NSInteger i = 0; i < count; i++) {
        CALayer *s = [CALayer layer];
        CGFloat sz = arc4random_uniform(3) == 0 ? 2.5 : 1.5;
        CGFloat x = arc4random_uniform((uint32_t)self.bounds.size.width);
        CGFloat y = arc4random_uniform((uint32_t)self.bounds.size.height);
        s.frame = CGRectMake(x, y, sz, sz);
        s.cornerRadius = sz / 2;
        s.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:0.1 + (arc4random_uniform(50) / 100.0)].CGColor;
        [self.layer addSublayer:s];
        [_stars addObject:s];
    }
}

- (void)startAnimation {
    if (_link) return;
    _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(_tick)];
    _link.preferredFrameRateRange = CAFrameRateRangeMake(10, 15, 15);
    [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}

- (void)stopAnimation {
    [_link invalidate];
    _link = nil;
}

- (void)_tick {
    // twinkle random star
    CALayer *s = _stars[arc4random_uniform((uint32_t)_stars.count)];
    CGFloat target = 0.05 + (arc4random_uniform(70) / 100.0);
    [CATransaction begin];
    [CATransaction setAnimationDuration:1.5];
    s.opacity = target;
    [CATransaction commit];
}

@end

// MARK: - DarkCardView

@implementation DarkCardView

- (instancetype)initWithRadius:(CGFloat)radius {
    self = [super initWithFrame:CGRectZero];
    self.backgroundColor = DreamTheme.surface;
    self.layer.cornerRadius = radius;
    self.layer.masksToBounds = NO;
    self.layer.shadowColor = [UIColor blackColor].CGColor;
    self.layer.shadowOpacity = 0.4;
    self.layer.shadowOffset = CGSizeMake(0, 4);
    self.layer.shadowRadius = 12;
    return self;
}

@end

// MARK: - TagLabel

@implementation TagLabel

- (instancetype)initWithText:(NSString *)text color:(UIColor *)color {
    self = [super init];
    self.text = text;
    self.font = DreamTheme.micro;
    self.textColor = color;
    self.backgroundColor = [color colorWithAlphaComponent:0.18];
    self.layer.cornerRadius = 8;
    self.layer.masksToBounds = YES;
    self.textAlignment = NSTextAlignmentCenter;
    // fixed padding via content insets simulated by frame
    return self;
}

- (CGSize)intrinsicContentSize {
    CGSize s = [super intrinsicContentSize];
    return CGSizeMake(s.width + 16, s.height + 6);
}

@end

// MARK: - MetricRow

@interface MetricRow ()
@property (strong) UILabel *nameLabel;
@property (strong) UILabel *valueLabel;
@end

@implementation MetricRow

- (instancetype)initWithLabel:(NSString *)label value:(NSString *)value {
    self = [super init];
    _nameLabel = [UILabel new];
    _nameLabel.text = label;
    _nameLabel.font = DreamTheme.bodySmall;
    _nameLabel.textColor = DreamTheme.textSecondary;

    _valueLabel = [UILabel new];
    _valueLabel.text = value;
    _valueLabel.font = DreamTheme.bodySmall;
    _valueLabel.textColor = DreamTheme.textPrimary;
    _valueLabel.textAlignment = NSTextAlignmentRight;

    [self addSubview:_nameLabel];
    [self addSubview:_valueLabel];
    return self;
}

- (void)setValue:(NSString *)value { _valueLabel.text = value; }

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat h = self.bounds.size.height;
    _nameLabel.frame  = CGRectMake(0, 0, self.bounds.size.width * 0.55, h);
    _valueLabel.frame = CGRectMake(self.bounds.size.width * 0.55, 0, self.bounds.size.width * 0.45, h);
}

- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 24); }

@end

// MARK: - AvatarView

@interface AvatarView ()
@property (strong) UILabel *label;
@end

@implementation AvatarView

- (instancetype)initWithSize:(CGFloat)size {
    self = [super initWithFrame:CGRectMake(0, 0, size, size)];
    self.layer.cornerRadius = size / 2;
    self.layer.masksToBounds = YES;
    _label = [UILabel new];
    _label.font = [UIFont systemFontOfSize:size * 0.35 weight:UIFontWeightMedium];
    _label.textAlignment = NSTextAlignmentCenter;
    _label.frame = self.bounds;
    [self addSubview:_label];
    return self;
}

- (void)setInitials:(NSString *)initials color:(UIColor *)color {
    _label.text = initials;
    _label.textColor = color;
    self.backgroundColor = [color colorWithAlphaComponent:0.2];
    self.layer.borderColor = [color colorWithAlphaComponent:0.5].CGColor;
    self.layer.borderWidth = 1.0;
}

@end

// MARK: - SliderSelector

@interface SliderSelector ()
@property NSInteger minVal, maxVal;
@property (strong) UISlider *slider;
@property (strong) UILabel *label;
@end

@implementation SliderSelector

- (instancetype)initWithMin:(NSInteger)min max:(NSInteger)max {
    self = [super init];
    _minVal = min;
    _maxVal = max;
    _value = min;

    _slider = [[UISlider alloc] init];
    _slider.minimumValue = min;
    _slider.maximumValue = max;
    _slider.value = min;
    _slider.minimumTrackTintColor = DreamTheme.accent;
    _slider.maximumTrackTintColor = DreamTheme.surfaceHigh;
    [_slider addTarget:self action:@selector(_sliderChanged) forControlEvents:UIControlEventValueChanged];

    _label = [UILabel new];
    _label.font = DreamTheme.title3;
    _label.textColor = DreamTheme.accentGlow;
    _label.textAlignment = NSTextAlignmentCenter;
    _label.text = [@(min) stringValue];

    [self addSubview:_slider];
    [self addSubview:_label];
    return self;
}

- (void)setValue:(NSInteger)value {
    _value = MAX(_minVal, MIN(_maxVal, value));
    _slider.value = _value;
    _label.text = [@(_value) stringValue];
}

- (void)_sliderChanged {
    _value = (NSInteger)roundf(_slider.value);
    _slider.value = _value;
    _label.text = [@(_value) stringValue];
    if (_onValueChanged) _onValueChanged(_value);
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat W = self.bounds.size.width;
    _label.frame = CGRectMake(0, 0, 36, 36);
    _slider.frame = CGRectMake(44, 8, W - 44, 20);
}

- (CGSize)intrinsicContentSize { return CGSizeMake(UIViewNoIntrinsicMetric, 36); }

@end
