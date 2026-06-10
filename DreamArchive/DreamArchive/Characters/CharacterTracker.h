#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@class DADream;

// Updates character & location stats when a dream is saved
@interface CharacterTracker : NSObject

+ (void)syncDream:(DADream *)dream
          context:(NSManagedObjectContext *)ctx;

+ (void)removeDream:(DADream *)dream
            context:(NSManagedObjectContext *)ctx;

@end

NS_ASSUME_NONNULL_END
