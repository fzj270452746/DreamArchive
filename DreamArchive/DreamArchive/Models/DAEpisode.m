#import "DAEpisode.h"

@implementation DAEpisode
@dynamic id, title, summary, dreamIDs, createdAt, updatedAt, coverEmotion;

+ (NSString *)entityName { return @"DAEpisode"; }

+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx title:(NSString *)title {
    DAEpisode *e = [NSEntityDescription insertNewObjectForEntityForName:@"DAEpisode" inManagedObjectContext:ctx];
    e.id = [NSUUID UUID];
    e.title = title;
    e.dreamIDs = @[];
    e.createdAt = [NSDate date];
    e.updatedAt = [NSDate date];
    return e;
}

+ (NSFetchRequest<DAEpisode *> *)fetchAll {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DAEpisode"];
    r.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"updatedAt" ascending:NO]];
    return r;
}

@end
