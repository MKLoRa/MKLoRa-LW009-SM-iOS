//
//  MKSMBleFixController.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMBleFixController.h"
#import "MKSMBleFixDataModel.h"

@implementation MKSMBleFixController

- (instancetype)init {
    MKSMBleFixDataModel *model = [[MKSMBleFixDataModel alloc] init];
    self = [super initWithProtocol:model];
    return self;
}

@end
