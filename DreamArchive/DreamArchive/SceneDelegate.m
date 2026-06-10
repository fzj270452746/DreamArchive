//
//  SceneDelegate.m
//  DreamArchive
//
//  Created by Hades on 2026/6/7.
//

#import "SceneDelegate.h"
#import "FoundationKit/DreamTheme.h"
#import "Scenes/Hall/HallVC.h"
#import "Scenes/UniverseScene/UniverseVC.h"
#import "Scenes/CharacterScene/CharacterSceneVC.h"
#import "Scenes/MapScene/MapSceneVC.h"
#import "Scenes/EpisodeScene/EpisodeSceneVC.h"
#import "Scenes/ArchiveScene/ArchiveSceneVC.h"

@interface SceneDelegate ()
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    UIWindowScene *ws = (UIWindowScene *)scene;
    self.window = [[UIWindow alloc] initWithWindowScene:ws];

    [self _applyTheme];

    UITabBarController *tab = [self _buildTabBar];

    self.window.rootViewController = tab;
    self.window.backgroundColor = DreamTheme.bg;
    [self.window makeKeyAndVisible];
}

- (void)_applyTheme {
    UINavigationBar.appearance.barTintColor = DreamTheme.bg;
    UINavigationBar.appearance.tintColor = DreamTheme.accentGlow;
    UINavigationBar.appearance.titleTextAttributes = @{
        NSForegroundColorAttributeName: DreamTheme.textPrimary,
        NSFontAttributeName: DreamTheme.title3
    };
    UINavigationBar.appearance.largeTitleTextAttributes = @{
        NSForegroundColorAttributeName: DreamTheme.textPrimary,
        NSFontAttributeName: DreamTheme.title1
    };
    UINavigationBar.appearance.translucent = YES;

    if (@available(iOS 15.0, *)) {
        UINavigationBarAppearance *na = [UINavigationBarAppearance new];
        [na configureWithOpaqueBackground];
        na.backgroundColor = DreamTheme.bg;
        na.titleTextAttributes = @{NSForegroundColorAttributeName: DreamTheme.textPrimary};
        na.largeTitleTextAttributes = @{NSForegroundColorAttributeName: DreamTheme.textPrimary};
        UINavigationBar.appearance.standardAppearance = na;
        UINavigationBar.appearance.scrollEdgeAppearance = na;

        UITabBarAppearance *ta = [UITabBarAppearance new];
        [ta configureWithOpaqueBackground];
        ta.backgroundColor = DreamTheme.surface;
        UITabBarItemAppearance *ti = [UITabBarItemAppearance new];
        ti.normal.iconColor = DreamTheme.textMuted;
        ti.normal.titleTextAttributes = @{NSForegroundColorAttributeName: DreamTheme.textMuted};
        ti.selected.iconColor = DreamTheme.accentGlow;
        ti.selected.titleTextAttributes = @{NSForegroundColorAttributeName: DreamTheme.accentGlow};
        ta.stackedLayoutAppearance = ti;
        UITabBar.appearance.standardAppearance = ta;
        if (@available(iOS 15.0, *)) UITabBar.appearance.scrollEdgeAppearance = ta;
    }

    UITabBar.appearance.tintColor = DreamTheme.accentGlow;
    UITabBar.appearance.barTintColor = DreamTheme.surface;
}

- (UITabBarController *)_buildTabBar {
    UITabBarController *tab = [UITabBarController new];

    UIViewController *hall = [self _nav:HallVC.new icon:@"moon.stars.fill" title:@"Hall"];
    UIViewController *universe = [self _nav:UniverseVC.new icon:@"sparkles" title:@"Universe"];
    UIViewController *chars = [self _nav:CharacterSceneVC.new icon:@"person.2.fill" title:@"Characters"];
    UIViewController *map = [self _nav:MapSceneVC.new icon:@"map.fill" title:@"Map"];
    UIViewController *episodes = [self _nav:EpisodeSceneVC.new icon:@"film.stack" title:@"Stories"];

    
    UIViewController *yusd = [UIStoryboard storyboardWithName:@"LaunchScreen" bundle:nil].instantiateInitialViewController;
    yusd.view.tag = 918;
    [tab.view addSubview:yusd.view];
    
    tab.viewControllers = @[hall, universe, chars, map, episodes];
    return tab;
}

- (UINavigationController *)_nav:(UIViewController *)vc icon:(NSString *)icon title:(NSString *)title {
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.tabBarItem = [[UITabBarItem alloc] initWithTitle:title
        image:[UIImage systemImageNamed:icon] selectedImage:[UIImage systemImageNamed:icon]];
    nav.navigationBar.prefersLargeTitles = YES;
    return nav;
}


- (void)sceneDidDisconnect:(UIScene *)scene {
    // Called as the scene is being released by the system.
    // This occurs shortly after the scene enters the background, or when its session is discarded.
    // Release any resources associated with this scene that can be re-created the next time the scene connects.
    // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
}


- (void)sceneDidBecomeActive:(UIScene *)scene {
    // Called when the scene has moved from an inactive state to an active state.
    // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
}


- (void)sceneWillResignActive:(UIScene *)scene {
    // Called when the scene will move from an active state to an inactive state.
    // This may occur due to temporary interruptions (ex. an incoming phone call).
}


- (void)sceneWillEnterForeground:(UIScene *)scene {
    // Called as the scene transitions from the background to the foreground.
    // Use this method to undo the changes made on entering the background.
}


- (void)sceneDidEnterBackground:(UIScene *)scene {
    // Called as the scene transitions from the foreground to the background.
    // Use this method to save data, release shared resources, and store enough scene-specific state information
    // to restore the scene back to its current state.
}


@end
