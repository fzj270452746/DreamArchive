#import "DADream.h"

@implementation DADream
@dynamic id, title, content, date, emotion, clarity, realism, colorMode, type;
@dynamic characterIDs, locationIDs, episodeID, isFavorite;

+ (NSString *)entityName { return @"DADream"; }

+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx {
    DADream *d = [NSEntityDescription insertNewObjectForEntityForName:@"DADream" inManagedObjectContext:ctx];
    d.id = [NSUUID UUID];
    d.date = [NSDate date];
    d.emotion = DreamEmotionCalm;
    d.clarity = 5;
    d.realism = 5;
    d.colorMode = DreamColorModeColor;
    d.type = DreamTypeAdventure;
    d.characterIDs = @[];
    d.locationIDs = @[];
    return d;
}

+ (NSFetchRequest<DADream *> *)fetchAll {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DADream"];
    r.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"date" ascending:NO]];
    return r;
}

- (NSString *)emotionLabel {
    NSArray *labels = @[@"Happy", @"Excited", @"Calm", @"Anxious", @"Fear", @"Sadness"];
    if (self.emotion < 0 || self.emotion >= (int16_t)labels.count) return @"—";
    return labels[self.emotion];
}

- (NSString *)typeLabel {
    NSArray *labels = @[@"Adventure", @"Chase", @"Flying", @"Fight", @"Romance", @"Nightmare", @"Fantasy"];
    if (self.type < 0 || self.type >= (int16_t)labels.count) return @"—";
    return labels[self.type];
}

- (NSString *)colorModeLabel {
    NSArray *labels = @[@"Color", @"B&W", @"Grey"];
    if (self.colorMode < 0 || self.colorMode >= (int16_t)labels.count) return @"—";
    return labels[self.colorMode];
}

- (NSString *)formattedDate {
    if (!self.date) return @"";
    NSDateFormatter *f = [NSDateFormatter new];
    f.dateFormat = @"MMM d, yyyy";
    return [f stringFromDate:self.date];
}

- (NSString *)shortDate {
    if (!self.date) return @"";
    NSDateFormatter *f = [NSDateFormatter new];
    f.dateFormat = @"MM/dd";
    return [f stringFromDate:self.date];
}

@end
