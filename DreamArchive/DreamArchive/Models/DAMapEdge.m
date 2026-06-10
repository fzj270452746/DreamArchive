#import "DAMapEdge.h"

@implementation DAMapEdge
@dynamic id, fromLocationID, toLocationID, strength;

+ (NSString *)entityName { return @"DAMapEdge"; }

+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx from:(NSUUID *)from to:(NSUUID *)to {
    DAMapEdge *e = [NSEntityDescription insertNewObjectForEntityForName:@"DAMapEdge" inManagedObjectContext:ctx];
    e.id = [NSUUID UUID];
    e.fromLocationID = from;
    e.toLocationID = to;
    e.strength = 1;
    return e;
}

+ (NSFetchRequest<DAMapEdge *> *)fetchAll {
    return [NSFetchRequest fetchRequestWithEntityName:@"DAMapEdge"];
}

@end
