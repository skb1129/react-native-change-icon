#import <Foundation/Foundation.h>
#import <React/RCTBridgeModule.h>

#ifdef RCT_NEW_ARCH_ENABLED
#import "RNChangeIconSpec.h"

@interface ChangeIcon : NSObject <NativeChangeIconSpec>
#else
@interface ChangeIcon : NSObject <RCTBridgeModule>
#endif

@end
