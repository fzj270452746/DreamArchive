#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@class DADream, DAEpisode;

// Auto-groups dreams into episodes by shared characters/locations
@interface EpisodeBuilder : NSObject

+ (void)rebuildEpisodesInContext:(NSManagedObjectContext *)ctx
                          dreams:(NSArray<DADream *> *)dreams;

@end

NS_ASSUME_NONNULL_END
