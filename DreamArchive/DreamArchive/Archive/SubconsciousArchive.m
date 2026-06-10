#import "SubconsciousArchive.h"
#import "../Models/DADream.h"
#import "../Models/DACharacter.h"
#import "../Models/DALocation.h"
#import "../Models/DAEpisode.h"

@implementation ArchiveReport
@end

@implementation SubconsciousArchive

+ (ArchiveReport *)buildReport:(NSManagedObjectContext *)ctx {
    ArchiveReport *rep = [ArchiveReport new];

    NSArray<DADream *> *dreams = [ctx executeFetchRequest:[DADream fetchAll] error:nil] ?: @[];
    NSArray<DACharacter *> *characters = [ctx executeFetchRequest:[DACharacter fetchAll] error:nil] ?: @[];
    NSArray<DALocation *> *locations = [ctx executeFetchRequest:[DALocation fetchAll] error:nil] ?: @[];
    NSArray<DAEpisode *> *episodes = [ctx executeFetchRequest:[DAEpisode fetchAll] error:nil] ?: @[];

    rep.totalDreams = dreams.count;
    rep.totalCharacters = characters.count;
    rep.totalLocations = locations.count;
    rep.totalEpisodes = episodes.count;

    // Top character
    DACharacter *topChar = characters.firstObject;
    rep.topCharacterName = topChar.name ?: @"—";
    rep.topCharacterCount = topChar.appearanceCount;

    // Top location
    DALocation *topLoc = locations.firstObject;
    rep.topLocationName = topLoc.name ?: @"—";
    rep.topLocationCount = topLoc.appearanceCount;

    // Emotion distribution
    NSMutableDictionary<NSNumber *, NSNumber *> *emotionFreq = [NSMutableDictionary dictionary];
    NSMutableDictionary<NSNumber *, NSNumber *> *typeFreq = [NSMutableDictionary dictionary];
    NSInteger totalClarity = 0, totalRealism = 0;
    NSMutableArray<NSNumber *> *monthly = [NSMutableArray arrayWithObjects:@0,@0,@0,@0,@0,@0,@0,@0,@0,@0,@0,@0, nil];

    NSCalendar *cal = [NSCalendar currentCalendar];
    for (DADream *d in dreams) {
        NSNumber *ek = @(d.emotion);
        emotionFreq[ek] = @(emotionFreq[ek].integerValue + 1);
        NSNumber *tk = @(d.type);
        typeFreq[tk] = @(typeFreq[tk].integerValue + 1);
        totalClarity += d.clarity;
        totalRealism += d.realism;
        if (d.date) {
            NSInteger month = [cal component:NSCalendarUnitMonth fromDate:d.date] - 1;
            if (month >= 0 && month < 12) monthly[month] = @(monthly[month].integerValue + 1);
        }
    }

    rep.monthlyCounts = monthly;
    rep.avgClarity  = dreams.count ? (CGFloat)totalClarity  / dreams.count : 0;
    rep.avgRealism  = dreams.count ? (CGFloat)totalRealism  / dreams.count : 0;

    // Top emotion
    NSNumber *topEmotionKey = [emotionFreq keysSortedByValueUsingSelector:@selector(compare:)].lastObject;
    NSArray *emotionLabels = @[@"Happy", @"Excited", @"Calm", @"Anxious", @"Fear", @"Sadness"];
    rep.topEmotionLabel = topEmotionKey ? emotionLabels[MIN(topEmotionKey.integerValue, 5)] : @"—";
    rep.topEmotionCount = emotionFreq[topEmotionKey].integerValue;

    // Top type
    NSNumber *topTypeKey = [typeFreq keysSortedByValueUsingSelector:@selector(compare:)].lastObject;
    NSArray *typeLabels = @[@"Adventure", @"Chase", @"Flying", @"Fight", @"Romance", @"Nightmare", @"Fantasy"];
    rep.topTypeLabel = topTypeKey ? typeLabels[MIN(topTypeKey.integerValue, 6)] : @"—";
    rep.topTypeCount = typeFreq[topTypeKey].integerValue;

    // Streak calculation
    NSArray *sortedByDate = [dreams sortedArrayUsingComparator:^NSComparisonResult(DADream *a, DADream *b) {
        return [b.date compare:a.date];
    }];

    NSMutableSet<NSString *> *dreamDays = [NSMutableSet set];
    NSDateFormatter *df = [NSDateFormatter new];
    df.dateFormat = @"yyyy-MM-dd";
    for (DADream *d in sortedByDate) {
        if (d.date) [dreamDays addObject:[df stringFromDate:d.date]];
    }

    NSInteger current = 0, longest = 0, run = 0;
    NSDate *today = [NSDate date];
    for (NSInteger i = 0; i < 365; i++) {
        NSDate *day = [cal dateByAddingUnit:NSCalendarUnitDay value:-i toDate:today options:0];
        if ([dreamDays containsObject:[df stringFromDate:day]]) {
            run++;
            if (i == 0 || (run > 1)) current = run;
        } else {
            if (run > longest) longest = run;
            if (i > 0 && current == run && run > 0) current = run;
            run = 0;
        }
    }
    if (run > longest) longest = run;
    rep.currentStreak = current;
    rep.longestStreak = longest;

    return rep;
}

@end
