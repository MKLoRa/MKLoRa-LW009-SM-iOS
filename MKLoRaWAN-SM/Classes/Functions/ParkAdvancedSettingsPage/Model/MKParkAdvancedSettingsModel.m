//
//  MKParkAdvancedSettingsModel.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/13.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import "MKParkAdvancedSettingsModel.h"

#import "MKMacroDefines.h"

#import "MKSMCentralManager.h"
#import "MKSMInterface.h"
#import "MKSMInterface+MKSMConfig.h"
#import "CBPeripheral+MKSMAdd.h"

@interface MKParkAdvancedSettingsModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@end

@implementation MKParkAdvancedSettingsModel

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        if (![self readPartStatus]) {
            [self operationFailedBlockWithMsg:@"Read Parking Part Status Error" block:failedBlock];
            return;
        }
        if (![self readDetectionTimes]) {
            [self operationFailedBlockWithMsg:@"Read Parking Detection Times Error" block:failedBlock];
            return;
        }
        if (![self readParkThreshold]) {
            [self operationFailedBlockWithMsg:@"Read Park Threshold Error" block:failedBlock];
            return;
        }
        if (![self readParkingSlotType]) {
            [self operationFailedBlockWithMsg:@"Read Parking Slot Type Error" block:failedBlock];
            return;
        }
        if (![self readCalibrationSwitch]) {
            [self operationFailedBlockWithMsg:@"Read Calibration Switch Error" block:failedBlock];
            return;
        }
        if (![self readTriggerValue]) {
            [self operationFailedBlockWithMsg:@"Read Trigger Value Error" block:failedBlock];
            return;
        }
        if (![self readDelayTime]) {
            [self operationFailedBlockWithMsg:@"Read Delay Time Error" block:failedBlock];
            return;
        }
        
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

- (void)configDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        if (![self validParams]) {
            [self operationFailedBlockWithMsg:@"Opps！Save failed. Please check the input characters and try again." block:failedBlock];
            return;
        }
        if (![self configParkThreshold]) {
            [self operationFailedBlockWithMsg:@"Config Park Threshold Error" block:failedBlock];
            return;
        }
        if (![self configParkingSlotType]) {
            [self operationFailedBlockWithMsg:@"Config Parking Slot Type Error" block:failedBlock];
            return;
        }
        if (![self configCalibrationSwitch]) {
            [self operationFailedBlockWithMsg:@"Config Calibration Switch Error" block:failedBlock];
            return;
        }
        if (![self configTriggerValue]) {
            [self operationFailedBlockWithMsg:@"Config Trigger Value Error" block:failedBlock];
            return;
        }
        if (![self configDelayTime]) {
            [self operationFailedBlockWithMsg:@"Config Delay Time Error" block:failedBlock];
            return;
        }
        
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

#pragma mark - interface

- (BOOL)readPartStatus {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingPartStatusWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        NSInteger status = [returnData[@"result"][@"status"] integerValue];
        self.partStatus = @"Sleep";
        if (status == 1) {
            self.partStatus = @"Normal";
        }else if (status == 2) {
            self.partStatus = @"Upgrading";
        }
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readDetectionTimes {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionTimesWithSucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readParkThreshold {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionThresholdWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.x_Threshold = returnData[@"result"][@"xAxis"];
        self.y_Threshold = returnData[@"result"][@"yAxis"];
        self.z_Threshold = returnData[@"result"][@"zAxis"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configParkThreshold {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingDetectionThreshold:[self.x_Threshold integerValue] yAxis:[self.y_Threshold integerValue] zAxis:[self.z_Threshold integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readParkingSlotType {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingSlotTypeWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.slotType = [returnData[@"result"][@"type"] integerValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configParkingSlotType {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingSlotType:self.slotType sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readCalibrationSwitch {
    __block BOOL success = NO;
    [MKSMInterface sm_readSelfCalibrationSwitchWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.isOn = [returnData[@"result"][@"isOn"] boolValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configCalibrationSwitch {
    __block BOOL success = NO;
    [MKSMInterface sm_configSelfCalibrationSwitch:self.isOn sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readTriggerValue {
    __block BOOL success = NO;
    [MKSMInterface sm_readSelfCalibrationTriggerValueWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.triggerValue = returnData[@"result"][@"value"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configTriggerValue {
    __block BOOL success = NO;
    [MKSMInterface sm_configSelfCalibrationTriggerValue:[self.triggerValue integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readDelayTime {
    __block BOOL success = NO;
    [MKSMInterface sm_readSelfCalibrationDelayTimeWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.delayTime = returnData[@"result"][@"time"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configDelayTime {
    __block BOOL success = NO;
    [MKSMInterface sm_configSelfCalibrationDelayTime:[self.delayTime integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - private method
- (void)operationFailedBlockWithMsg:(NSString *)msg block:(void (^)(NSError *error))block {
    moko_dispatch_main_safe(^{
        NSError *error = [[NSError alloc] initWithDomain:@"ParkingAdvancedSettings"
                                                    code:-999
                                                userInfo:@{@"errorInfo":msg}];
        block(error);
    })
}

- (BOOL)validParams {
    if (!ValidStr(self.triggerValue) || [self.triggerValue integerValue] < 600 || [self.triggerValue integerValue] > 6000) {
        return NO;
    }
    if (!ValidStr(self.delayTime) || [self.delayTime integerValue] < 30 || [self.delayTime integerValue] > 240) {
        return NO;
    }
    if (!ValidStr(self.x_Threshold) || [self.x_Threshold integerValue] < 5 || [self.x_Threshold integerValue] > 20000) {
        return NO;
    }
    if (!ValidStr(self.y_Threshold) || [self.y_Threshold integerValue] < 5 || [self.y_Threshold integerValue] > 20000) {
        return NO;
    }
    if (!ValidStr(self.z_Threshold) || [self.z_Threshold integerValue] < 5 || [self.z_Threshold integerValue] > 20000) {
        return NO;
    }
    
    return YES;
}

#pragma mark - getter
- (dispatch_semaphore_t)semaphore {
    if (!_semaphore) {
        _semaphore = dispatch_semaphore_create(0);
    }
    return _semaphore;
}

- (dispatch_queue_t)readQueue {
    if (!_readQueue) {
        _readQueue = dispatch_queue_create("ParkingAdvancedSettingsQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
