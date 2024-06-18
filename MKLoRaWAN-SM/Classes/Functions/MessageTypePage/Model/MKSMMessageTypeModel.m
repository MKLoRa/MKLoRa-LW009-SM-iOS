//
//  MKSMMessageTypeModel.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import "MKSMMessageTypeModel.h"

#import "MKMacroDefines.h"

#import "MKSMInterface.h"
#import "MKSMInterface+MKSMConfig.h"

@interface MKSMMessageTypeModel ()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@end

@implementation MKSMMessageTypeModel

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.readQueue, ^{
        
        if (![self readHeartbeatPayload]) {
            [self operationFailedBlockWithMsg:@"Read Heartbeat Payload Error" block:failedBlock];
            return;
        }
        if (![self readParkingPayload]) {
            [self operationFailedBlockWithMsg:@"Read Parking Info Payload Error" block:failedBlock];
            return;
        }
        if (![self readBeaconPayload]) {
            [self operationFailedBlockWithMsg:@"Read Beacon Payload Error" block:failedBlock];
            return;
        }
        if (![self readLowPowerPayload]) {
            [self operationFailedBlockWithMsg:@"Read Low Power Payload Error" block:failedBlock];
            return;
        }
        if (![self readShutDownPayload]) {
            [self operationFailedBlockWithMsg:@"Read Shut-down Payload Error" block:failedBlock];
            return;
        }
        if (![self readEventPayload]) {
            [self operationFailedBlockWithMsg:@"Read Event Payload Error" block:failedBlock];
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
        
        if (![self configHeartbeatPayload]) {
            [self operationFailedBlockWithMsg:@"Config Heartbeat Payload Error" block:failedBlock];
            return;
        }
        if (![self configParkingPayload]) {
            [self operationFailedBlockWithMsg:@"Config Parking Info Payload Error" block:failedBlock];
            return;
        }
        if (![self configBeaconPayload]) {
            [self operationFailedBlockWithMsg:@"Config Beacon Payload Error" block:failedBlock];
            return;
        }
        if (![self configLowPowerPayload]) {
            [self operationFailedBlockWithMsg:@"Config Low Power Payload Error" block:failedBlock];
            return;
        }
        if (![self configShutDownPayload]) {
            [self operationFailedBlockWithMsg:@"Config Shut-down Payload Error" block:failedBlock];
            return;
        }
        if (![self configEventPayload]) {
            [self operationFailedBlockWithMsg:@"Config Event Payload Error" block:failedBlock];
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
- (BOOL)readHeartbeatPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_readHeartbeatPayloadDataWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.heartbeatType = [returnData[@"result"][@"type"] integerValue];
        self.heartbeatMaxTimes = [returnData[@"result"][@"retransmissionTimes"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configHeartbeatPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_configHeartbeatPayloadWithMessageType:self.heartbeatType retransmissionTimes:(self.heartbeatMaxTimes + 1) sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readParkingPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_readParkingInfoPayloadDataWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.parkPayloadType = [returnData[@"result"][@"type"] integerValue];
        self.parkPayloadMaxTimes = [returnData[@"result"][@"retransmissionTimes"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configParkingPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_configParkingInfoPayloadWithMessageType:self.parkPayloadType retransmissionTimes:(self.parkPayloadMaxTimes + 1) sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readBeaconPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_readBeaconPayloadDataWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.beaconType = [returnData[@"result"][@"type"] integerValue];
        self.beaconMaxTimes = [returnData[@"result"][@"retransmissionTimes"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configBeaconPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_configBeaconPayloadWithMessageType:self.beaconType retransmissionTimes:(self.beaconMaxTimes + 1) sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}



- (BOOL)readLowPowerPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_readLowPowerPayloadDataWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.lowpowerType = [returnData[@"result"][@"type"] integerValue];
        self.lowpowerMaxTimes = [returnData[@"result"][@"retransmissionTimes"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configLowPowerPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_configLowPowerPayloadWithMessageType:self.lowpowerType retransmissionTimes:(self.lowpowerMaxTimes + 1) sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readShutDownPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_readShutDownPayloadDataWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.shutDownType = [returnData[@"result"][@"type"] integerValue];
        self.shutDownMaxTimes = [returnData[@"result"][@"retransmissionTimes"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configShutDownPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_configShutDownPayloadWithMessageType:self.shutDownType retransmissionTimes:(self.shutDownMaxTimes + 1) sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readEventPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_readEventPayloadDataWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.eventType = [returnData[@"result"][@"type"] integerValue];
        self.eventMaxTimes = [returnData[@"result"][@"retransmissionTimes"] integerValue] - 1;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)configEventPayload {
    __block BOOL success = NO;
    [MKSMInterface sm_configEventPayloadWithMessageType:self.eventType retransmissionTimes:(self.eventMaxTimes + 1) sucBlock:^{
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
        NSError *error = [[NSError alloc] initWithDomain:@"MessageTypeParams"
                                                    code:-999
                                                userInfo:@{@"errorInfo":msg}];
        block(error);
    })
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
        _readQueue = dispatch_queue_create("MessageTypeQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
