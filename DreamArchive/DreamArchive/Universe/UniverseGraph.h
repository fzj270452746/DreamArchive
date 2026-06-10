#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class DADream, DACharacter, DALocation;

// A node in the universe graph
@interface GraphNode : NSObject
@property (nonatomic, copy)   NSString *nodeID;    // UUID string
@property (nonatomic, copy)   NSString *label;
@property (nonatomic)         NSInteger kind;      // 0=dream 1=character 2=location
@property (nonatomic)         NSInteger weight;    // appearance count
@property (nonatomic)         CGPoint pos;
@end

// An edge between nodes
@interface GraphEdge : NSObject
@property (nonatomic, copy) NSString *fromID;
@property (nonatomic, copy) NSString *toID;
@property (nonatomic)       NSInteger strength;
@end

// The full computed graph
@interface UniverseGraph : NSObject

+ (instancetype)buildFromDreams:(NSArray<DADream *> *)dreams
                     characters:(NSArray<DACharacter *> *)characters
                      locations:(NSArray<DALocation *> *)locations;

@property (nonatomic, readonly) NSArray<GraphNode *> *nodes;
@property (nonatomic, readonly) NSArray<GraphEdge *> *edges;

@end

NS_ASSUME_NONNULL_END
