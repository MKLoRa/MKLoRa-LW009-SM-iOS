//
//  MKSMParkSettingsPageModel.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMParkSettingsPageModel.h"

#import "MKMacroDefines.h"

#import "MKSMInterface.h"
#import "MKSMInterface+MKSMConfig.h"

@interface MKSMParkSettingsPageModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@end

@implementation MKSMParkSettingsPageModel

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        if (![self readDetectionSensitivity]) {
            [self operationFailedBlockWithMsg:@"Read Detection Sensitivity Error" block:failedBlock];
            return;
        }
        if (![self readDetectionAlogorithms]) {
            [self operationFailedBlockWithMsg:@"Read Detection Alogorithms Error" block:failedBlock];
            return;
        }
        if (![self readDetectionCycle]) {
            [self operationFailedBlockWithMsg:@"Read Detection Cycle Error" block:failedBlock];
            return;
        }
        if (![self readDetectionConfirmationDuration]) {
            [self operationFailedBlockWithMsg:@"Read Detection Confirmation Duration Error" block:failedBlock];
            return;
        }
        if (![self readParkingDetectionPackage]) {
            [self operationFailedBlockWithMsg:@"Read Parking Detection Package Error" block:failedBlock];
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
        if (![self configDetectionSensitivity]) {
            [self operationFailedBlockWithMsg:@"Config Detection Sensitivity Error" block:failedBlock];
            return;
        }
        if (![self configDetectionAlogorithms]) {
            [self operationFailedBlockWithMsg:@"Config Detection Alogorithms Error" block:failedBlock];
            return;
        }
        if (![self configDetectionCycle]) {
            [self operationFailedBlockWithMsg:@"Config Detection Cycle Error" block:failedBlock];
            return;
        }
        if (![self configDetectionConfirmationDuration]) {
            [self operationFailedBlockWithMsg:@"Config Detection Confirmation Duration Error" block:failedBlock];
            return;
        }
        if (![self configParkingDetectionPackage]) {
            [self operationFailedBlockWithMsg:@"Config Parking Detection Package Error" block:failedBlock];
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

- (BOOL)readDetectionSensitivity {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionSensitivityWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.sensitivity = [returnData[@"result"][@"sensitivity"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configDetectionSensitivity {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingDetectionSensitivity:(self.sensitivity + 1) sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readDetectionAlogorithms {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionAlogorithmsWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.alogorithms = [returnData[@"result"][@"alogorithms"] integerValue];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configDetectionAlogorithms {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingDetectionAlogorithms:self.alogorithms sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readDetectionCycle {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionCycleWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.cycle = returnData[@"result"][@"cycle"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configDetectionCycle {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingDetectionCycle:[self.cycle integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readDetectionConfirmationDuration {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionConfirmationDurationWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.duration = returnData[@"result"][@"duration"];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configDetectionConfirmationDuration {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingDetectionConfirmationDuration:[self.duration integerValue] sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readParkingDetectionPackage {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingDetectionPackageWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.bleReportSwitch = ([returnData[@"result"][@"beaconStatus"] boolValue] ? 1 : 0);
        self.independentDataReport = ([returnData[@"result"][@"parkingStatus"] boolValue] ? 1 : 0);
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configParkingDetectionPackage {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingDetectionPackage:(self.independentDataReport == 1) beaconStatus:(self.bleReportSwitch == 1) sucBlock:^{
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
        NSError *error = [[NSError alloc] initWithDomain:@"Parking"
                                                    code:-999
                                                userInfo:@{@"errorInfo":msg}];
        block(error);
    })
}

- (BOOL)validParams {
    if (!ValidStr(self.cycle) || [self.cycle integerValue] < 1 || [self.cycle integerValue] > 60) {
        return NO;
    }
    if (!ValidStr(self.duration) || [self.duration integerValue] < 1 || [self.duration integerValue] > 60) {
        return NO;
    }
    if (!self.bleReportSwitch && !self.independentDataReport) {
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
        _readQueue = dispatch_queue_create("ParkingQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
