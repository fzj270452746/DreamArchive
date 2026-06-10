#import "ArchiveVault.h"

@interface ArchiveVault ()
@property (strong) NSPersistentContainer *container;
@end

@implementation ArchiveVault

+ (instancetype)shared {
    static ArchiveVault *v;
    static dispatch_once_t t;
    dispatch_once(&t, ^{ v = [ArchiveVault new]; });
    return v;
}

- (instancetype)init {
    self = [super init];
    _container = [[NSPersistentContainer alloc] initWithName:@"DreamArchive"];
    [_container loadPersistentStoresWithCompletionHandler:^(NSPersistentStoreDescription *d, NSError *e) {
        if (e) NSLog(@"[ArchiveVault] failed: %@", e);
        self->_container.viewContext.automaticallyMergesChangesFromParent = YES;
    }];
    return self;
}

- (NSManagedObjectContext *)ctx { return _container.viewContext; }

- (NSManagedObjectContext *)bgCtx {
    NSManagedObjectContext *c = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
    c.parentContext = _container.viewContext;
    return c;
}

- (void)save {
    NSManagedObjectContext *c = _container.viewContext;
    if (!c.hasChanges) return;
    NSError *e;
    if (![c save:&e]) NSLog(@"[ArchiveVault] save error: %@", e);
}

- (void)saveBackground:(void (^)(NSManagedObjectContext *))block
            completion:(void (^)(NSError *))completion {
    NSManagedObjectContext *bg = self.bgCtx;
    [bg performBlock:^{
        block(bg);
        NSError *e;
        if ([bg save:&e]) {
            [self->_container.viewContext performBlock:^{ [self save]; }];
            if (completion) dispatch_async(dispatch_get_main_queue(), ^{ completion(nil); });
        } else {
            if (completion) dispatch_async(dispatch_get_main_queue(), ^{ completion(e); });
        }
    }];
}

@end
