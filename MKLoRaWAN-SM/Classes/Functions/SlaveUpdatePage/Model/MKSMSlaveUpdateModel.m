//
//  MKSMSlaveUpdateModel.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/17.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import "MKSMSlaveUpdateModel.h"

#import "MKMacroDefines.h"

#import "MKBLEBaseSDKAdopter.h"
#import "MKSMCentralManager.h"
#import "MKSMInterface+MKSMConfig.h"

@interface MKSMSlaveUpdateModel()

@property (nonatomic, strong)dispatch_queue_t readQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

@end

@implementation MKSMSlaveUpdateModel

- (void)dealloc{
    NSLog(@"MKSMSlaveUpdateModel销毁");
}

#pragma mark - DFUServiceDelegate

- (void)updateWithFileUrl:(NSString *)url
                 sucBlock:(void (^)(void))sucBlock
              failedBlock:(void (^)(NSError *error))failedBlock{
    dispatch_async(self.readQueue, ^{
        if (!ValidStr(url)) {
            [self operationFailedBlock:failedBlock msg:@"The url is invalid!"];
            return;
        }
        NSData *zipData = [NSData dataWithContentsOfFile:url];
        if (!ValidData(zipData)) {
            [self operationFailedBlock:failedBlock msg:@"Dfu upgrade failure!"];
            return;
        }
        
        NSString *tempInfo = [MKBLEBaseSDKAdopter hexStringFromData:[zipData subdataWithRange:NSMakeRange(80, 3)]];
        
        NSInteger totalByteLen = zipData.length;
        
        NSInteger deviceModel = [MKBLEBaseSDKAdopter getDecimalWithHex:tempInfo range:NSMakeRange(0, 2)];
        NSInteger sofeware = [MKBLEBaseSDKAdopter getDecimalWithHex:tempInfo range:NSMakeRange(2, 2)];
        NSInteger hardware = [MKBLEBaseSDKAdopter getDecimalWithHex:tempInfo range:NSMakeRange(4, 2)];
        NSUInteger crc = 0;
        
        for (NSInteger i = 0; i < totalByteLen; i ++) {
            NSString *tempHex = [MKBLEBaseSDKAdopter hexStringFromData:[zipData subdataWithRange:NSMakeRange(i, 1)]];
            NSInteger tempValue = [MKBLEBaseSDKAdopter getDecimalWithHex:tempHex range:NSMakeRange(0, tempHex.length)];
            crc += tempValue;
        }
        if (![self startDfuWithHardware:hardware software:sofeware deviceModel:deviceModel totalLength:totalByteLen crc:crc]) {
            [self operationFailedBlock:failedBlock msg:@"Trigger Slave Update Failed"];
            return;
        }
        
        NSInteger totalPackage = totalByteLen / 128;
        NSInteger remindLen = totalByteLen % 128;
        if (remindLen != 0) {
            totalPackage ++;
        }
        for (NSInteger i = 0; i < totalPackage; i ++) {
            NSInteger needLen = 128;
            if (i == (totalPackage - 1) && remindLen != 0) {
                needLen = remindLen;
            }
            if (![self sendData:[zipData subdataWithRange:NSMakeRange(i * 128, needLen)]]) {
                [self operationFailedBlock:failedBlock msg:@"Send Update File Failed"];
                return;
            }
        }
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

#pragma mark - Interface
- (BOOL)startDfuWithHardware:(NSInteger)hardware
                    software:(NSInteger)software
                 deviceModel:(NSInteger)deviceModel
                 totalLength:(NSUInteger)totalLength
                         crc:(NSUInteger)crc {
    __block BOOL success = NO;
    [MKSMInterface sm_slaveStartUpdateWithHardware:hardware software:software deviceModel:deviceModel totalLength:totalLength crc:crc sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)sendData:(NSData *)data {
    __block BOOL success = NO;
    [MKSMInterface sm_sendSlaveUpdateFileData:data sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - Private method

- (void)operationFailedBlock:(void (^)(NSError *error))failedBlock msg:(NSString *)msg {
    moko_dispatch_main_safe(^{
        if (failedBlock) {
            NSError *error = [[NSError alloc] initWithDomain:@"SlaveUpdate"
                                                        code:-999
                                                    userInfo:@{@"errorInfo":SafeStr(msg)}];
            failedBlock(error);
        }
    });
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
        _readQueue = dispatch_queue_create("slaveUpdateQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _readQueue;
}

@end
