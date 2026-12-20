//
//  XPCServer.h
//  LiveContainer
//
//  Created by s s on 2025/7/20.
//

#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>

__attribute__((swift_attr("@Sendable")))
@protocol RefreshServer
- (void)updateProgress:(double)value;
- (void)finish:(NSString* _Nullable)error;
- (void)finishWithResult:(NSString* _Nullable)result error:(NSString* _Nullable)error;
- (void)onConnection:(NSXPCConnection* _Nonnull)connection;
- (void)finishedLaunching;
- (void)addNotificationRequest:(UNNotificationRequest* _Nonnull)request;
- (void)removePendingNotificationRequestsWithIdentifiers:(NSArray<NSString*>* _Nonnull)identifiers;
@end

@protocol RefreshClient
- (void)refreshAllAppsWithIdentifier:(NSString* _Nonnull)identifier mangledTypeName:(NSString* _Nonnull)mangledTypeName;
@end

@interface LiveProcessSideStoreHandler : NSObject
@property (class, readonly, strong) LiveProcessSideStoreHandler* _Nonnull shared;
@property NSXPCConnection* _Nullable connection;
@property NSObject<RefreshServer>* _Nullable server;

@end

NSXPCListener* _Nullable startAnonymousListener(NSObject<RefreshServer>* _Nonnull reporter);
NSData* _Nullable bookmarkForURL(NSURL* _Nonnull url);

void installSideStoreHooks(void);
void installSideStoreNotificationHooks(void);

@interface SideStoreClient : NSObject<RefreshClient>
@property (class, readonly) SideStoreClient* _Nonnull shared;
- (void) relaunchLC;
@end
