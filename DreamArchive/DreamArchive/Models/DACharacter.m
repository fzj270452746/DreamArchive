#import "DACharacter.h"

@implementation DACharacter
@dynamic id, name, note, firstAppearance, lastAppearance, appearanceCount, avatarColor;

+ (NSString *)entityName { return @"DACharacter"; }

+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx name:(NSString *)name {
    DACharacter *c = [NSEntityDescription insertNewObjectForEntityForName:@"DACharacter" inManagedObjectContext:ctx];
    c.id = [NSUUID UUID];
    c.name = name;
    c.firstAppearance = [NSDate date];
    c.lastAppearance = [NSDate date];
    c.appearanceCount = 1;
    c.avatarColor = [self randomAvatarColor];
    return c;
}

+ (NSFetchRequest<DACharacter *> *)fetchAll {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DACharacter"];
    r.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"appearanceCount" ascending:NO]];
    return r;
}

+ (NSString *)randomAvatarColor {
    NSArray *colors = @[@"#7B5EA7", @"#5E7BA7", @"#5EA77B", @"#A7875E", @"#A75E7B", @"#5E8FA7"];
    return colors[arc4random_uniform((uint32_t)colors.count)];
}

- (NSString *)initials {
    if (self.name.length == 0) return @"?";
    NSArray *parts = [self.name componentsSeparatedByString:@" "];
    NSMutableString *s = [NSMutableString string];
    for (NSString *p in parts) {
        if (p.length > 0) [s appendString:[p substringToIndex:1]];
        if (s.length >= 2) break;
    }
    return s.uppercaseString;
}

@end
