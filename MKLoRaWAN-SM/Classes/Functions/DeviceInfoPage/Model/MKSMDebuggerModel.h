//
//  MKSMDebuggerModel.h
//  MKLoRaWAN-SM
//

#import <Foundation/Foundation.h>

#import "MKLoRaDebuggerPageProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface MKSMDebuggerModel : NSObject<MKLoRaDebuggerPageProtocol>

/// 设备mac地址，由控制器赋值
@property (nonatomic, copy)NSString *macAddress;

@end

NS_ASSUME_NONNULL_END
