#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface DAEpisode : NSManagedObject

@property (nonatomic, strong) NSUUID *id;
@property (nonatomic, copy)   NSString *title;
@property (nonatomic, copy)   NSString *summary;
@property (nonatomic, strong) NSArray<NSUUID *> *dreamIDs;
@property (nonatomic, strong) NSDate *createdAt;
@property (nonatomic, strong) NSDate *updatedAt;
@property (nonatomic)         int16_t coverEmotion;

+ (NSString *)entityName;
+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx title:(NSString *)title;
+ (NSFetchRequest<DAEpisode *> *)fetchAll;

@end

NS_ASSUME_NONNULL_END
