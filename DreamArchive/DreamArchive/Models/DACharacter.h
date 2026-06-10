#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface DACharacter : NSManagedObject

@property (nonatomic, strong) NSUUID *id;
@property (nonatomic, copy)   NSString *name;
@property (nonatomic, copy)   NSString *note;
@property (nonatomic, strong) NSDate *firstAppearance;
@property (nonatomic, strong) NSDate *lastAppearance;
@property (nonatomic)         int32_t appearanceCount;
@property (nonatomic, copy)   NSString *avatarColor; // hex string

+ (NSString *)entityName;
+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx name:(NSString *)name;
+ (NSFetchRequest<DACharacter *> *)fetchAll;

- (NSString *)initials;

@end

NS_ASSUME_NONNULL_END
