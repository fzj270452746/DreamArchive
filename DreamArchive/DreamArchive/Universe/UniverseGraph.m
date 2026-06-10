#import "UniverseGraph.h"
#import <UIKit/UIKit.h>
#import "../Models/DADream.h"
#import "../Models/DACharacter.h"
#import "../Models/DALocation.h"

@implementation GraphNode
@end

@implementation GraphEdge
@end

@interface UniverseGraph ()
@property (nonatomic) NSArray<GraphNode *> *nodes;
@property (nonatomic) NSArray<GraphEdge *> *edges;
@end

@implementation UniverseGraph

+ (instancetype)buildFromDreams:(NSArray<DADream *> *)dreams
                     characters:(NSArray<DACharacter *> *)characters
                      locations:(NSArray<DALocation *> *)locations {
    UniverseGraph *g = [UniverseGraph new];

    NSMutableArray *nodes = [NSMutableArray array];
    NSMutableArray *edges = [NSMutableArray array];

    // Map for quick lookup
    NSMutableDictionary<NSString *, GraphNode *> *nodeMap = [NSMutableDictionary dictionary];

    // Add character nodes
    for (DACharacter *c in characters) {
        GraphNode *n = [GraphNode new];
        n.nodeID = c.id.UUIDString;
        n.label = c.name;
        n.kind = 1;
        n.weight = c.appearanceCount;
        n.pos = CGPointMake(arc4random_uniform(600) + 100, arc4random_uniform(800) + 100);
        [nodes addObject:n];
        nodeMap[n.nodeID] = n;
    }

    // Add location nodes
    for (DALocation *l in locations) {
        GraphNode *n = [GraphNode new];
        n.nodeID = l.id.UUIDString;
        n.label = l.name;
        n.kind = 2;
        n.weight = l.appearanceCount;
        n.pos = CGPointMake(l.x > 0 ? l.x : arc4random_uniform(600) + 100,
                            l.y > 0 ? l.y : arc4random_uniform(800) + 100);
        [nodes addObject:n];
        nodeMap[n.nodeID] = n;
    }

    // Build edges from dream co-occurrence
    NSMutableDictionary<NSString *, NSMutableDictionary *> *cooccur = [NSMutableDictionary dictionary];
    for (DADream *d in dreams) {
        NSArray *all = [d.characterIDs ?: @[] arrayByAddingObjectsFromArray:d.locationIDs ?: @[]];
        NSArray<NSString *> *ids = [all valueForKey:@"UUIDString"];
        for (NSInteger i = 0; i < (NSInteger)ids.count; i++) {
            for (NSInteger j = i + 1; j < (NSInteger)ids.count; j++) {
                NSString *a = ids[i], *b = ids[j];
                NSString *key = [NSString stringWithFormat:@"%@|%@", [a compare:b] < NSOrderedAscending ? a : b,
                                 [a compare:b] < NSOrderedAscending ? b : a];
                if (!cooccur[key]) cooccur[key] = [NSMutableDictionary dictionary];
                cooccur[key][@"count"] = @([cooccur[key][@"count"] integerValue] + 1);
                cooccur[key][@"from"] = [a compare:b] < NSOrderedAscending ? a : b;
                cooccur[key][@"to"]   = [a compare:b] < NSOrderedAscending ? b : a;
            }
        }
    }

    for (NSDictionary *info in cooccur.allValues) {
        if ([info[@"count"] integerValue] < 1) continue;
        if (!nodeMap[info[@"from"]] || !nodeMap[info[@"to"]]) continue;
        GraphEdge *e = [GraphEdge new];
        e.fromID = info[@"from"];
        e.toID = info[@"to"];
        e.strength = [info[@"count"] integerValue];
        [edges addObject:e];
    }

    g.nodes = nodes;
    g.edges = edges;
    return g;
}

@end
