#import "ChangeIcon.h"
#import "ChangeIconCore-Swift.h"

@implementation ChangeIcon

RCT_EXPORT_MODULE()

+ (BOOL)requiresMainQueueSetup {
    return NO;
}

#ifdef RCT_NEW_ARCH_ENABLED
- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeChangeIconSpecJSI>(params);
}
#endif

RCT_EXPORT_METHOD(getIcon:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
{
    [ChangeIconCore getIcon:resolve withRejecter:reject];
}

RCT_EXPORT_METHOD(changeIcon:(NSString *)iconName
                  resolver:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
{
    [ChangeIconCore changeIcon:iconName withResolver:resolve withRejecter:reject];
}

RCT_EXPORT_METHOD(resetIcon:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)
{
    [ChangeIconCore resetIcon:resolve withRejecter:reject];
}

@end
