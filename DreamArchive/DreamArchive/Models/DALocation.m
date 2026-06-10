#import "DALocation.h"

@implementation DALocation
@dynamic id, name, note, firstAppearance, lastAppearance, appearanceCount, x, y;

+ (NSString *)entityName { return @"DALocation"; }

+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx name:(NSString *)name {
    DALocation *l = [NSEntityDescription insertNewObjectForEntityForName:@"DALocation" inManagedObjectContext:ctx];
    l.id = [NSUUID UUID];
    l.name = name;
    l.firstAppearance = [NSDate date];
    l.lastAppearance = [NSDate date];
    l.appearanceCount = 1;
    // random initial position
    l.x = (float)(arc4random_uniform(700) + 50);
    l.y = (float)(arc4random_uniform(900) + 50);
    return l;
}

+ (NSFetchRequest<DALocation *> *)fetchAll {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DALocation"];
    r.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"appearanceCount" ascending:NO]];
    return r;
}

@end
