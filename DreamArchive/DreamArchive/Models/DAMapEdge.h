#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface DAMapEdge : NSManagedObject

@property (nonatomic, strong) NSUUID *id;
@property (nonatomic, strong) NSUUID *fromLocationID;
@property (nonatomic, strong) NSUUID *toLocationID;
@property (nonatomic)         int16_t strength;

+ (NSString *)entityName;
+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx from:(NSUUID *)from to:(NSUUID *)to;
+ (NSFetchRequest<DAMapEdge *> *)fetchAll;

@end

NS_ASSUME_NONNULL_END
