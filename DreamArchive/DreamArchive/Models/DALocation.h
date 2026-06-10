#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface DALocation : NSManagedObject

@property (nonatomic, strong) NSUUID *id;
@property (nonatomic, copy)   NSString *name;
@property (nonatomic, copy)   NSString *note;
@property (nonatomic, strong) NSDate *firstAppearance;
@property (nonatomic, strong) NSDate *lastAppearance;
@property (nonatomic)         int32_t appearanceCount;
@property (nonatomic)         float x;
@property (nonatomic)         float y;

+ (NSString *)entityName;
+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx name:(NSString *)name;
+ (NSFetchRequest<DALocation *> *)fetchAll;

@end

NS_ASSUME_NONNULL_END
