//
//  MKParkAdvancedSettingsModel.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/13.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKParkAdvancedSettingsModel : NSObject

@property (nonatomic, assign)BOOL isOn;

@property (nonatomic, copy)NSString *triggerValue;

@property (nonatomic, copy)NSString *delayTime;

@property (nonatomic, copy)NSString *detectionTime;

/// 0: Sleep    1:Normal    2:Upgrading
@property (nonatomic, copy)NSString *partStatus;

@property (nonatomic, assign)NSInteger slotType;

@property (nonatomic, copy)NSString *x_Threshold;

@property (nonatomic, copy)NSString *y_Threshold;

@property (nonatomic, copy)NSString *z_Threshold;

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

- (void)configDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

@end

NS_ASSUME_NONNULL_END
