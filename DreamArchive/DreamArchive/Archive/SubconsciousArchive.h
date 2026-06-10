#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

NS_ASSUME_NONNULL_BEGIN

@interface ArchiveReport : NSObject
@property NSInteger totalDreams;
@property NSInteger totalCharacters;
@property NSInteger totalLocations;
@property NSInteger totalEpisodes;

// top items
@property (copy) NSString *topEmotionLabel;
@property NSInteger topEmotionCount;
@property (copy) NSString *topCharacterName;
@property NSInteger topCharacterCount;
@property (copy) NSString *topLocationName;
@property NSInteger topLocationCount;
@property (copy) NSString *topTypeLabel;
@property NSInteger topTypeCount;

// monthly distribution [0..11]
@property (strong) NSArray<NSNumber *> *monthlyCounts;

// average clarity / realism
@property CGFloat avgClarity;
@property CGFloat avgRealism;

// streak
@property NSInteger currentStreak;
@property NSInteger longestStreak;
@end

@interface SubconsciousArchive : NSObject
+ (ArchiveReport *)buildReport:(NSManagedObjectContext *)ctx;
@end

NS_ASSUME_NONNULL_END
