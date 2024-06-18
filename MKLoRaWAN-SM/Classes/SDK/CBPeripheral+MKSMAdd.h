//
//  CBPeripheral+MKSMAdd.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <CoreBluetooth/CoreBluetooth.h>

NS_ASSUME_NONNULL_BEGIN

@interface CBPeripheral (MKSMAdd)

/// R
@property (nonatomic, strong, readonly)CBCharacteristic *sm_manufacturer;

/// R
@property (nonatomic, strong, readonly)CBCharacteristic *sm_deviceModel;

/// R
@property (nonatomic, strong, readonly)CBCharacteristic *sm_hardware;

/// R
@property (nonatomic, strong, readonly)CBCharacteristic *sm_software;

/// R
@property (nonatomic, strong, readonly)CBCharacteristic *sm_firmware;

#pragma mark - custom

/// W/N
@property (nonatomic, strong, readonly)CBCharacteristic *sm_password;

/// N
@property (nonatomic, strong, readonly)CBCharacteristic *sm_disconnectType;

/// W/N
@property (nonatomic, strong, readonly)CBCharacteristic *sm_custom;

/// N
@property (nonatomic, strong, readonly)CBCharacteristic *sm_log;

/// N
@property (nonatomic, strong, readonly)CBCharacteristic *sm_slave;

- (void)sm_updateCharacterWithService:(CBService *)service;

- (void)sm_updateCurrentNotifySuccess:(CBCharacteristic *)characteristic;

- (BOOL)sm_connectSuccess;

- (void)sm_setNil;

@end

NS_ASSUME_NONNULL_END
