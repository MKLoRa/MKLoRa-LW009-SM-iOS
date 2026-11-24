//
//  Target_LoRaWANSM_Module.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "Target_LoRaWANSM_Module.h"

#import "MKSMScanController.h"

#import "MKLoRaAboutController.h"

#import "MKSMAboutModel.h"

@implementation Target_LoRaWANSM_Module

/// 扫描页面
- (UIViewController *)Action_LoRaWANSM_Module_ScanController:(NSDictionary *)params {
    return [[MKSMScanController alloc] init];
}

/// 关于页面
- (UIViewController *)Action_LoRaWANSM_Module_AboutController:(NSDictionary *)params {
    MKLoRaAboutController *vc = [[MKLoRaAboutController alloc] init];
    vc.protocol = [[MKSMAboutModel alloc] init];
    return vc;
}

@end
