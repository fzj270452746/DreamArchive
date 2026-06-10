#import "DreamObserver.h"

NSNotificationName const DADreamSaved        = @"DADreamSaved";
NSNotificationName const DADreamDeleted      = @"DADreamDeleted";
NSNotificationName const DACharacterUpdated  = @"DACharacterUpdated";
NSNotificationName const DALocationUpdated   = @"DALocationUpdated";
NSNotificationName const DAEpisodeUpdated    = @"DAEpisodeUpdated";
NSNotificationName const DAUniverseRefreshed = @"DAUniverseRefreshed";

NSString *const DAKeyDreamID     = @"dreamID";
NSString *const DAKeyCharacterID = @"characterID";
NSString *const DAKeyLocationID  = @"locationID";
NSString *const DAKeyEpisodeID   = @"episodeID";
