#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

// emotion
typedef NS_ENUM(int16_t, DreamEmotion) {
    DreamEmotionHappy    = 0,
    DreamEmotionExcited  = 1,
    DreamEmotionCalm     = 2,
    DreamEmotionAnxious  = 3,
    DreamEmotionFear     = 4,
    DreamEmotionSadness  = 5,
};

// color mode
typedef NS_ENUM(int16_t, DreamColorMode) {
    DreamColorModeColor      = 0,
    DreamColorModeBW         = 1,
    DreamColorModeGrey       = 2,
};

// type
typedef NS_ENUM(int16_t, DreamType) {
    DreamTypeAdventure = 0,
    DreamTypeChase     = 1,
    DreamTypeFlying    = 2,
    DreamTypeFight     = 3,
    DreamTypeRomance   = 4,
    DreamTypeNightmare = 5,
    DreamTypeFantasy   = 6,
};

@interface DADream : NSManagedObject

@property (nonatomic, strong) NSUUID *id;
@property (nonatomic, copy)   NSString *title;
@property (nonatomic, copy)   NSString *content;
@property (nonatomic, strong) NSDate *date;
@property (nonatomic)         int16_t emotion;
@property (nonatomic)         int16_t clarity;
@property (nonatomic)         int16_t realism;
@property (nonatomic)         int16_t colorMode;
@property (nonatomic)         int16_t type;
@property (nonatomic, strong) NSArray<NSUUID *> *characterIDs;
@property (nonatomic, strong) NSArray<NSUUID *> *locationIDs;
@property (nonatomic, strong) NSUUID *episodeID;
@property (nonatomic)         BOOL isFavorite;

+ (NSString *)entityName;
+ (instancetype)insertInContext:(NSManagedObjectContext *)ctx;
+ (NSFetchRequest<DADream *> *)fetchAll;

// helpers
- (NSString *)emotionLabel;
- (NSString *)typeLabel;
- (NSString *)colorModeLabel;
- (NSString *)formattedDate;
- (NSString *)shortDate;

@end

NS_ASSUME_NONNULL_END
