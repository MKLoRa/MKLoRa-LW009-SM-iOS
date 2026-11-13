//
//  MKSMFilterByRawDataController.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMFilterByRawDataController.h"
#import "MKSMFilterByRawDataModel.h"

@implementation MKSMFilterByRawDataController

- (instancetype)init {
    MKSMFilterByRawDataModel *model = [[MKSMFilterByRawDataModel alloc] init];
    self = [super initWithProtocol:model];
    return self;
}

@end
