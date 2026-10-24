//
//  Target_LoRaWANSM_Module.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface Target_LoRaWANSM_Module : NSObject

/// 扫描页面
- (UIViewController *)Action_LoRaWANSM_Module_ScanController:(NSDictionary *)params;

/// 关于页面
- (UIViewController *)Action_LoRaWANSM_Module_AboutController:(NSDictionary *)params;

@end

NS_ASSUME_NONNULL_END
