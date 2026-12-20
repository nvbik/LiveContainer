#import "PrivateIntentRunner.h"
#import "AppIntentsPrivate.h"

#import <bsm/audit.h>
#import <dlfcn.h>
#import <mach/mach.h>
#import <mach/task_info.h>
#import <objc/message.h>

static NSString *const PrivateIntentErrorDomain = @"PrivateIntentRunner";



static NSError *PrivateIntentError(NSInteger code, NSString *description) {
    return [NSError errorWithDomain:PrivateIntentErrorDomain
                               code:code
                           userInfo:@{NSLocalizedDescriptionKey: description}];
}

@implementation PrivateIntentRunner

+ (nullable NSString *)extractStringFromActionOutput:(nullable id)output {
    if (!output) {
        return nil;
    }
    if ([output isKindOfClass:[NSString class]]) {
        return (NSString *)output;
    }

    SEL valueSel = NSSelectorFromString(@"value");
    if ([output respondsToSelector:valueSel]) {
        id lnValue = ((id (*)(id, SEL))objc_msgSend)(output, valueSel);
        if ([lnValue isKindOfClass:[NSString class]]) {
            return (NSString *)lnValue;
        }
        if (lnValue && [lnValue respondsToSelector:valueSel]) {
            id innerValue = ((id (*)(id, SEL))objc_msgSend)(lnValue, valueSel);
            if ([innerValue isKindOfClass:[NSString class]]) {
                return (NSString *)innerValue;
            }
        }
    }

    SEL dialogSel = NSSelectorFromString(@"dialog");
    if ([output respondsToSelector:dialogSel]) {
        id dialog = ((id (*)(id, SEL))objc_msgSend)(output, dialogSel);
        SEL fullStringSel = NSSelectorFromString(@"fullString");
        if (dialog && [dialog respondsToSelector:fullStringSel]) {
            id text = ((id (*)(id, SEL))objc_msgSend)(dialog, fullStringSel);
            if ([text isKindOfClass:[NSString class]]) {
                return (NSString *)text;
            }
        }
    }

    return nil;
}

+ (NSProgress *)runWithIdentifier:(NSString *)identifier
                  mangledTypeName:(NSString *)mangledTypeName
                       completion:(PrivateIntentCompletion)completion {
    audit_token_t auditToken = {};

    Class actionClass = NSClassFromString(@"LNAction");
    Class optionsClass = NSClassFromString(@"LNActionExecutorOptions");
    Class contextClass = NSClassFromString(@"LNAppContext");
    if (actionClass == Nil || optionsClass == Nil || contextClass == Nil) {
        completion(nil, PrivateIntentError(3, @"Required private class is unavailable"));
        return nil;
    }

    LNAction* action = [[actionClass alloc] initWithIdentifier:identifier
                                                    mangledTypeName:mangledTypeName
                                                      openAppWhenRun:NO
                                                         parameters:@[]];
    LNActionExecutorOptions* options = [[optionsClass alloc] init];
    options.clientLabel = @"PrivateProgressDemo";
    options.kind = 2; // LNActionExecutorOptions kind: App Shortcut
    options.donateToTranscript = NO;

    LNAppContext* context = [[contextClass alloc] init];
    NSProgress *reportingProgress = [NSProgress progressWithTotalUnitCount:1];
    [context performAction:action
                   options:options
         reportingProgress:reportingProgress
                  delegate:nil
                auditToken:&auditToken
         completionHandler:completion];
    return reportingProgress;
}

@end
