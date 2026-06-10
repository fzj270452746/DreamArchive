#import "CharacterTracker.h"
#import "../Models/DADream.h"
#import "../Models/DACharacter.h"
#import "../Models/DALocation.h"

@implementation CharacterTracker

+ (void)syncDream:(DADream *)dream context:(NSManagedObjectContext *)ctx {
    NSDate *dreamDate = dream.date ?: [NSDate date];

    // Characters
    for (NSUUID *uid in dream.characterIDs) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DACharacter"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        NSArray *res = [ctx executeFetchRequest:r error:nil];
        DACharacter *c = res.firstObject;
        if (c) {
            c.appearanceCount++;
            if (!c.firstAppearance || [dreamDate compare:c.firstAppearance] == NSOrderedAscending)
                c.firstAppearance = dreamDate;
            if (!c.lastAppearance || [dreamDate compare:c.lastAppearance] == NSOrderedDescending)
                c.lastAppearance = dreamDate;
        }
    }

    // Locations
    for (NSUUID *uid in dream.locationIDs) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DALocation"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        NSArray *res = [ctx executeFetchRequest:r error:nil];
        DALocation *l = res.firstObject;
        if (l) {
            l.appearanceCount++;
            if (!l.firstAppearance || [dreamDate compare:l.firstAppearance] == NSOrderedAscending)
                l.firstAppearance = dreamDate;
            if (!l.lastAppearance || [dreamDate compare:l.lastAppearance] == NSOrderedDescending)
                l.lastAppearance = dreamDate;
        }
    }

    // Build map edges between locations that share this dream
    NSArray<NSUUID *> *locs = dream.locationIDs ?: @[];
    for (NSInteger i = 0; i < (NSInteger)locs.count; i++) {
        for (NSInteger j = i + 1; j < (NSInteger)locs.count; j++) {
            [self ensureEdgeFrom:locs[i] to:locs[j] context:ctx];
        }
    }
}

+ (void)ensureEdgeFrom:(NSUUID *)a to:(NSUUID *)b context:(NSManagedObjectContext *)ctx {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DAMapEdge"];
    r.predicate = [NSPredicate predicateWithFormat:
                   @"(fromLocationID == %@ AND toLocationID == %@) OR (fromLocationID == %@ AND toLocationID == %@)",
                   a, b, b, a];
    r.fetchLimit = 1;
    NSArray *res = [ctx executeFetchRequest:r error:nil];
    if (res.firstObject) {
        // increment strength
        NSManagedObject *edge = res.firstObject;
        int16_t cur = [[edge valueForKey:@"strength"] shortValue];
        [edge setValue:@(cur + 1) forKey:@"strength"];
    } else {
        // create new edge
        NSManagedObject *edge = [NSEntityDescription insertNewObjectForEntityForName:@"DAMapEdge" inManagedObjectContext:ctx];
        [edge setValue:[NSUUID UUID] forKey:@"id"];
        [edge setValue:a forKey:@"fromLocationID"];
        [edge setValue:b forKey:@"toLocationID"];
        [edge setValue:@(1) forKey:@"strength"];
    }
}

+ (void)removeDream:(DADream *)dream context:(NSManagedObjectContext *)ctx {
    // Decrement counts — rebuild is simpler for small datasets
    for (NSUUID *uid in dream.characterIDs) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DACharacter"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        DACharacter *c = [[ctx executeFetchRequest:r error:nil] firstObject];
        if (c && c.appearanceCount > 0) c.appearanceCount--;
    }
    for (NSUUID *uid in dream.locationIDs) {
        NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DALocation"];
        r.predicate = [NSPredicate predicateWithFormat:@"id == %@", uid];
        r.fetchLimit = 1;
        DALocation *l = [[ctx executeFetchRequest:r error:nil] firstObject];
        if (l && l.appearanceCount > 0) l.appearanceCount--;
    }
}

@end
