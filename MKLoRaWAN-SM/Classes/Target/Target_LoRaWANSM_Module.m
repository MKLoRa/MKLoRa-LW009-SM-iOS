//
//  Target_LoRaWANsm_Module.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "Target_LoRaWANsm_Module.h"

#import "MKSMScanController.h"

#import "MKSMAboutController.h"

@implementation Target_LoRaWANsm_Module

/// 扫描页面
- (UIViewController *)Action_LoRaWANsm_Module_ScanController:(NSDictionary *)params {
    return [[MKSMScanController alloc] init];
}

/// 关于页面
- (UIViewController *)Action_LoRaWANsm_Module_AboutController:(NSDictionary *)params {
    return [[MKSMAboutController alloc] init];
}

@end
