#import "EpisodeBuilder.h"
#import "../Models/DADream.h"
#import "../Models/DAEpisode.h"

@implementation EpisodeBuilder

+ (void)rebuildEpisodesInContext:(NSManagedObjectContext *)ctx dreams:(NSArray<DADream *> *)dreams {
    // Simple union-find clustering: dreams with ≥2 shared characters/locations → same episode
    NSMutableDictionary<NSString *, NSString *> *parent = [NSMutableDictionary dictionary];

    // Initialize
    for (DADream *d in dreams) parent[d.id.UUIDString] = d.id.UUIDString;

    // Union dreams that share entities
    for (NSInteger i = 0; i < (NSInteger)dreams.count; i++) {
        for (NSInteger j = i + 1; j < (NSInteger)dreams.count; j++) {
            if ([self sharedCount:dreams[i] other:dreams[j]] >= 2) {
                [self union:parent a:dreams[i].id.UUIDString b:dreams[j].id.UUIDString];
            }
        }
    }

    // Group by root
    NSMutableDictionary<NSString *, NSMutableArray<DADream *> *> *groups = [NSMutableDictionary dictionary];
    for (DADream *d in dreams) {
        NSString *root = [self find:parent key:d.id.UUIDString];
        if (!groups[root]) groups[root] = [NSMutableArray array];
        [groups[root] addObject:d];
    }

    // Fetch existing episodes
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"DAEpisode"];
    NSArray *existing = [ctx executeFetchRequest:r error:nil];
    for (DAEpisode *ep in existing) [ctx deleteObject:ep];

    // Create new episodes (only groups with ≥2 dreams)
    for (NSArray<DADream *> *group in groups.allValues) {
        if (group.count < 2) continue;

        NSArray *sorted = [group sortedArrayUsingComparator:^NSComparisonResult(DADream *a, DADream *b) {
            return [a.date compare:b.date];
        }];

        DAEpisode *ep = [NSEntityDescription insertNewObjectForEntityForName:@"DAEpisode" inManagedObjectContext:ctx];
        ep.id = [NSUUID UUID];
        ep.createdAt = ((DADream *)sorted.firstObject).date;
        ep.updatedAt = ((DADream *)sorted.lastObject).date;
        ep.dreamIDs = [sorted valueForKey:@"id"];
        ep.coverEmotion = ((DADream *)sorted.firstObject).emotion;

        // Build title from most common character
        NSMutableDictionary<NSString *, NSNumber *> *charFreq = [NSMutableDictionary dictionary];
        for (DADream *d in sorted) {
            for (NSUUID *cid in d.characterIDs ?: @[]) {
                NSString *k = cid.UUIDString;
                charFreq[k] = @(charFreq[k].integerValue + 1);
            }
        }
        NSString *topCharID = [charFreq keysSortedByValueUsingSelector:@selector(compare:)].lastObject;
        if (topCharID) {
            NSFetchRequest *cr = [NSFetchRequest fetchRequestWithEntityName:@"DACharacter"];
            cr.predicate = [NSPredicate predicateWithFormat:@"id == %@", [[NSUUID alloc] initWithUUIDString:topCharID]];
            cr.fetchLimit = 1;
            NSManagedObject *charObj = [[ctx executeFetchRequest:cr error:nil] firstObject];
            NSString *charName = [charObj valueForKey:@"name"] ?: @"Unknown";
            ep.title = [NSString stringWithFormat:@"Dreams of %@", charName];
        } else {
            ep.title = [NSString stringWithFormat:@"Episode · %ld dreams", (long)sorted.count];
        }
        ep.summary = [NSString stringWithFormat:@"%ld connected dreams spanning %@–%@",
                      (long)sorted.count,
                      [self shortDate:((DADream *)sorted.firstObject).date],
                      [self shortDate:((DADream *)sorted.lastObject).date]];
    }
}

+ (NSInteger)sharedCount:(DADream *)a other:(DADream *)b {
    NSMutableSet *setA = [NSMutableSet setWithArray:[a.characterIDs valueForKey:@"UUIDString"] ?: @[]];
    [setA addObjectsFromArray:[a.locationIDs valueForKey:@"UUIDString"] ?: @[]];
    NSMutableSet *setB = [NSMutableSet setWithArray:[b.characterIDs valueForKey:@"UUIDString"] ?: @[]];
    [setB addObjectsFromArray:[b.locationIDs valueForKey:@"UUIDString"] ?: @[]];
    [setA intersectSet:setB];
    return (NSInteger)setA.count;
}

+ (NSString *)find:(NSMutableDictionary *)parent key:(NSString *)k {
    if (![parent[k] isEqualToString:k])
        parent[k] = [self find:parent key:parent[k]];
    return parent[k];
}

+ (void)union:(NSMutableDictionary *)parent a:(NSString *)a b:(NSString *)b {
    NSString *ra = [self find:parent key:a];
    NSString *rb = [self find:parent key:b];
    if (![ra isEqualToString:rb]) parent[ra] = rb;
}

+ (NSString *)shortDate:(NSDate *)date {
    if (!date) return @"?";
    NSDateFormatter *f = [NSDateFormatter new];
    f.dateFormat = @"MM/dd";
    return [f stringFromDate:date];
}

@end
