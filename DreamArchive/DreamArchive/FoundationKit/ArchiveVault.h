#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface ArchiveVault : NSObject

+ (instancetype)shared;

@property (readonly) NSManagedObjectContext *ctx;
@property (readonly) NSManagedObjectContext *bgCtx;

- (void)save;
- (void)saveBackground:(void(^)(NSManagedObjectContext *ctx))block
            completion:(void(^ _Nullable)(NSError * _Nullable error))completion;

@end

NS_ASSUME_NONNULL_END
