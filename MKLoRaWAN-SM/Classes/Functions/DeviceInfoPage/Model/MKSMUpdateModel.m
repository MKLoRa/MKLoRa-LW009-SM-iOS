//
//  MKSMUpdateModel.m
//  MKLoRaWAN-SM
//

#import "MKSMUpdateModel.h"

#import "MKSMCentralManager.h"

@implementation MKSMUpdateModel

- (BOOL)mk_lora_update_useDFUWapper {
    return NO;
}

- (CBPeripheral *)mk_lora_update_peripheral {
    return [MKSMCentralManager shared].peripheral;
}

- (NSString *)mk_lora_update_startDfuNotificationName {
    return @"mk_sm_startDfuProcessNotification";
}

- (void)mk_lora_update_centralManagerDealloc {
    [MKSMCentralManager sharedDealloc];
}

- (void)mk_lora_update_cleanUpAfterUpdate {
    [MKSMCentralManager sharedDealloc];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_sm_centralDeallocNotification" object:nil];
}

@end
